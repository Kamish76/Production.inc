import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game1/constants/game_constants.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/services/product_unlock_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

GameState createTestState({
  double money = 100.0,
  int factoryTier = 1,
  int fleetTier = 1,
  int highestPhaseCompleted = 0,
  int prestigeCount = 0,
  int goldenShares = 0,
  int lifetimeGoldenShares = 0,
  double lifetimeRevenue = 0.0,
  int lifetimeUnitsShipped = 0,
  Set<String> unlockedPrestigePerks = const {},
  Map<String, int> materials = const {},
  Map<String, int> products = const {},
  int autoBuyMachinesOwned = 0,
  Map<String, int> autoBuildMachinesOwned = const {},
  List<ShippingHistory> shippingHistory = const [],
}) {
  return GameState(
    money: money,
    factoryTier: factoryTier,
    fleetTier: fleetTier,
    highestPhaseCompleted: highestPhaseCompleted,
    prestigeCount: prestigeCount,
    goldenShares: goldenShares,
    lifetimeGoldenShares: lifetimeGoldenShares,
    lifetimeRevenue: lifetimeRevenue,
    lifetimeUnitsShipped: lifetimeUnitsShipped,
    unlockedPrestigePerks: unlockedPrestigePerks,
    materials: materials,
    products: products,
    autoBuyMachinesOwned: autoBuyMachinesOwned,
    autoBuildMachinesOwned: autoBuildMachinesOwned,
    shippingHistory: shippingHistory,
    autoBuildEnabled: const {},
    lastAutoBuildTick: const {},
    autoBuildProductCapacity: const {},
  );
}

