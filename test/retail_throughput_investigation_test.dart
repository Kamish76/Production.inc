import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/services/product_unlock_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'test_utils.dart';

void main() {
  group('Retail Auto-Builder Throughput Investigation', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = createTestGameService();
      ProductUnlockService.clearCache();
    });

    tearDown(() {
      cleanupTestEnvironment(gameService);
    });

    test('Retail Auto-Builder with Throughput Level 2: enqueues batches of 2', () async {
      final initialUnlocked = Set<String>.from(gameService.state.unlockedProducts)..add('speaker');
      final unlockMap = Map<String, bool>.from(gameService.state.productUnlockStatus);
      unlockMap['speaker'] = true;

      // Provide plenty of components for 10 speakers
      // Speaker needs: wires: 2, circuits: 1, sound_driver: 1, enclosure_plastic: 1, box: 2
      gameService.testSetState(gameService.state.copyWith(
        factoryTier: 4,
        unlockedProducts: initialUnlocked,
        productUnlockStatus: unlockMap,
        products: {
          'wires': 50,
          'circuits': 25,
          'sound_driver': 25,
          'enclosure_plastic': 25,
          'box': 50,
          'speaker': 0,
        },
        autoBuildMachinesOwned: {'retail': 2}, // 2 machines = 2 x 3 = 6 potential
        autoBuildEnabled: {'retail': true},
        autoBuildThroughputLevel: {'retail': 2}, // Throughput Lv. 2!
        autoBuildProductCapacity: {'retail': 10},
        lastAutoBuildTick: {'retail': null},
      ));

      gameService.updateProductions();

      final speakerTasks = gameService.state.activeProductions
          .where((p) => p.productId == 'speaker')
          .toList();

      // 6 units enqueued with throughput 2 should chunk into 3 batches of 2!
      expect(speakerTasks.length, equals(3));
      expect(speakerTasks[0].quantity, equals(2));
      expect(speakerTasks[1].quantity, equals(2));
      expect(speakerTasks[2].quantity, equals(2));
    });
  });
}
