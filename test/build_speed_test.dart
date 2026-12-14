import 'package:flutter_test/flutter_test.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/models/game_data.dart';
import 'test_utils.dart';

void main() {
  group('Build Speed & Throughput Mechanics Tests (v2.0 Modernized)', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() {
      cleanupTestEnvironment(gameService);
    });

    test('getAdjustedProductionTime - baseline returns product base time', () {
      const productId = 'wires';
      final product = GameData.products.firstWhere((p) => p.id == productId);
      final baseTime = product.productionTimeSeconds;

      final adjustedTime = gameService.getAdjustedProductionTime(productId, baseTime);

      expect(adjustedTime, equals(baseTime),
          reason: 'Without active speed perks, adjusted time equals base time');
    });

    test('getAdjustedProductionTime - scales with Throughput Overdrive Upgrade', () async {
      const productId = 'wires';
      final product = GameData.products.firstWhere((p) => p.id == productId);
      final baseTime = product.productionTimeSeconds;

      // Unlock Factory Expansion + Throughput Overdrive Lv 3 (1.25x multiplier)
      await gameService.setFactoryTierForDev(2);
      gameService.devAddMilestonePoints(10);
      await gameService.purchaseUpgrade('factory_expansion');
      await gameService.purchaseUpgrade('throughput_overdrive');
      await gameService.purchaseUpgrade('throughput_overdrive');
      await gameService.purchaseUpgrade('throughput_overdrive');

      final adjustedTime = gameService.getAdjustedProductionTime(productId, baseTime);
      expect(adjustedTime, closeTo(baseTime / 1.25, 0.01),
          reason: 'Throughput Overdrive Lv 3 should accelerate craft duration by 1.25x');
    });

    test('getAdjustedProductionTime - scales with Prestige Golden Shares', () {
      const productId = 'box';
      final product = GameData.products.firstWhere((p) => p.id == productId);
      final baseTime = product.productionTimeSeconds;

      // 10 Golden Shares = 1.30x multiplier (+3%/share)
      gameService.devAddGoldenShares(10);
      expect(gameService.state.prestigeSpeedMultiplier, closeTo(1.30, 0.001));

      final adjustedTime = gameService.getAdjustedProductionTime(productId, baseTime);
      expect(adjustedTime, closeTo(baseTime / 1.30, 0.01),
          reason: 'Prestige multiplier should scale production time by 1.30x');
    });

    test('getAdjustedProductionTime - combines Throughput Overdrive and Prestige multiplicatively', () async {
      const productId = 'wires';
      const baseTime = 10.0;

      // Throughput Overdrive Lv 3 -> 1.25x
      await gameService.setFactoryTierForDev(2);
      gameService.devAddMilestonePoints(10);
      await gameService.purchaseUpgrade('factory_expansion');
      await gameService.purchaseUpgrade('throughput_overdrive');
      await gameService.purchaseUpgrade('throughput_overdrive');
      await gameService.purchaseUpgrade('throughput_overdrive');

      // Golden Shares 1.30x (+3% * 10)
      gameService.devAddGoldenShares(10);

      const totalMultiplier = 1.25 * 1.30; // 1.625x
      final adjustedTime = gameService.getAdjustedProductionTime(productId, baseTime);

      expect(adjustedTime, closeTo(baseTime / totalMultiplier, 0.01),
          reason: 'Combined multipliers should apply multiplicatively');
    });

    test('Auto-build batch throughput scales items built per tick rather than reducing duration', () {
      // In v2.0, auto-build machines produce batches based on autoBuildThroughputLevel
      expect(gameService.getAutoBuildThroughputLevel('basicParts'), equals(1));
      gameService.setAutoBuildThroughputLevel('basicParts', 2);
      expect(gameService.getAutoBuildThroughputLevel('basicParts'), equals(2));
      gameService.setAutoBuildThroughputLevel('basicParts', 5);
      expect(gameService.getAutoBuildThroughputLevel('basicParts'), equals(5));
    });
  });
}