void main() {
  group('Phase 5: Prestige / Initial Public Offering (IPO) System', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() {
      gameService.dispose();
    });

    group('1. Prestige Constants & Catalog Definitions', () {
      test('Thresholds and conversion rates match design specifications', () {
        expect(PrestigeConstants.ipoNetWorthThreshold, 1000000.0);
        expect(PrestigeConstants.ipoMaxNetWorthThreshold, 10000000.0);
        expect(PrestigeConstants.ipoMinFactoryTier, 4);
        expect(PrestigeConstants.goldenShareNetWorthUnit, 1000000.0);
        expect(PrestigeConstants.goldenShareRevenueUnit, 1000000.0);
        expect(PrestigeConstants.speedBoostPerGoldenShare, 0.03);
        expect(PrestigeConstants.maxPrestigeSpeedMultiplier, 2.5);
        expect(PrestigeConstants.angelSeedCapitalAmount, 2500.0);
        expect(PrestigeConstants.quantumWarpSpeedBonus, 1.25);
      });

      test('All 4 Venture Perks are cataloged with distinct perks and costs', () {
        expect(GameData.prestigePerks.length, 4);

        final instant = GameData.getPrestigePerk(PrestigeConstants.perkInstantMachines);
        expect(instant, isNotNull);
        expect(instant!.goldenShareCost, 4);

        final blueprints = GameData.getPrestigePerk(PrestigeConstants.perkPrototypeBlueprints);
        expect(blueprints, isNotNull);
        expect(blueprints!.goldenShareCost, 12);

        final angel = GameData.getPrestigePerk(PrestigeConstants.perkAngelSeedCapital);
        expect(angel, isNotNull);
        expect(angel!.goldenShareCost, 6);

        final warp = GameData.getPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch);
        expect(warp, isNotNull);
        expect(warp!.goldenShareCost, 16);
      });

      test('Tier 5 Quantum & Orbital products exist with valid values', () {
        final qProcessor = GameData.getProduct('quantum_processor');
        expect(qProcessor, isNotNull);
        expect(qProcessor!.sellPrice, 1800.0);

        final qCore = GameData.getProduct('quantum_core');
        expect(qCore, isNotNull);
        expect(qCore!.sellPrice, 4200.0);

        final satellite = GameData.getProduct('orbital_satellite');
        expect(satellite, isNotNull);
        expect(satellite!.sellPrice, 18500.0);
      });
    });

    group('2. Corporate Net Worth Valuation', () {
      test('Calculates valuation from cash, materials, products, and machine investments', () {
        // Material costs: cardboard = $1 (100 -> $100), plastic = $2 (50 -> $100) -> $200
        // Products: box = $4 (50 -> $200)
        // Machines: 2 auto-buy ($1,000 ea) + 1 auto-build ($1,000 ea) = $3,000
        // Cash: $5,000
        // Total Net Worth = $5,000 + $200 + $200 + $3,000 = $8,400
        final state = createTestState(
          money: 5000.0,
          materials: {'cardboard': 100, 'plastic': 50},
          products: {'box': 50},
          autoBuyMachinesOwned: 2,
          autoBuildMachinesOwned: {'basicParts': 1},
        );

        expect(state.totalMaterialsMarketValue, 200.0);
        expect(state.totalProductsMarketValue, 200.0);
        expect(state.totalMachineCapitalValue, 3000.0);
        expect(state.netWorth, 8400.0);
      });
    });

    group('3. IPO Eligibility & Golden Shares Yield', () {
      test('Cannot initiate IPO below \$1,000,000 net worth', () {
        final state = createTestState(money: 999999.0);
        expect(state.canInitiateIPO, false);
        expect(state.pendingGoldenShares, 0);
      });

      test('Qualifies for IPO at Tier 4+ and \$1,000,000 and calculates diminishing-returns Golden Shares accurately', () {
        // Net worth: $1,250,000 -> floor(3 * sqrt(1.25)) = 3 shares
        // Revenue: $4,000,000 -> floor(2 * sqrt(4.0)) = 4 shares
        // Phase 3 -> +6 shares
        // Total pending: 3 + 4 + 6 = 13 Golden Shares
        final history = [
          ShippingHistory(
            id: 'order_1',
            items: const [
              ShippingItem(productId: 'speaker', quantity: 200),
              ShippingItem(productId: 'camera', quantity: 150),
            ],
            completedTime: DateTime.now(),
            totalRevenue: 4000000.0,
          ),
        ];

        final state = createTestState(
          factoryTier: 4,
          highestPhaseCompleted: 3,
          money: 1250000.0,
          shippingHistory: history,
        );

        expect(state.canInitiateIPO, true);
        expect(state.currentRunUnitsShipped, 350);
        expect(state.currentRunRevenue, 4000000.0);
        expect(state.pendingGoldenShares, 13);
      });
    });

    group('4. Build Speed Multiplier Mechanics', () {
      test('Golden Shares grant +3% speed per lifetime share, capped at 2.5x', () {
        final state0 = createTestState(goldenShares: 0);
        expect(state0.prestigeSpeedMultiplier, 1.0);

        final state5 = createTestState(goldenShares: 5);
        expect(state5.prestigeSpeedMultiplier, closeTo(1.15, 0.001));

        final state10 = createTestState(goldenShares: 10);
        expect(state10.prestigeSpeedMultiplier, closeTo(1.30, 0.001));

        final state100 = createTestState(goldenShares: 100);
        expect(state100.prestigeSpeedMultiplier, 2.5);
      });

      test('Production duration scales down with prestigeSpeedMultiplier in service', () {
        // Base wires production time: 5.0s
        final baseDuration = gameService.getAdjustedProductionTime('wires', 5.0);
        expect(baseDuration, 5.0);

        // Grant 10 Golden Shares (+30% speed -> 1.30x speed multiplier)
        gameService.devAddGoldenShares(10);
        expect(gameService.state.goldenShares, 10);
        expect(gameService.state.prestigeSpeedMultiplier, closeTo(1.30, 0.001));

        final boostedDuration = gameService.getAdjustedProductionTime('wires', 5.0);
        expect(boostedDuration, closeTo(5.0 / 1.30, 0.01));
      });
    });

    group('5. Venture Perks Integration', () {
      test('Unlocking perks deducts Golden Shares and marks perk as owned', () async {
        gameService.devAddGoldenShares(10);
        expect(gameService.state.goldenShares, 10);

        // Cannot unlock non-existent perk
        final fakeSuccess = await gameService.unlockPrestigePerk('fake_perk');
        expect(fakeSuccess, false);

        // Cannot unlock when shares insufficient
        final warpPerk = GameData.getPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch)!;
        expect(warpPerk.goldenShareCost, 16);
        final cannotAfford = await gameService.unlockPrestigePerk(warpPerk.id);
        expect(cannotAfford, false);

        // Successfully unlock Instant Machines (cost: 4)
        final success = await gameService.unlockPrestigePerk(PrestigeConstants.perkInstantMachines);
        expect(success, true);
        expect(gameService.state.goldenShares, 6);
        expect(gameService.state.hasPrestigePerk(PrestigeConstants.perkInstantMachines), true);

        // Cannot unlock already owned perk
        final reUnlock = await gameService.unlockPrestigePerk(PrestigeConstants.perkInstantMachines);
        expect(reUnlock, false);
      });

      test('Quantum Warp Dispatch perk reduces shipping time and increases simultaneous slots', () async {
        // Fleet Tier 1 starts with 2 simultaneous shipments
        expect(gameService.state.maxSimultaneousShipments, 2);

        gameService.devAddGoldenShares(16);
        await gameService.unlockPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch);

        expect(gameService.state.hasPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch), true);
        expect(gameService.state.maxSimultaneousShipments, 3); // Fleet Tier 1 (2) + Warp Bonus (1) = 3
        expect(gameService.state.logisticsSpeedMultiplier, closeTo(1.25, 0.001));
      });

      test('Quantum & Orbital products unlock at Factory Tier 5 once prerequisites are built', () async {
        expect(gameService.state.factoryTier, 1);
        expect(ProductUnlockService.isProductUnlocked('quantum_processor', gameService.state), false);
        expect(ProductUnlockService.isProductUnlocked('orbital_satellite', gameService.state), false);

        await gameService.setFactoryTierForDev(5);
        gameService.testSetState(
          gameService.state.copyWith(
            products: {
              'box': 5,
              'microcontroller': 5,
              'neural_chip': 5,
              'quantum_processor': 5,
              'power_core': 5,
              'quantum_core': 5,
              'carbon_chassis': 5,
              'solar_panel': 5,
            },
          ),
        );
        expect(ProductUnlockService.isProductUnlocked('quantum_processor', gameService.state), true);
        expect(ProductUnlockService.isProductUnlocked('quantum_core', gameService.state), true);
        expect(ProductUnlockService.isProductUnlocked('orbital_satellite', gameService.state), true);
      });
    });

    group('6. Full IPO Execution & Reset/Persist Boundaries', () {
      test('IPO resets run inventory/tier but preserves Golden Shares and lifetime stats', () async {
        // Set up rich corporate state at Factory Tier 4+
        await gameService.setFactoryTierForDev(4);
        await gameService.setFleetTierForDev(2);

        // Set money to exactly $1.5M
        gameService.devSetMoney(1500000.0);

        // Add $1M revenue shipped
        final testOrder = ShippingHistory(
          id: 'hist_1',
          items: const [ShippingItem(productId: 'wires', quantity: 100)],
          completedTime: DateTime.now(),
          totalRevenue: 1000000.0,
        );
        gameService.devSetShippingHistory([testOrder]);

        expect(gameService.state.canInitiateIPO, true);
        // floor(3*sqrt(1.5)) = 3 + floor(2*sqrt(1.0)) = 2 -> 5 shares
        expect(gameService.state.pendingGoldenShares, 5);

        // Initiate IPO
        final success = await gameService.initiateIPO();
        expect(success, true);

        final postIpoState = gameService.state;

        // Reset boundaries
        expect(postIpoState.money, 100.0); // Standard starting cash (no Angel perk yet)
        expect(postIpoState.materials.isEmpty, true);
        expect(postIpoState.products.isEmpty, true);
        expect(postIpoState.activeProductions.isEmpty, true);
        expect(postIpoState.activeShippingOrders.isEmpty, true);
        expect(postIpoState.factoryTier, 1);
        expect(postIpoState.fleetTier, 1);
        expect(postIpoState.milestonePoints, 0);
        expect(postIpoState.upgradeLevels, isEmpty);

        // Persist boundaries
        expect(postIpoState.prestigeCount, 1);
        expect(postIpoState.goldenShares, 5);
        expect(postIpoState.lifetimeGoldenShares, 5);
        expect(postIpoState.lifetimeUnitsShipped, 100);
        expect(postIpoState.lifetimeRevenue, 1000000.0);
        expect(postIpoState.prestigeSpeedMultiplier, closeTo(1.15, 0.001)); // 1.0 + 5 * 0.03 = 1.15
      });

      test('Angel Investor Seed Capital grants \$2,500 startup cash on subsequent IPOs', () async {
        // Unlock Angel perk
        gameService.devAddGoldenShares(10);
        await gameService.unlockPrestigePerk(PrestigeConstants.perkAngelSeedCapital);
        expect(gameService.state.hasPrestigePerk(PrestigeConstants.perkAngelSeedCapital), true);

        // Give Tier 4 + enough cash to qualify for IPO
        await gameService.setFactoryTierForDev(4);
        gameService.devSetMoney(1000000.0);
        expect(gameService.state.canInitiateIPO, true);

        await gameService.initiateIPO();

        // Starting cash should be $2,500.00 instead of $100.00
        expect(gameService.state.money, 2500.0);
        expect(gameService.state.hasPrestigePerk(PrestigeConstants.perkAngelSeedCapital), true);
      });
    });

    group('7. Database Persistence Round-Trip (v10)', () {
      late String testDbName;

      setUp(() async {
        testDbName = 'test_db_prestige_${DateTime.now().microsecondsSinceEpoch}.db';
        GamePersistenceService.initializeDatabaseFactory(testDatabaseName: testDbName);

        final dbPath = await sqflite.getDatabasesPath();
        final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
        await sqflite.databaseFactory.deleteDatabase(fullPath);
      });

      tearDown(() async {
        final dbPath = await sqflite.getDatabasesPath();
        final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
        await sqflite.databaseFactory.deleteDatabase(fullPath);
      });

      test('Saves and loads all Phase 5 prestige stats and perks from SQLite v10', () async {
        final persistence = GamePersistenceService();

        final savedState = createTestState(
          money: 2500.0,
          prestigeCount: 3,
          goldenShares: 24,
          lifetimeGoldenShares: 45,
          lifetimeRevenue: 2850000.0,
          lifetimeUnitsShipped: 4200,
          unlockedPrestigePerks: {
            PrestigeConstants.perkInstantMachines,
            PrestigeConstants.perkAngelSeedCapital,
            PrestigeConstants.perkPrototypeBlueprints,
          },
        );

        await persistence.saveGameState(savedState);

        final loadedState = await persistence.loadGameState();

        expect(loadedState.prestigeCount, 3);
        expect(loadedState.goldenShares, 24);
        expect(loadedState.lifetimeGoldenShares, 45);
        expect(loadedState.lifetimeRevenue, 2850000.0);
        expect(loadedState.lifetimeUnitsShipped, 4200);
        expect(loadedState.unlockedPrestigePerks.length, 3);
        expect(loadedState.hasPrestigePerk(PrestigeConstants.perkInstantMachines), true);
        expect(loadedState.hasPrestigePerk(PrestigeConstants.perkAngelSeedCapital), true);
        expect(loadedState.hasPrestigePerk(PrestigeConstants.perkPrototypeBlueprints), true);
        expect(loadedState.hasPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch), false);

        await persistence.dispose();
      });

      test('resetRunDataForPrestige clears inventory while keeping prestige metrics', () async {
        final persistence = GamePersistenceService();

        final initial = createTestState(
          money: 2500.0,
          materials: {'plastic': 500},
          products: {'wires': 200},
          prestigeCount: 2,
          goldenShares: 18,
          lifetimeGoldenShares: 30,
          lifetimeRevenue: 1500000.0,
          lifetimeUnitsShipped: 1200,
          unlockedPrestigePerks: {PrestigeConstants.perkAngelSeedCapital},
        );

        await persistence.saveGameState(initial);
        await persistence.resetRunDataForPrestige(initial);

        final loaded = await persistence.loadGameState();
        expect(loaded.money, 2500.0);
        expect(loaded.materials.isEmpty, true);
        expect(loaded.products.isEmpty, true);
        expect(loaded.prestigeCount, 2);
        expect(loaded.goldenShares, 18);
        expect(loaded.lifetimeGoldenShares, 30);
        expect(loaded.hasPrestigePerk(PrestigeConstants.perkAngelSeedCapital), true);

        await persistence.dispose();
      });
    });
  });
}
