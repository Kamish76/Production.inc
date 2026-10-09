import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/models/game_models.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

void main() {
  late String testDbName;

  setUp(() async {
    testDbName =
        'test_db_game_persistence_${DateTime.now().microsecondsSinceEpoch}.db';
    GamePersistenceService.initializeDatabaseFactory(
      testDatabaseName: testDbName,
    );

    final dbPath = await sqflite.getDatabasesPath();
    final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
    await sqflite.databaseFactory.deleteDatabase(fullPath);
  });

  tearDown(() async {
    final dbPath = await sqflite.getDatabasesPath();
    final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
    await sqflite.databaseFactory.deleteDatabase(fullPath);
  });

  group('GamePersistenceService Tests', () {
    test('should save and load game state correctly', () async {
      final persistenceService = GamePersistenceService();

      try {
        // Create a test game state
        final testState = GameState(
          money: 500.0,
          materials: {'cardboard': 10, 'plastic': 5},
          products: {'box': 3, 'bottle': 2},
          buildQuantityPreferences: {'box': 5, 'bottle': 10},
          activeProductions: [
            ProductionTask(
              id: 'test_prod_1',
              productId: 'box',
              startTime: DateTime.now().subtract(const Duration(minutes: 5)),
              durationSeconds: 600,
              quantity: 2,
              isQueued: false,
            ),
          ],
          activeShippingOrders: [
            ShippingOrder(
              id: 'test_ship_1',
              items: const [ShippingItem(productId: 'box', quantity: 1)],
              startTime: DateTime.now().subtract(const Duration(minutes: 2)),
              totalShippingTime: 300,
              totalRevenue: 10.0,
            ),
          ],
          shippingHistory: [
            ShippingHistory(
              id: 'test_hist_1',
              items: const [ShippingItem(productId: 'bottle', quantity: 1)],
              completedTime: DateTime.now().subtract(const Duration(hours: 1)),
              totalRevenue: 5.0,
            ),
          ],
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        );

        // Save the state
        await persistenceService.saveGameState(testState);

        // Load the state
        final loadedState = await persistenceService.loadGameState();

        // Verify the data matches
        expect(loadedState.money, equals(testState.money));
        expect(loadedState.materials, equals(testState.materials));
        expect(loadedState.products, equals(testState.products));
        expect(
          loadedState.buildQuantityPreferences,
          equals(testState.buildQuantityPreferences),
        );
        expect(
          loadedState.activeProductions.length,
          equals(testState.activeProductions.length),
        );
        expect(
          loadedState.activeShippingOrders.length,
          equals(testState.activeShippingOrders.length),
        );
        expect(
          loadedState.shippingHistory.length,
          equals(testState.shippingHistory.length),
        );

        // Verify production task details
        final loadedProduction = loadedState.activeProductions.first;
        final originalProduction = testState.activeProductions.first;
        expect(loadedProduction.id, equals(originalProduction.id));
        expect(
          loadedProduction.productId,
          equals(originalProduction.productId),
        );
        expect(loadedProduction.quantity, equals(originalProduction.quantity));
        expect(
          loadedProduction.durationSeconds,
          equals(originalProduction.durationSeconds),
        );
        expect(loadedProduction.isQueued, equals(originalProduction.isQueued));

        // Verify shipping order details
        final loadedShipping = loadedState.activeShippingOrders.first;
        final originalShipping = testState.activeShippingOrders.first;
        expect(loadedShipping.id, equals(originalShipping.id));
        expect(
          loadedShipping.totalRevenue,
          equals(originalShipping.totalRevenue),
        );
        expect(
          loadedShipping.items.length,
          equals(originalShipping.items.length),
        );
      } finally {
        await persistenceService.dispose();
      }
    });

    test('should reset game data correctly', () async {
      final persistenceService = GamePersistenceService();

      try {
        // Create and save a game state with data
        final testState = GameState(
          money: 500.0,
          materials: {'cardboard': 10},
          products: {'box': 5},
          activeProductions: [
            ProductionTask(
              id: 'test_prod',
              productId: 'box',
              startTime: DateTime.now(),
              durationSeconds: 600,
              quantity: 1,
              isQueued: false,
            ),
          ],
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        );

        await persistenceService.saveGameState(testState);

        // Reset the game
        await persistenceService.resetGameData();

        // Load the state
        final loadedState = await persistenceService.loadGameState();

        // Verify reset to default values
        expect(loadedState.money, equals(100.0)); // Default starting money
        expect(loadedState.materials, isEmpty);
        expect(loadedState.products, isEmpty);
        expect(loadedState.buildQuantityPreferences, isEmpty);
        expect(loadedState.activeProductions, isEmpty);
        expect(loadedState.activeShippingOrders, isEmpty);
        expect(loadedState.shippingHistory, isEmpty);
      } finally {
        await persistenceService.dispose();
      }
    });

    test('should handle empty database correctly', () async {
      final persistenceService = GamePersistenceService();

      try {
        // Load from empty database
        final loadedState = await persistenceService.loadGameState();

        // Should return default state
        expect(loadedState.money, equals(100.0));
        expect(loadedState.materials, isEmpty);
        expect(loadedState.products, isEmpty);
        expect(loadedState.buildQuantityPreferences, isEmpty);
        expect(loadedState.activeProductions, isEmpty);
        expect(loadedState.activeShippingOrders, isEmpty);
        expect(loadedState.shippingHistory, isEmpty);
      } finally {
        await persistenceService.dispose();
      }
    });

    test('should check save data existence after saving', () async {
      final persistenceService = GamePersistenceService();

      try {
        // Save some data
        await persistenceService.saveGameState(const GameState(
          money: 200.0,
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        ));

        // Now should have save data
        expect(await persistenceService.hasSaveData(), isTrue);
      } finally {
        await persistenceService.dispose();
      }
    });

    test('should save and load machines and contracts with saveGameStateOptimized', () async {
      final persistenceService = GamePersistenceService();

      try {
        final now = DateTime.now();
        final testState = GameState(
          money: 7500.0,
          autoBuyMachinesOwned: 4,
          autoBuyEnabled: true,
          autoBuyResourceCapacity: 25,
          autoBuyIntakeLevel: 2,
          autoSellMachinesOwned: 3,
          autoSellEnabled: true,
          autoSellThroughputLevel: 2,
          autoBuildMachinesOwned: {'basicParts': 2, 'electronics': 1},
          autoBuildEnabled: {'basicParts': true, 'electronics': true},
          autoBuildProductCapacity: {'basicParts': 30, 'electronics': 20},
          autoBuildThroughputLevel: {'basicParts': 2, 'electronics': 1},
          autoBuildPriorityOrder: {
            'basicParts': ['gear', 'wire'],
          },
          corporateContracts: [
            CorporateContract(
              id: 'contract_test_1',
              clientId: 'client_apex',
              title: 'Apex Supply',
              description: 'Urgent parts shipment',
              contractType: 'retail',
              targetProductId: 'box',
              requiredQuantity: 10,
              deliveredQuantity: 10,
              cashReward: 500.0,
              repReward: 20,
              expiresAt: now.add(const Duration(hours: 2)),
              status: ContractStatus.completed,
              createdAt: now.subtract(const Duration(hours: 1)),
              completedAt: now,
            ),
          ],
        );

        // Save using saveGameStateOptimized
        await persistenceService.saveGameStateOptimized(testState);

        // Load back
        final loadedState = await persistenceService.loadGameState();

        // Verify all machine counts and states
        expect(loadedState.money, equals(7500.0));
        expect(loadedState.autoBuyMachinesOwned, equals(4));
        expect(loadedState.autoBuyEnabled, isTrue);
        expect(loadedState.autoBuyResourceCapacity, equals(25));
        expect(loadedState.autoBuyIntakeLevel, equals(2));
        expect(loadedState.autoSellMachinesOwned, equals(3));
        expect(loadedState.autoSellEnabled, isTrue);
        expect(loadedState.autoSellThroughputLevel, equals(2));
        expect(loadedState.autoBuildMachinesOwned['basicParts'], equals(2));
        expect(loadedState.autoBuildMachinesOwned['electronics'], equals(1));
        expect(loadedState.autoBuildEnabled['basicParts'], isTrue);
        expect(loadedState.autoBuildProductCapacity['basicParts'], equals(30));
        expect(loadedState.autoBuildThroughputLevel['basicParts'], equals(2));
        expect(loadedState.autoBuildPriorityOrder['basicParts'], equals(['gear', 'wire']));

        // Verify contract persistence including completedAt
        expect(loadedState.corporateContracts.length, equals(1));
        final contract = loadedState.corporateContracts.first;
        expect(contract.id, equals('contract_test_1'));
        expect(contract.status, equals(ContractStatus.completed));
        expect(contract.completedAt, isNotNull);

        // Test incremental save after modifying machine counts
        final updatedState = loadedState.copyWith(
          autoBuyMachinesOwned: 5,
          autoSellMachinesOwned: 4,
          autoBuildMachinesOwned: {'basicParts': 3, 'electronics': 1},
        );

        persistenceService.markDirty('automation');
        await persistenceService.saveGameStateOptimized(updatedState);

        final reloadedState = await persistenceService.loadGameState();
        expect(reloadedState.autoBuyMachinesOwned, equals(5));
        expect(reloadedState.autoSellMachinesOwned, equals(4));
        expect(reloadedState.autoBuildMachinesOwned['basicParts'], equals(3));
      } finally {
        await persistenceService.dispose();
      }
    });
  });
}
