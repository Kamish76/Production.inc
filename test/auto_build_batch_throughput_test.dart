import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/product_unlock_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'test_utils.dart';

void main() {
  group('Auto-Build Batch Throughput & Enqueue Potential System', () {
    late ProductionGameService gameService;

    setUp(() {
      gameService = createTestGameService();
      ProductUnlockService.clearCache();
    });

    tearDown(() {
      cleanupTestEnvironment(gameService);
    });

    test('1 Machine Owned: Enqueues up to 3 units (1 x 3 = 3)', () {
      // Setup: 1 machine, Throughput 1, Cap 10, Box deficit 10
      gameService.testSetState(gameService.state.copyWith(
        materials: {'cardboard': 100},
        products: {'box': 0},
        unlockedProducts: {'box'},
        productUnlockStatus: {'box': true},
        autoBuildMachinesOwned: {'basicParts': 1},
        autoBuildEnabled: {'basicParts': true},
        autoBuildThroughputLevel: {'basicParts': 1},
        autoBuildProductCapacity: {'basicParts': 10},
        lastAutoBuildTick: {'basicParts': null},
      ));

      gameService.pinProduct('box');
      gameService.updateProductions();

      final boxTasks = gameService.state.activeProductions
          .where((t) => t.productId == 'box')
          .toList();
      final totalBoxEnqueued = boxTasks.fold<int>(0, (sum, t) => sum + t.quantity);

      expect(totalBoxEnqueued, equals(3), reason: '1 machine enqueues 3 units per tick');
      expect(gameService.getAutoBuildEnqueuePotential('basicParts'), equals(3));
    });

    test('User Scenario: 5 machines (enqueue potential 15) with Throughput Level 2 enqueues 10 then 5', () {
      // Setup: 5 machines (5 x 3 = 15 potential), Throughput 2, Cap 10
      // Box has deficit 10 (0 owned), Wires has deficit 10 (0 owned)
      gameService.testSetState(gameService.state.copyWith(
        materials: {
          'cardboard': 100, // Box takes 2 cardboard
          'plastic': 100,   // Wires takes plastic
          'basic_metals': 100, // Wires takes 2 basic metals
        },
        products: {
          'box': 0,
          'wires': 0,
        },
        unlockedProducts: {'box', 'wires'},
        productUnlockStatus: {'box': true, 'wires': true},
        autoBuildMachinesOwned: {'basicParts': 5},
        autoBuildEnabled: {'basicParts': true},
        autoBuildThroughputLevel: {'basicParts': 2},
        autoBuildProductCapacity: {'basicParts': 10},
        lastAutoBuildTick: {'basicParts': null},
      ));

      // Pin box as #1 and wires as #2 in priority order
      gameService.pinProduct('box');
      gameService.pinProduct('wires');

      // Trigger auto-build tick
      gameService.updateProductions();

      final boxTasks = gameService.state.activeProductions
          .where((t) => t.productId == 'box')
          .toList();
      final wiresTasks = gameService.state.activeProductions
          .where((t) => t.productId == 'wires')
          .toList();

      // Total enqueued across products should be exactly 15 (5 machines x 3)
      final totalBoxEnqueued = boxTasks.fold<int>(0, (sum, t) => sum + t.quantity);
      final totalWiresEnqueued = wiresTasks.fold<int>(0, (sum, t) => sum + t.quantity);
      expect(totalBoxEnqueued, equals(10), reason: 'Item 1 should enqueue 10 units (filling deficit to cap 10)');
      expect(totalWiresEnqueued, equals(5), reason: 'Item 2 should enqueue remaining 5 units of 15 enqueue potential');
      expect(totalBoxEnqueued + totalWiresEnqueued, equals(15), reason: 'Total enqueued equals 5 machines x 3 = 15');

      // Verify batching for Item 1 (box): With throughput 2, 10 units chunks into 5 batches of 2
      expect(boxTasks.length, equals(5), reason: 'Box should have 5 batches of 2');
      expect(boxTasks.every((t) => t.quantity == 2), isTrue);
      expect(boxTasks[0].isQueued, isFalse, reason: 'Box Batch 1 is active');
      expect(boxTasks.skip(1).every((t) => t.isQueued), isTrue, reason: 'Box Batches 2-5 are queued sequentially');

      // Verify batching for Item 2 (wires): With throughput 2, 5 units chunks into (2, 2, 1)
      expect(wiresTasks.length, equals(3), reason: 'Wires should have 3 batches (2, 2, 1)');
      expect(wiresTasks[0].quantity, equals(2));
      expect(wiresTasks[0].isQueued, isFalse, reason: 'Wires Batch 1 is active in parallel');
      expect(wiresTasks[1].quantity, equals(2));
      expect(wiresTasks[1].isQueued, isTrue);
      expect(wiresTasks[2].quantity, equals(1));
      expect(wiresTasks[2].isQueued, isTrue);
    });

    test('Throughput upgrade decouples from Enqueue Potential: Throughput Lv. 3 chunks batches as (3,3,3,1) and (3,2) while total enqueued remains strictly 15', () {
      // Setup: 5 machines (5 x 3 = 15 potential), Throughput 3, Cap 10
      gameService.testSetState(gameService.state.copyWith(
        materials: {
          'cardboard': 100,
          'plastic': 100,
          'basic_metals': 100,
        },
        products: {
          'box': 0,
          'wires': 0,
        },
        unlockedProducts: {'box', 'wires'},
        productUnlockStatus: {'box': true, 'wires': true},
        autoBuildMachinesOwned: {'basicParts': 5},
        autoBuildEnabled: {'basicParts': true},
        autoBuildThroughputLevel: {'basicParts': 3}, // Higher throughput level 3
        autoBuildProductCapacity: {'basicParts': 10},
        lastAutoBuildTick: {'basicParts': null},
      ));

      gameService.pinProduct('box');
      gameService.pinProduct('wires');

      gameService.updateProductions();

      final boxTasks = gameService.state.activeProductions
          .where((t) => t.productId == 'box')
          .toList();
      final wiresTasks = gameService.state.activeProductions
          .where((t) => t.productId == 'wires')
          .toList();

      final totalBoxEnqueued = boxTasks.fold<int>(0, (sum, t) => sum + t.quantity);
      final totalWiresEnqueued = wiresTasks.fold<int>(0, (sum, t) => sum + t.quantity);

      // Enqueue potential is NOT multiplied by throughput 3 (would have been 45 if coupled)
      expect(totalBoxEnqueued + totalWiresEnqueued, equals(15), reason: 'Enqueue potential remains strictly 15');

      // Box (10 units) with Throughput 3 chunks into (3, 3, 3, 1)
      expect(boxTasks.map((t) => t.quantity).toList(), equals([3, 3, 3, 1]));

      // Wires (5 units) with Throughput 3 chunks into (3, 2)
      expect(wiresTasks.map((t) => t.quantity).toList(), equals([3, 2]));
    });

    test('Completion lifecycle: Item 1 completes 2 then 1; Item 2 completes all 2', () {
      final now = DateTime.now();

      // Create productions simulating the batches created by auto-build
      // Box: Batch 1 (qty 2) ending now; Batch 2 (qty 1) queued
      // Wires: Batch 1 (qty 2) ending now
      final boxTask1 = ProductionTask(
        id: 'box_1',
        productId: 'box',
        startTime: now.subtract(const Duration(seconds: 10)),
        durationSeconds: 5.0,
        quantity: 2,
        isQueued: false,
      );

      final boxTask2 = ProductionTask(
        id: 'box_2',
        productId: 'box',
        startTime: now,
        durationSeconds: 5.0,
        quantity: 1,
        isQueued: true,
      );

      final wiresTask1 = ProductionTask(
        id: 'wires_1',
        productId: 'wires',
        startTime: now.subtract(const Duration(seconds: 10)),
        durationSeconds: 4.0,
        quantity: 2,
        isQueued: false,
      );

      gameService.testSetState(gameService.state.copyWith(
        products: {
          'box': 7,
          'wires': 7,
        },
        activeProductions: [boxTask1, boxTask2, wiresTask1],
        autoBuildMachinesOwned: {'basicParts': 5},
        autoBuildEnabled: {'basicParts': true},
        autoBuildThroughputLevel: {'basicParts': 2},
        lastAutoBuildTick: {'basicParts': now}, // Prevent new auto-build tick during this completion check
      ));

      // Update productions - completes active tasks
      gameService.updateProductions();

      // Box: Batch 1 completed -> yielded 2 units (7 + 2 = 9)
      // Wires: Batch 1 completed -> yielded 2 units (7 + 2 = 9)
      expect(gameService.state.products['box'], equals(9), reason: 'Box Batch 1 completed 2 units');
      expect(gameService.state.products['wires'], equals(9), reason: 'Wires Batch 1 completed 2 units');

      // Box Batch 2 should now have transitioned from queued to active
      final remainingBox = gameService.state.activeProductions
          .where((t) => t.productId == 'box')
          .toList();
      expect(remainingBox.length, equals(1));
      expect(remainingBox[0].quantity, equals(1));
      expect(remainingBox[0].isQueued, isFalse, reason: 'Box Batch 2 should now be active');

      // Simulate Batch 2 completing by moving its start time back
      final updatedBoxTask2 = remainingBox[0].copyWith(
        startTime: DateTime.now().subtract(const Duration(seconds: 10)),
      );
      gameService.testSetState(gameService.state.copyWith(
        activeProductions: [updatedBoxTask2],
        lastAutoBuildTick: {'basicParts': DateTime.now()},
      ));

      gameService.updateProductions();

      // Box Batch 2 completed -> yielded 1 unit (9 + 1 = 10)
      expect(gameService.state.products['box'], equals(10), reason: 'Box completed 2 then 1 (total 10 reached)');
      expect(gameService.state.activeProductions.isEmpty, isTrue);
    });

    test('Capacity checking factors in batch quantities to prevent over-enqueuing', () {
      final now = DateTime.now();

      // 1 batch of 3 wires is currently active, cap is 10, inventory has 7
      final wiresTask = ProductionTask(
        id: 'wires_task',
        productId: 'wires',
        startTime: now,
        durationSeconds: 10.0,
        quantity: 3, // Batch of 3
        isQueued: false,
      );

      gameService.testSetState(gameService.state.copyWith(
        materials: {'plastic': 50},
        products: {'wires': 7},
        unlockedProducts: {'wires'},
        productUnlockStatus: {'wires': true},
        activeProductions: [wiresTask],
        autoBuildMachinesOwned: {'basicParts': 5},
        autoBuildEnabled: {'basicParts': true},
        autoBuildThroughputLevel: {'basicParts': 2},
        autoBuildProductCapacity: {'basicParts': 10},
        lastAutoBuildTick: {'basicParts': null},
      ));

      // Wires total is 7 (inventory) + 3 (queued batch) = 10 (at cap).
      // Auto-build tick should not enqueue any additional wires.
      gameService.updateProductions();

      final totalWiresInQueue = gameService.state.activeProductions
          .where((t) => t.productId == 'wires')
          .fold<int>(0, (sum, t) => sum + t.quantity);
      expect(totalWiresInQueue, equals(3), reason: 'Should not enqueue additional wires beyond cap of 10');
    });
  });
}
