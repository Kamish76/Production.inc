// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/constants/game_constants.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/economy_calculator.dart';
import 'package:game1/services/production_game_service.dart';

void main() {
  group('EconomyCalculator — Per-Tier Progression & Upgrade Analysis Suite', () {
    test('computeRecursiveBom computes leaf material cost, unit count, and chain time accurately', () {
      // Box: 3 cardboard ($1 each) = $3, 3 raw units, 3.0s direct craft
      final boxBom = EconomyCalculator.computeRecursiveBom('box');
      expect(boxBom.rawMaterialCost, closeTo(3.0, 0.01));
      expect(boxBom.rawMaterialUnits, equals(3));
      expect(boxBom.chainCraftTime, closeTo(3.0, 0.01));
      expect(boxBom.stageProductCounts['box'], equals(1));

      // Multi-stage products must have strictly greater chain time, raw units, and BOM than direct step
      final speakerBom = EconomyCalculator.computeRecursiveBom('speaker');
      expect(speakerBom.rawMaterialCost, greaterThan(10.0));
      expect(speakerBom.rawMaterialUnits, greaterThan(5));
      expect(speakerBom.chainCraftTime, greaterThan(25.0));
      expect(speakerBom.stageProductCounts.length, greaterThan(1));

      final satelliteBom = EconomyCalculator.computeRecursiveBom('orbital_satellite');
      expect(satelliteBom.rawMaterialCost, greaterThan(100.0));
      expect(satelliteBom.rawMaterialUnits, greaterThan(20));
      expect(satelliteBom.chainCraftTime, greaterThan(55.0));
    });

    test('throughputUpgradeTotalCost and machinePurchaseTotalCost match live geometric formulas', () {
      final gameService = ProductionGameService(testMode: true);
      addTearDown(gameService.dispose);

      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 1), 0.0);
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 2), closeTo(1000.0, 0.01));
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 3), closeTo(2150.0, 0.01));
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 30), greaterThan(350000.0));

      // Verify machinePurchaseTotalCost matches ProductionGameService.getMachinePrice sum
      double expectedTenMachines = 0.0;
      for (int i = 0; i < 10; i++) {
        expectedTenMachines += gameService.getMachinePrice('autoBuy', i);
      }
      expect(
        EconomyCalculator.machinePurchaseTotalCost(0, 10),
        closeTo(expectedTenMachines, 0.01),
      );
    });

    test('Auto-Buy intake math matches live ProductionGameService across levels (incl. 1288/5s)', () {
      final gameService = ProductionGameService(testMode: true);
      addTearDown(gameService.dispose);

      // Verify exact match with live engine across intake levels
      gameService.setAutoBuyMachineCount(46);
      for (final lvl in [1, 10, 20, 30, 45]) {
        gameService.setAutoBuyIntakeLevel(lvl);
        expect(
          EconomyCalculator.autoBuyBuysPerMachinePerTick(lvl),
          equals(gameService.getAutoBuyBuysPerMachinePerTick(lvl)),
          reason: 'Mismatch at intake level $lvl',
        );
        expect(
          EconomyCalculator.autoBuyTotalThroughputPerTick(46, lvl),
          equals(gameService.getAutoBuyTotalThroughput(lvl)),
          reason: 'Total throughput mismatch at intake level $lvl',
        );
      }

      // Phase 2 playtest spot check: 46 machines at Intake Lv 20 -> 1,288 mats / 5s (257.6/s)
      expect(EconomyCalculator.autoBuyTotalThroughputPerTick(46, 20), equals(1288));
      expect(EconomyCalculator.autoBuyMaterialsPerSec(46, 20), closeTo(257.6, 0.01));
    });

    test('analyze produces valid, ordered estimates across all 5 Factory Tiers', () {
      final report = EconomyCalculator.analyze();
      expect(report.tiers.length, 5);

      double prevMinCum = 0.0;
      double prevMaxCum = 0.0;
      double prevCompCum = 0.0;
      double cumMinCash = 0.0;
      double cumCompCash = 0.0;

      for (final tier in report.tiers) {
        expect(tier.unlockedSellableCount, greaterThan(0));
        expect(tier.topProducts, isNotEmpty);

        expect(tier.minimum.durationSeconds, greaterThan(0));
        expect(tier.maximum.durationSeconds, greaterThan(0));
        expect(tier.completionist.durationSeconds, greaterThan(0));
        expect(tier.minimum.totalCashflowPerSec, greaterThan(0));

        expect(
          tier.minimum.durationSeconds,
          lessThanOrEqualTo(tier.maximum.durationSeconds),
          reason: 'Tier ${tier.tierNumber}: Min should not exceed Max',
        );

        cumMinCash += tier.minimum.totalCashNeeded;
        cumCompCash += tier.completionist.totalCashNeeded;
        expect(
          cumCompCash,
          greaterThan(cumMinCash),
          reason: 'Tier ${tier.tierNumber}: Completionist cumulative spend must exceed Min',
        );

        expect(tier.completionist.throughputUpgradeCostSpent, greaterThan(0));

        expect(tier.minimum.cumulativeSeconds, greaterThan(prevMinCum));
        expect(tier.maximum.cumulativeSeconds, greaterThan(prevMaxCum));
        expect(tier.completionist.cumulativeSeconds, greaterThan(prevCompCum));

        prevMinCum = tier.minimum.cumulativeSeconds;
        prevMaxCum = tier.maximum.cumulativeSeconds;
        prevCompCum = tier.completionist.cumulativeSeconds;
      }

      expect(report.tiers.last.completionist.masteryLevelReached, greaterThan(0));
    });

    test('Prestige overlay measurably accelerates Run 2+ progression', () {
      final run1 = EconomyCalculator.analyze(
        const EconomyRunConfig(label: 'Run 1 (Fresh Start)'),
      );
      final run2 = EconomyCalculator.analyze(
        const EconomyRunConfig(
          label: 'Run 2 (15 Golden Shares + Angel + Warp)',
          goldenShares: 15,
          unlockedPrestigePerks: {
            PrestigeConstants.perkAngelSeedCapital,
            PrestigeConstants.perkQuantumWarpDispatch,
          },
        ),
      );

      expect(
        run2.tiers.last.minimum.cumulativeSeconds,
        lessThan(run1.tiers.last.minimum.cumulativeSeconds),
      );
      expect(
        run2.tiers.last.completionist.cumulativeSeconds,
        lessThan(run1.tiers.last.completionist.cumulativeSeconds),
      );
    });

    test('Anomaly scanner reports zero CRITICAL or WARNING economy anomalies after balance pass', () {
      final report = EconomyCalculator.analyze();
      final criticalOrWarning = report.anomalies.where(
        (a) => a.severity == 'CRITICAL' || a.severity == 'WARNING',
      );
      expect(criticalOrWarning, isEmpty);
    });

    test('Upgrade Tree playstyle comparison & 12-node OP audit produce valid rankings', () {
      final playstyles = EconomyCalculator.analyzeUpgradePlaystyles();
      expect(playstyles.length, equals(UpgradePlaystyle.values.length));

      final baseline = playstyles.firstWhere((p) => p.playstyle == UpgradePlaystyle.none);
      expect(baseline.speedupVsBaseline, closeTo(1.0, 0.001));

      // Every upgraded playstyle must beat the no-upgrades baseline
      for (final p in playstyles.where((p) => p.playstyle != UpgradePlaystyle.none)) {
        expect(
          p.speedupVsBaseline,
          greaterThan(1.0),
          reason: '${p.label} should accelerate progression over baseline',
        );
      }

      final impacts = EconomyCalculator.analyzeUpgradeNodeImpacts();
      expect(impacts.length, equals(GameData.upgradeNodes.length));
      // Post-nerf: no single node should exceed 2.5x isolated Retail cashflow
      for (final node in impacts) {
        expect(
          node.retailCraftMultiplier,
          lessThan(2.5),
          reason: '${node.nodeName} should not exceed 2.5x isolated Retail multiplier',
        );
      }
    });

    test('Headless calibration check: Tier 1 live ProductionGameService aligns with analytical rate', () {
      final gameService = ProductionGameService(testMode: true);
      addTearDown(gameService.dispose);

      final gears = GameData.getProduct('gears')!;
      final analytical = EconomyCalculator.analyzeProduct(
        gears,
        state: const GameState(
          factoryTier: 1,
          fleetTier: 1,
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        ),
        autoBuildMachinesPerCat: 0,
        autoBuildThroughputLevel: 1,
        autoBuyMaterialUnitsPerSec: 0.0,
        manualBuyMaterialUnitsPerSec: 60.0,
        autoSellMachines: 0,
        autoSellThroughputLevel: 1,
      );

      final initialMoney = gameService.state.money;
      gameService.buyMaterial('basic_metals', 20);

      const simSeconds = 180;
      for (int t = 1; t <= simSeconds; t++) {
        gameService.fastForwardSimulation(const Duration(seconds: 1));
        gameService.updateProductions();

        if (gameService.state.activeProductions.isEmpty) {
          if (gameService.state.getMaterialCount('basic_metals') < 5 &&
              gameService.state.money >= 15.0) {
            gameService.buyMaterial('basic_metals', 5);
          }
          if (gameService.state.getMaterialCount('basic_metals') >= 1) {
            gameService.startProduction('gears', 1);
          }
        }

        final readyGears = gameService.state.getProductCount('gears');
        if (readyGears >= 5 &&
            gameService.state.canShipMore(gameService.state.activeShippingOrders.length)) {
          gameService.sellProduct('gears', readyGears.clamp(1, 10));
        }
      }

      gameService.fastForwardSimulation(const Duration(seconds: 60));
      gameService.updateProductions();

      final netGain = gameService.state.netWorth - initialMoney;
      final liveProfitPerSec = netGain / simSeconds;

      print(
        '\n[Calibration T1 Gears] Analytical: \$${analytical.effectiveProfitPerSec.toStringAsFixed(2)}/s | '
        'Live Headless (180s): \$${liveProfitPerSec.toStringAsFixed(2)}/s '
        '(netWorth gain: \$${netGain.toStringAsFixed(2)})',
      );

      expect(liveProfitPerSec, greaterThan(0.5));
      expect(
        liveProfitPerSec,
        lessThanOrEqualTo(analytical.effectiveProfitPerSec * 1.15),
      );
    });

    test('Print Full Run 1, Run 2+, Machine Capacity & Upgrade Tree OP Audit Report', () {
      final run1 = EconomyCalculator.analyze(
        const EconomyRunConfig(label: 'Run 1 (Fresh Start — 0 Golden Shares)'),
      );
      final run2Current = EconomyCalculator.analyze(
        const EconomyRunConfig(
          label: 'Run 2 (Post-IPO — 20 Golden Shares + Angel + Warp)',
          goldenShares: 20,
          unlockedPrestigePerks: {
            PrestigeConstants.perkAngelSeedCapital,
            PrestigeConstants.perkQuantumWarpDispatch,
          },
        ),
      );
      final playstyles = EconomyCalculator.analyzeUpgradePlaystyles();
      final nodeImpacts = EconomyCalculator.analyzeUpgradeNodeImpacts();
      final upgradeMd = EconomyCalculator.formatUpgradeAnalysisMarkdown(
        playstyles: playstyles,
        nodeImpacts: nodeImpacts,
      );

      print('\n${run1.formatMarkdown()}');
      print('\n${run2Current.formatMarkdown()}');
      print('\n$upgradeMd');

      expect(run1.formatMarkdown(), contains('Per-Tier Machine Caps'));
      expect(run2Current.formatMarkdown(), contains('Prestige Overlay'));
      expect(upgradeMd, contains('Upgrade Tree Playstyle & Balance Audit'));
    });
  });
}
