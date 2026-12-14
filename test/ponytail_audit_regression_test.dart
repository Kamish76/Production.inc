import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/auto_sell_log_entry.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/prestige_helper.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite;

void main() {
  group('Ponytail Audit Regression Tests', () {
    late String testDbName;

    setUp(() {
      testDbName =
          'test_audit_regression_${DateTime.now().microsecondsSinceEpoch}.db';
      GamePersistenceService.initializeDatabaseFactory(
        testDatabaseName: testDbName,
      );
    });

    tearDown(() async {
      final dbPath = await sqflite.getDatabasesPath();
      final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
      await sqflite.databaseFactory.deleteDatabase(fullPath);
    });

    test('IPO SQLite reset clears auto-sell, contracts, unlocks, and auto-build settings on reload', () async {
      final persistence = GamePersistenceService();
      try {
        final now = DateTime.now();
        final preIpoState = GameState(
          money: 2000000.0,
          factoryTier: 4,
          fleetTier: 3,
          autoBuyMachinesOwned: 5,
          autoBuyEnabled: true,
          autoSellMachinesOwned: 3,
          autoSellEnabled: true,
          autoSellThroughputLevel: 4,
          autoSellMinReserve: 15,
          autoSellWhitelistedProductIds: const {'box', 'speaker'},
          autoSellRecentLog: [
            AutoSellLogEntry(
              id: 'log_1',
              timestamp: now,
              actionType: AutoSellActionType.batchDispatch,
              title: 'Batch 1',
              items: const {'box': 5},
              totalRevenue: 20.0,
              clientOrBatchName: 'Storefront',
            ),
          ],
          autoBuildMachinesOwned: const {'basicParts': 4},
          autoBuildEnabled: const {'basicParts': true},
          lastAutoBuildTick: const {},
          autoBuildProductCapacity: const {'basicParts': 40},
          autoBuildPriorityOrder: const {'basicParts': ['wires', 'box']},
          unlockedProducts: const {'box', 'wires', 'smartphone'},
          corporateContracts: [
            CorporateContract(
              id: 'c_old_1',
              clientId: 'apex_telecom',
              title: 'Old Contract',
              description: 'Should be wiped after IPO',
              contractType: ContractType.retail,
              requiredProducts: const {'box': 5},
              cashReward: 500.0,
              repReward: 25,
              expiresAt: now.add(const Duration(hours: 1)),
              createdAt: now,
            ),
          ],
          clientReputation: const {'apex_telecom': 150},
          industryMasteryXp: const {'electronics': 400},
          redeemedCodes: const {'PRODUCTION2026'},
          buildQuantityPreferences: const {'box': 10},
        );

        await persistence.saveGameState(preIpoState);

        final postIpo = buildPostIpoGameState(preIpoState);
        await persistence.resetRunDataForPrestige(postIpo.state);

        final reloaded = await persistence.loadGameState();

        // Run data must be completely wiped across SQLite reload
        expect(reloaded.factoryTier, 1);
        expect(reloaded.fleetTier, 1);
        expect(reloaded.autoBuyMachinesOwned, 0);
        expect(reloaded.autoSellMachinesOwned, 0);
        expect(reloaded.autoSellEnabled, isFalse);
        expect(reloaded.autoSellThroughputLevel, 1);
        expect(reloaded.autoSellMinReserve, 0);
        expect(reloaded.autoSellWhitelistedProductIds, isEmpty);
        expect(reloaded.autoSellRecentLog, isEmpty);
        expect(reloaded.autoBuildEnabled, isEmpty);
        expect(reloaded.autoBuildProductCapacity, isEmpty);
        expect(reloaded.autoBuildPriorityOrder, isEmpty);
        expect(reloaded.corporateContracts, isEmpty);
        expect(reloaded.unlockedProducts.contains('smartphone'), isFalse);

        // Persistent cross-run data must survive IPO
        expect(reloaded.prestigeCount, 1);
        expect(reloaded.goldenShares, greaterThan(0));
        expect(reloaded.clientReputation['apex_telecom'], 150);
        expect(reloaded.industryMasteryXp['electronics'], 400);
        expect(reloaded.redeemedCodes, contains('PRODUCTION2026'));
        expect(reloaded.buildQuantityPreferences['box'], 10);
      } finally {
        await persistence.dispose();
      }
    });

    test('initiateIPO clears staged shipping manifest', () async {
      final service = ProductionGameService(testMode: true);
      try {
        service.testSetState(
          service.state.copyWith(
            factoryTier: 4,
            money: 2000000.0,
            products: const {'box': 10},
          ),
        );
        service.testSetManifest(const {'box': 5});
        expect(service.stagedManifest, isNotEmpty);

        final ok = await service.initiateIPO();
        expect(ok, isTrue);
        expect(service.stagedManifest, isEmpty);
      } finally {
        service.dispose();
      }
    });

    test('rapid multi-shipments generate distinct ShippingOrder IDs', () {
      final service = ProductionGameService(testMode: true);
      try {
        service.testSetState(
          service.state.copyWith(
            fleetTier: 4,
            products: const {'box': 50},
          ),
        );

        expect(service.sellProduct('box', 1), isTrue);
        expect(service.sellProduct('box', 1), isTrue);
        expect(service.sellProduct('box', 1), isTrue);

        final ids = service.state.activeShippingOrders.map((o) => o.id).toSet();
        expect(ids.length, 3);
      } finally {
        service.dispose();
      }
    });

    test('quantity preferences persist during incremental saves when other tables are dirty', () async {
      final persistence = GamePersistenceService();
      try {
        const base = GameState(
          materials: {'cardboard': 5},
          buildQuantityPreferences: {'box': 1},
          buyQuantityPreferences: {'cardboard': 1},
          sellQuantityPreferences: {'box': 1},
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        );
        await persistence.saveGameState(base);

        final updated = base.copyWith(
          materials: {'cardboard': 10},
          buildQuantityPreferences: {'box': 10},
          buyQuantityPreferences: {'cardboard': 5},
          sellQuantityPreferences: {'box': 5},
        );
        persistence.markDirty('materials');
        persistence.markDirty('preferences');
        await persistence.saveGameStateOptimized(updated);

        final reloaded = await persistence.loadGameState();
        expect(reloaded.buildQuantityPreferences['box'], 10);
        expect(reloaded.buyQuantityPreferences['cardboard'], 5);
        expect(reloaded.sellQuantityPreferences['box'], 5);
        expect(persistence.hasDirtyTables, isFalse);
      } finally {
        await persistence.dispose();
      }
    });
  });
}
