// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/constants/game_constants.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/economy_calculator.dart';
import 'package:game1/services/production_game_service.dart';

void main() {
  group('EconomyCalculator — Per-Tier Progression Analysis Suite', () {
    test('computeRecursiveBom computes leaf material cost, unit count, and chain time accurately', () {
      // Box: 3 cardboard ($1 each) = $3, 3 raw units, 3.0s direct craft
      final boxBom = EconomyCalculator.computeRecursiveBom('box');
      expect(boxBom.rawMaterialCost, closeTo(3.0, 0.01));
      expect(boxBom.rawMaterialUnits, equals(3));
      expect(boxBom.chainCraftTime, closeTo(3.0, 0.01));

      // Multi-stage products must have strictly greater chain time, raw units, and BOM than direct step
      final speakerBom = EconomyCalculator.computeRecursiveBom('speaker');
      expect(speakerBom.rawMaterialCost, greaterThan(10.0));
      expect(speakerBom.rawMaterialUnits, greaterThan(5));
      expect(speakerBom.chainCraftTime, greaterThan(25.0));

      final satelliteBom = EconomyCalculator.computeRecursiveBom('orbital_satellite');
      expect(satelliteBom.rawMaterialCost, greaterThan(100.0));
      expect(satelliteBom.rawMaterialUnits, greaterThan(20));
      expect(satelliteBom.chainCraftTime, greaterThan(55.0));
    });

    test('throughputUpgradeTotalCost matches 1000 * 1.15^(L-1) geometric series', () {
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 1), 0.0);
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 2), closeTo(1000.0, 0.01));
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 3), closeTo(2150.0, 0.01));
      // Full Tier 5 line (Lv 1 -> Lv 30) is a substantial cash sink (~$380k+)
      expect(EconomyCalculator.throughputUpgradeTotalCost(1, 30), greaterThan(350000.0));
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

        // Positive durations & cashflows
        expect(tier.minimum.durationSeconds, greaterThan(0));
        expect(tier.maximum.durationSeconds, greaterThan(0));
        expect(tier.completionist.durationSeconds, greaterThan(0));
        expect(tier.minimum.totalCashflowPerSec, greaterThan(0));

        // Speedrun (Min) must be faster than Casual (Max)
        expect(
          tier.minimum.durationSeconds,
          lessThanOrEqualTo(tier.maximum.durationSeconds),
          reason: 'Tier ${tier.tierNumber}: Min should not exceed Max',
        );

        // Completionist spends strictly more cumulative cash than Min
        cumMinCash += tier.minimum.totalCashNeeded;
        cumCompCash += tier.completionist.totalCashNeeded;
        expect(
          cumCompCash,
          greaterThan(cumMinCash),
          reason: 'Tier ${tier.tierNumber}: Completionist cumulative spend must exceed Min',
        );

        // Completionist incurs throughput upgrade costs
        expect(tier.completionist.throughputUpgradeCostSpent, greaterThan(0));

        // Cumulative times strictly increase
        expect(tier.minimum.cumulativeSeconds, greaterThan(prevMinCum));
        expect(tier.maximum.cumulativeSeconds, greaterThan(prevMaxCum));
        expect(tier.completionist.cumulativeSeconds, greaterThan(prevCompCum));

        prevMinCum = tier.minimum.cumulativeSeconds;
        prevMaxCum = tier.maximum.cumulativeSeconds;
        prevCompCum = tier.completionist.cumulativeSeconds;
      }

      // Industry Mastery progresses over the course of a full run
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

    test('Anomaly scanner detects known Tier 5 B2B bounty regression', () {
      final report = EconomyCalculator.analyze();
      final hasBountyRegression = report.anomalies.any(
        (a) => a.category == 'B2B Bounty Regression',
      );
      expect(hasBountyRegression, isTrue);
    });

    test('Headless calibration check: Tier 1 live ProductionGameService aligns with analytical rate', () {
      final gameService = ProductionGameService(testMode: true);
      addTearDown(gameService.dispose);

      // Analytical Tier 1 gears profit/sec (1 manual line, Fleet T1, no upgrades)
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
        effectiveCraftingBatchRate: 1.0,
        autoBuyMaterialUnitsPerSec: 0.0,
        manualBuyMaterialUnitsPerSec: 60.0,
        autoSellMachines: 0,
        autoSellThroughputLevel: 1,
      );

      // Run 180 simulated seconds of active Tier 1 gears crafting & Fleet shipping
      final initialMoney = gameService.state.money;
      gameService.buyMaterial('basic_metals', 20);

      const simSeconds = 180;
      for (int t = 1; t <= simSeconds; t++) {
        gameService.fastForwardSimulation(const Duration(seconds: 1));
        gameService.updateProductions();

        // Keep crafting gears whenever idle and materials available
        if (gameService.state.activeProductions.isEmpty) {
          if (gameService.state.getMaterialCount('basic_metals') < 5 &&
              gameService.state.money >= 15.0) {
            gameService.buyMaterial('basic_metals', 5);
          }
          if (gameService.state.getMaterialCount('basic_metals') >= 1) {
            gameService.startProduction('gears', 1);
          }
        }

        // Dispatch consolidated batches of gears when >= 5 ready
        final readyGears = gameService.state.getProductCount('gears');
        if (readyGears >= 5 &&
            gameService.state.canShipMore(gameService.state.activeShippingOrders.length)) {
          gameService.sellProduct('gears', readyGears.clamp(1, 10));
        }
      }

      // Let final in-flight shipments settle
      gameService.fastForwardSimulation(const Duration(seconds: 60));
      gameService.updateProductions();

      final netGain = gameService.state.netWorth - initialMoney;
      final liveProfitPerSec = netGain / simSeconds;

      print(
        '\n[Calibration T1 Gears] Analytical: \$${analytical.effectiveProfitPerSec.toStringAsFixed(2)}/s | '
        'Live Headless (180s): \$${liveProfitPerSec.toStringAsFixed(2)}/s '
        '(netWorth gain: \$${netGain.toStringAsFixed(2)})',
      );

      // Live engine (with discrete 1s tick & shipping overhead) should be positive and
      // within a realistic band of the analytical steady-state upper bound.
      expect(liveProfitPerSec, greaterThan(0.5));
      expect(
        liveProfitPerSec,
        lessThanOrEqualTo(analytical.effectiveProfitPerSec * 1.15),
      );
    });

    test('Print Full Run 1 & Run 2+ Gameplay Loop Analysis Report', () {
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

      print('\n${run1.formatMarkdown()}');
      print('\n${run2Current.formatMarkdown()}');

      expect(run1.formatMarkdown(), contains('Economy Progression Analysis'));
      expect(run2Current.formatMarkdown(), contains('Prestige Overlay'));
    });
  });
}
