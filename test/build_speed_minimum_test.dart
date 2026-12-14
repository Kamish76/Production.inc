import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

void main() {
  group('Build Speed Multiplier - Minimum Time Tests (v2.0 Modernized)', () {
    late ProductionGameService gameService;
    late String testDbName;

    setUp(() {
      testDbName = 'test_db_minimum_${DateTime.now().microsecondsSinceEpoch}.db';
      GamePersistenceService.initializeDatabaseFactory(
        testDatabaseName: testDbName,
      );
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() async {
      gameService.dispose();
      final dbPath = await sqflite.getDatabasesPath();
      final fullPath = [dbPath, testDbName].join(Platform.pathSeparator);
      await sqflite.databaseFactory.deleteDatabase(fullPath);
    });

    test('Production time respects baseline when no speed boosts active', () {
      const baseTime = 5.0;
      final adjustedTime = gameService.getAdjustedProductionTime('wires', baseTime);
      expect(adjustedTime, equals(baseTime));
    });

    test('Production time scales with Prestige Golden Shares speed multiplier', () {
      // 10 Golden Shares = +30% speed -> 1.30x multiplier
      gameService.devAddGoldenShares(10);
      expect(gameService.state.prestigeSpeedMultiplier, closeTo(1.30, 0.001));

      const baseTime = 5.0;
      final adjustedTime = gameService.getAdjustedProductionTime('wires', baseTime);
      expect(adjustedTime, closeTo(5.0 / 1.30, 0.01),
          reason: '5.0s / 1.30x ≈ 3.85s');
    });

    test('Extreme speed multiplier respects prestige 2.5x cap and lower clamp bound (0.1s minimum)', () {
      // 1000 Golden Shares caps at 2.5x permanent speed multiplier
      gameService.devAddGoldenShares(1000);
      expect(gameService.state.prestigeSpeedMultiplier, equals(2.5));

      const baseTime = 0.2;
      final adjustedTime = gameService.getAdjustedProductionTime('box', baseTime);
      expect(adjustedTime, greaterThanOrEqualTo(0.1),
          reason: 'Production time should never drop below safe minimum 0.1s');
    });
  });
}
