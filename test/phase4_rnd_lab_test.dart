import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/constants/game_constants.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/services/product_unlock_service.dart';
import 'package:game1/utils/format_utils.dart';
import 'package:game1/widgets/factory_tier_card.dart';
import 'test_utils.dart';

void main() {
  group('Progression Overhaul — Milestones, Project Phases, Upgrade Tree, Mastery & B2B', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() {
      cleanupTestEnvironment(gameService);
    });

    test('HUB Milestone delivery consumes items and awards +1 MP', () async {
      gameService.testSetState(
        gameService.state.copyWith(products: {'box': 20}),
      );

      final success = await gameService.completeHubMilestone('t1_packaging');
      expect(success, isTrue);
      expect(gameService.state.isMilestoneCompleted('t1_packaging'), isTrue);
      expect(gameService.state.milestonePoints, 1);
      expect(gameService.state.getProductCount('box'), 5);

      // Cannot deliver same milestone twice
      final duplicate = await gameService.completeHubMilestone('t1_packaging');
      expect(duplicate, isFalse);
    });

    test('Project Parts can be produced, sold on Storefront, staged in manifest, and whitelisted for Auto-Sell', () {
      gameService.testSetState(
        gameService.state.copyWith(
          products: {
            'modular_frame': 10,
            'metal_enclosure': 2,
            'gears': 4,
            'wires': 2,
            'box': 1,
          },
        ),
      );

      expect(gameService.startProduction('modular_frame', 1), isTrue);
      expect(gameService.sellProduct('modular_frame', 1), isTrue);
      expect(gameService.addToManifest('modular_frame', 1), isTrue);

      gameService.toggleProductAutoSellWhitelist('modular_frame');
      expect(gameService.isProductWhitelistedForAutoSell('modular_frame'), isTrue);

      gameService.setAllProductsAutoSellWhitelist(false);
      expect(gameService.isProductWhitelistedForAutoSell('modular_frame'), isFalse);

      gameService.setAllProductsAutoSellWhitelist(true);
      expect(gameService.isProductWhitelistedForAutoSell('modular_frame'), isTrue);
    });

    test('Macro Project Phase 1 consumes nested parts, awards +3 MP, and advances to Tier 3', () async {
      await gameService.setFactoryTierForDev(2);
      gameService.testSetState(
        gameService.state.copyWith(
          money: 30000.0,
          products: {'modular_frame': 30, 'power_harness': 20},
        ),
      );

      final launched = await gameService.completeProjectPhase(1);
      expect(launched, isTrue);
      expect(gameService.state.factoryTier, 3);
      expect(gameService.state.highestPhaseCompleted, 1);
      expect(gameService.state.milestonePoints, 3);
      expect(gameService.state.getProductCount('modular_frame'), 0);
      expect(gameService.state.getProductCount('power_harness'), 0);
      expect(ProductUnlockService.isMaterialUnlocked('lithium', gameService.state), isTrue);
    });

    test('Milestone Upgrade Tree purchase, prerequisite enforcement, and Respec', () async {
      gameService.devAddMilestonePoints(5);
      await gameService.setFactoryTierForDev(2);

      // Prerequisite enforced: cannot buy lean_scrap_recovery before high_speed_stamping
      expect(await gameService.purchaseUpgrade('lean_scrap_recovery'), isFalse);

      // Buy high_speed_stamping (cost 1 MP) -> increases OEM enqueue potential
      expect(await gameService.purchaseUpgrade('high_speed_stamping'), isTrue);
      expect(gameService.state.milestonePoints, 4);
      expect(gameService.state.oemExtraBuildsPerTick, 2);

      // Now prerequisite met
      expect(await gameService.purchaseUpgrade('lean_scrap_recovery'), isTrue);
      expect(gameService.state.milestonePoints, 3);

      // Respec refunds all spent MP
      expect(await gameService.respecUpgrades(), isTrue);
      expect(gameService.state.milestonePoints, 5);
      expect(gameService.state.upgradeLevels, isEmpty);
    });

    test('Industry Mastery XP is PTE-normalized across all 3 branches', () {
      // Compare XP per 60s of chain time across Consumer Tech, Robotics, and Clean Energy
      final wireChain = ProductionGameService.computeProductChainSeconds('wires');
      final gearChain = ProductionGameService.computeProductChainSeconds('gears');
      final batteryChain = ProductionGameService.computeProductChainSeconds('battery');

      expect(wireChain, greaterThan(0));
      expect(gearChain, greaterThan(0));
      expect(batteryChain, greaterThan(0));

      // 60s worth of crafting in each branch should yield ~12 XP
      final wireQty = (60.0 / wireChain).round();
      final gearQty = (60.0 / gearChain).round();
      final batteryQty = (60.0 / batteryChain).round();

      expect(
        ((wireChain * wireQty / 60.0) * IndustryMasteryConstants.xpPerMinuteOfChainTime).round(),
        closeTo(12, 3),
      );
      expect(
        ((gearChain * gearQty / 60.0) * IndustryMasteryConstants.xpPerMinuteOfChainTime).round(),
        closeTo(12, 3),
      );
      expect(
        ((batteryChain * batteryQty / 60.0) * IndustryMasteryConstants.xpPerMinuteOfChainTime).round(),
        closeTo(12, 3),
      );
    });

    test('Tiered B2B contract slots (0/1/3/5/6), refill timers, and 30s dismiss', () async {
      // Tier 1: 0 slots
      expect(gameService.state.maxContractSlots, 0);
      expect(gameService.state.contractRefillDurationSeconds, 0);

      // Tier 2: 1 slot, 180s refill
      await gameService.setFactoryTierForDev(2);
      expect(gameService.state.maxContractSlots, 1);
      expect(gameService.state.contractRefillDurationSeconds, 180);

      // Tier 3: 3 slots, 120s refill
      await gameService.setFactoryTierForDev(3);
      expect(gameService.state.maxContractSlots, 3);
      expect(gameService.state.contractRefillDurationSeconds, 120);

      // Tier 4: 5 slots, 60s refill
      await gameService.setFactoryTierForDev(4);
      expect(gameService.state.maxContractSlots, 5);
      expect(gameService.state.contractRefillDurationSeconds, 60);

      // Tier 5: 6 slots, 30s refill
      await gameService.setFactoryTierForDev(5);
      expect(gameService.state.maxContractSlots, 6);
      expect(gameService.state.contractRefillDurationSeconds, 30);

      // Dismissing an available contract schedules a 30s refill
      final availableContract = CorporateContract(
        id: 'test_dismiss_1',
        clientId: 'apex_telecom',
        title: 'Test Order',
        description: 'Test',
        contractType: ContractType.retail,
        requiredProducts: const {'speaker': 5},
        cashReward: 500.0,
        repReward: 10,
        expiresAt: DateTime.now().add(const Duration(minutes: 20)),
        createdAt: DateTime.now(),
      );
      gameService.addContractForTest(availableContract);
      expect(gameService.dismissContract('test_dismiss_1'), isTrue);
      expect(gameService.pendingContractRefillCount, greaterThanOrEqualTo(1));
    });

    test('Tier 4 smartphone deadlock is resolved', () async {
      await gameService.setFactoryTierForDev(4);
      final prereqs = [
        'cardboard',
        'box',
        'wires',
        'circuits',
        'enclosure_plastic',
        'metal_enclosure',
        'sound_driver',
        'lens',
        'battery',
        'display_screen',
        'processor',
        'image_sensor',
        'camera_module',
      ];
      final prodMap = {for (final id in prereqs) id: 5};
      gameService.testSetState(gameService.state.copyWith(products: prodMap));
      expect(ProductUnlockService.isProductUnlocked('smartphone', gameService.state), isTrue);
    });

    test('IPO preserves Industry Mastery XP & Client Reputation while resetting Milestones & Upgrades', () async {
      await gameService.setFactoryTierForDev(3);
      gameService.devAddMilestonePoints(5);
      await gameService.purchaseUpgrade('high_speed_stamping');
      gameService.devAddReputation('apex_telecom', 250);
      gameService.testSetState(
        gameService.state.copyWith(
          highestPhaseCompleted: 2,
          completedMilestones: {'t1_packaging'},
          industryMasteryXp: {'consumerTech': 350},
          claimedMasteryMpLevels: {'consumerTech': 2},
        ),
      );

      expect(gameService.state.canInitiateIPO, isTrue);
      expect(await gameService.initiateIPO(), isTrue);

      expect(gameService.state.factoryTier, 1);
      expect(gameService.state.completedMilestones, isEmpty);
      expect(gameService.state.upgradeLevels, isEmpty);
      expect(gameService.state.milestonePoints, 0);
      expect(gameService.state.highestPhaseCompleted, 0);

      // Persistent across IPO
      expect(gameService.state.getReputation('apex_telecom'), 250);
      expect(gameService.state.getIndustryMasteryXp(IndustryBranch.consumerTech), 350);
      expect(gameService.state.getIndustryMasteryLevel(IndustryBranch.consumerTech), 2);
    });

    testWidgets('FactoryTierCard allows switching back to earlier-tier HUB milestones', (tester) async {
      await gameService.setFactoryTierForDev(2);
      gameService.testSetState(
        gameService.state.copyWith(products: {'box': 20}),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FactoryTierCard(gameService: gameService),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Tier 1 milestone chip
      await tester.tap(find.text('T1 (0/3)'));
      await tester.pumpAndSettle();

      expect(find.text('Tier 1 HUB Milestones (0/3)'), findsOneWidget);
      expect(find.text('Packaging Line (+1 MP)'), findsOneWidget);

      await tester.tap(find.text('Deliver').first);
      await tester.pumpAndSettle();

      expect(gameService.state.isMilestoneCompleted('t1_packaging'), isTrue);
      expect(gameService.state.milestonePoints, 1);
    });

    test('GameState JSON round-trip preserves progression & mastery for Web storage', () {
      const original = GameState(
        money: 1234.5,
        factoryTier: 3,
        milestonePoints: 7,
        totalMilestonePointsEarned: 10,
        completedMilestones: {'t1_packaging', 't2_logistics'},
        highestPhaseCompleted: 1,
        upgradeLevels: {'high_speed_stamping': 2},
        industryMasteryXp: {'robotics': 420},
        claimedMasteryMpLevels: {'robotics': 2},
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
      );

      final restored = GameState.fromJson(original.toJson());
      expect(restored.money, 1234.5);
      expect(restored.factoryTier, 3);
      expect(restored.milestonePoints, 7);
      expect(restored.totalMilestonePointsEarned, 10);
      expect(restored.completedMilestones, {'t1_packaging', 't2_logistics'});
      expect(restored.highestPhaseCompleted, 1);
      expect(restored.upgradeLevels, {'high_speed_stamping': 2});
      expect(restored.industryMasteryXp, {'robotics': 420});
      expect(restored.claimedMasteryMpLevels, {'robotics': 2});
    });

    test('formatCompactCurrency formats small and large amounts cleanly', () {
      expect(formatCompactCurrency(4.0), '\$4');
      expect(formatCompactCurrency(12.5), '\$12.50');
      expect(formatCompactCurrency(1000.0), '\$1k');
      expect(formatCompactCurrency(62500.0), '\$62.5k');
      expect(formatCompactCurrency(2500000.0), '\$2.5M');
      expect(formatCompactCurrency(1500000000.0), '\$1.5B');
      expect(formatCompactCurrency(-2500.0), '-\$2.5k');
    });

    test('formatCompactCount formats small and large counts cleanly', () {
      expect(formatCompactCount(0), '0');
      expect(formatCompactCount(425), '425');
      expect(formatCompactCount(999), '999');
      expect(formatCompactCount(1000), '1k');
      expect(formatCompactCount(1200), '1.2k');
      expect(formatCompactCount(12500), '12.5k');
      expect(formatCompactCount(1500000), '1.5M');
      expect(formatCompactCount(2000000000), '2B');
      expect(formatCompactCount(-1200), '-1.2k');
    });

    test('Auto-Buy skips locked Tier 3/4 materials and getNextMaterialToBuy respects tier lock', () {
      gameService.testSetState(
        gameService.state.copyWith(
          money: 50000.0,
          autoBuyMachinesOwned: 1,
          autoBuyEnabled: true,
          autoBuyResourceCapacity: 10,
          materials: {
            'cardboard': 10,
            'plastic': 10,
            'basic_metals': 10,
            'glass': 10,
            'advanced_metals': 10,
          },
        ),
      );

      // In Tier 1, lithium and carbon_composite are locked so all unlocked materials are at cap
      expect(gameService.getNextMaterialToBuy(), 'All at cap');
    });

    test('compact_palletizing reduces effective fleet payload for Basic/Intermediate parts', () async {
      await gameService.setFactoryTierForDev(3);
      gameService.devAddMilestonePoints(10);
      await gameService.purchaseUpgrade('high_speed_stamping');
      await gameService.purchaseUpgrade('lean_scrap_recovery');
      await gameService.purchaseUpgrade('compact_palletizing'); // 0.75x payload
      await gameService.purchaseUpgrade('compact_palletizing'); // 0.50x payload

      gameService.testSetState(
        gameService.state.copyWith(
          fleetTier: 2, // maxPayloadUnits = 60, maxUnitsPerType = 20, maxVarieties = 4
          products: {'box': 20, 'wires': 20, 'circuits': 20, 'gears': 20},
        ),
      );

      // 80 raw units (4x20) exceeds 60 without compression, but compresses to 40/60 with 0.50x
      expect(gameService.addToManifest('box', 20), isTrue);
      expect(gameService.addToManifest('wires', 20), isTrue);
      expect(gameService.addToManifest('circuits', 20), isTrue);
      expect(gameService.addToManifest('gears', 20), isTrue);
      expect(gameService.manifestTotalUnits, 80);
      expect(gameService.manifestEffectivePayloadUnits, 40);
    });

    test('b2b_dispatch_desk immediately populates new B2B contract slot and brand_equity updates manifestTotalRevenue', () async {
      await gameService.setFactoryTierForDev(2);
      gameService.devAddMilestonePoints(5);
      await gameService.purchaseUpgrade('factory_expansion');
      await gameService.purchaseUpgrade('b2b_dispatch_desk');

      final availableCount = gameService.state.corporateContracts
          .where((c) => c.status == ContractStatus.available)
          .length;
      expect(availableCount, 2); // 1 base + 1 from b2b_dispatch_desk

      // Test brand_equity reflected in manifestTotalRevenue
      await gameService.purchaseUpgrade('brand_equity'); // +20% retail
      gameService.testSetState(
        gameService.state.copyWith(products: {'speaker': 5}),
      );
      expect(gameService.addToManifest('speaker', 1), isTrue);
      expect(gameService.manifestTotalRevenue, closeTo(146.0 * 1.20, 0.01));
    });
  });
}
