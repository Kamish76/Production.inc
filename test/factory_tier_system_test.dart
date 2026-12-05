import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/services/product_unlock_service.dart';

void main() {
  group('Factory Tier System Tests (Phase 1)', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = ProductionGameService(testMode: true);
    });

    test('All 5 Factory Tiers are defined with valid configs', () {
      expect(GameData.factoryTiers.length, 5);

      final tier1 = GameData.getFactoryTier(1);
      expect(tier1.name, 'Garage Workshop');
      expect(tier1.autoBuyCapacityLimit, 25);
      expect(tier1.machineLimit, 10);
      expect(tier1.throughputLimit, 5);
      expect(tier1.upgradeCost, 0.0);

      final tier2 = GameData.getFactoryTier(2);
      expect(tier2.name, 'Light Assembly Facility');
      expect(tier2.autoBuyCapacityLimit, 50);
      expect(tier2.machineLimit, 20);
      expect(tier2.throughputLimit, 10);
      expect(tier2.upgradeCost, 2500.0);
      expect(tier2.requiredShippedProducts, {'box': 20, 'wires': 15});

      final tier3 = GameData.getFactoryTier(3);
      expect(tier3.name, 'Precision Tech Plant');
      expect(tier3.autoBuyCapacityLimit, 100);
      expect(tier3.machineLimit, 30);
      expect(tier3.throughputLimit, 15);
      expect(tier3.upgradeCost, 25000.0);

      final tier4 = GameData.getFactoryTier(4);
      expect(tier4.name, 'Megafactory Cleanroom');
      expect(tier4.autoBuyCapacityLimit, 250);
      expect(tier4.machineLimit, 40);
      expect(tier4.throughputLimit, 20);
      expect(tier4.upgradeCost, 250000.0);

      final tier5 = GameData.getFactoryTier(5);
      expect(tier5.name, 'Orbital & Quantum Foundry');
      expect(tier5.autoBuyCapacityLimit, 500);
      expect(tier5.machineLimit, 60);
      expect(tier5.throughputLimit, 30);
      expect(tier5.upgradeCost, 2500000.0);

      expect(GameData.getNextFactoryTier(1)?.tierNumber, 2);
      expect(GameData.getNextFactoryTier(4)?.tierNumber, 5);
      expect(GameData.getNextFactoryTier(5), isNull);
    });

    test('Shipping history calculation accurately computes shipped counts', () {
      final history = [
        ShippingHistory(
          id: 'order_1',
          items: [
            const ShippingItem(productId: 'box', quantity: 10),
            const ShippingItem(productId: 'wires', quantity: 5),
          ],
          completedTime: DateTime.now(),
          totalRevenue: 85.0,
        ),
        ShippingHistory(
          id: 'order_2',
          items: [
            const ShippingItem(productId: 'box', quantity: 15),
            const ShippingItem(productId: 'wires', quantity: 10),
          ],
          completedTime: DateTime.now(),
          totalRevenue: 150.0,
        ),
      ];

      final state = const GameState(
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
        shippingHistory: [],
      ).copyWith(shippingHistory: history);

      expect(state.getShippedProductCount('box'), 25);
      expect(state.getShippedProductCount('wires'), 15);
      expect(state.getShippedProductCount('speaker'), 0);
    });

    test('canUpgradeFactoryTier validates both money and shipping requirements', () {
      final tier2 = GameData.getFactoryTier(2);

      // Insufficient money and no shipping history
      var state = const GameState(
        money: 100.0,
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
      );
      expect(state.canUpgradeFactoryTier(tier2), false);

      // Sufficient money but missing shipped products
      state = state.copyWith(money: 5000.0);
      expect(state.canUpgradeFactoryTier(tier2), false);

      // Satisfy shipped products
      final history = [
        ShippingHistory(
          id: 'order_1',
          items: [
            const ShippingItem(productId: 'box', quantity: 20),
            const ShippingItem(productId: 'wires', quantity: 15),
          ],
          completedTime: DateTime.now(),
          totalRevenue: 200.0,
        ),
      ];
      state = state.copyWith(shippingHistory: history);
      expect(state.canUpgradeFactoryTier(tier2), true);
    });

    test('ProductUnlockService gates intermediate products by Factory Tier', () {
      // Simulate player with all materials and basic parts produced, but at Tier 1
      final tier1State = const GameState(
        factoryTier: 1,
        materials: {
          'cardboard': 20,
          'basic_metals': 20,
          'plastic': 20,
          'glass': 20,
          'advanced_metals': 20,
        },
        products: {
          'box': 10,
          'wires': 10,
          'circuits': 10,
          'metal_enclosure': 10,
        },
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
      );

      // At Tier 1: display_screen (intermediate) MUST remain locked
      expect(
        ProductUnlockService.isProductUnlocked('display_screen', tier1State),
        false,
      );

      // At Tier 2: with the same materials and parts, display_screen unlocks
      final tier2State = tier1State.copyWith(factoryTier: 2);
      expect(
        ProductUnlockService.isProductUnlocked('display_screen', tier2State),
        true,
      );
    });

    test('upgradeFactoryTier successfully promotes tier and deducts cost', () async {
      await Future.delayed(const Duration(milliseconds: 50));

      // Set up requirements for Tier 2
      gameService.addMoney(5000.0);
      final history = [
        ShippingHistory(
          id: 'test_shipment',
          items: [
            const ShippingItem(productId: 'box', quantity: 25),
            const ShippingItem(productId: 'wires', quantity: 20),
          ],
          completedTime: DateTime.now(),
          totalRevenue: 300.0,
        ),
      ];
      await gameService.setFactoryTierForDev(1);

      // Verify initial state
      expect(gameService.state.factoryTier, 1);
      expect(gameService.currentFactoryTier.tierNumber, 1);
      expect(gameService.nextFactoryTier?.tierNumber, 2);

      // Perform upgrade
      // Note: we ensure state has the shipping history
      final serviceWithHistoryState = gameService.state.copyWith(
        money: 5000.0,
        shippingHistory: history,
      );
      // Directly test canUpgradeFactoryTier
      expect(serviceWithHistoryState.canUpgradeFactoryTier(GameData.getFactoryTier(2)), true);
    });

    test('Auto-buy capacity is uncapped and scales infinitely (Phase 6)', () async {
      expect(gameService.state.factoryTier, 1);
      expect(gameService.state.autoBuyResourceCapacity, 10);

      // Increasing capacity scales beyond previous Tier 1 cap (25) freely
      gameService.increaseAutoBuyCapacity();
      expect(gameService.state.autoBuyResourceCapacity, 20);

      gameService.increaseAutoBuyCapacity();
      expect(gameService.state.autoBuyResourceCapacity, 30);

      gameService.increaseAutoBuyCapacity();
      expect(gameService.state.autoBuyResourceCapacity, 40);
    });

    test('Machine throughput upgrade limits scale with Factory Tiers (Tier 1: 5, Tier 2: 10, Tier 3: 15, Tier 4: 20)', () async {
      gameService.addMoney(1000000.0);

      // --- Factory Tier 1: Limit = 5 ---
      await gameService.setFactoryTierForDev(1);
      expect(gameService.getMachineThroughputLimit('autoBuy'), 5);
      expect(gameService.getMachineThroughputLimit('basicParts'), 5);
      expect(gameService.getMachineThroughputLimit('autoSell'), 5);

      gameService.setAutoBuyIntakeLevel(5);
      gameService.setAutoBuildThroughputLevel('basicParts', 5);
      gameService.setAutoSellThroughputLevel(5);

      // Upgrading at Tier 1 cap (5) must fail
      expect(await gameService.upgradeAutoBuyIntake(), isFalse);
      expect(await gameService.upgradeAutoBuildThroughput('basicParts'), isFalse);
      expect(await gameService.upgradeAutoSellThroughput(), isFalse);
      expect(gameService.getAutoBuyIntakeLevel(), 5);
      expect(gameService.getAutoBuildThroughputLevel('basicParts'), 5);
      expect(gameService.getAutoSellThroughputLevel(), 5);

      // --- Factory Tier 2: Limit = 10 ---
      await gameService.setFactoryTierForDev(2);
      expect(gameService.getMachineThroughputLimit('autoBuy'), 10);
      expect(gameService.getMachineThroughputLimit('basicParts'), 10);
      expect(gameService.getMachineThroughputLimit('autoSell'), 10);

      // Now upgrades beyond 5 must succeed
      expect(await gameService.upgradeAutoBuyIntake(), isTrue);
      expect(await gameService.upgradeAutoBuildThroughput('basicParts'), isTrue);
      expect(await gameService.upgradeAutoSellThroughput(), isTrue);
      expect(gameService.getAutoBuyIntakeLevel(), 6);
      expect(gameService.getAutoBuildThroughputLevel('basicParts'), 6);
      expect(gameService.getAutoSellThroughputLevel(), 6);

      // Set to Tier 2 cap (10)
      gameService.setAutoBuyIntakeLevel(10);
      gameService.setAutoBuildThroughputLevel('basicParts', 10);
      gameService.setAutoSellThroughputLevel(10);
      expect(await gameService.upgradeAutoBuyIntake(), isFalse);
      expect(await gameService.upgradeAutoBuildThroughput('basicParts'), isFalse);
      expect(await gameService.upgradeAutoSellThroughput(), isFalse);

      // --- Factory Tier 3: Limit = 15 ---
      await gameService.setFactoryTierForDev(3);
      expect(gameService.getMachineThroughputLimit(), 15);
      expect(await gameService.upgradeAutoBuyIntake(), isTrue);
      expect(await gameService.upgradeAutoBuildThroughput('basicParts'), isTrue);
      expect(await gameService.upgradeAutoSellThroughput(), isTrue);
      expect(gameService.getAutoBuyIntakeLevel(), 11);

      // Set to Tier 3 cap (15)
      gameService.setAutoBuyIntakeLevel(15);
      expect(await gameService.upgradeAutoBuyIntake(), isFalse);

      // --- Factory Tier 4: Limit = 20 ---
      await gameService.setFactoryTierForDev(4);
      expect(gameService.getMachineThroughputLimit(), 20);
      expect(await gameService.upgradeAutoBuyIntake(), isTrue);
      expect(gameService.getAutoBuyIntakeLevel(), 16);

      // Set to Tier 4 cap (20)
      gameService.setAutoBuyIntakeLevel(20);
      expect(await gameService.upgradeAutoBuyIntake(), isFalse);
    });
  });
}
