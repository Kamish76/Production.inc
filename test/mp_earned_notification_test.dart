import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/production_game_service.dart';

void main() {
  group('MP Earned Notifications', () {
    late ProductionGameService gameService;
    late List<MpEarnedEvent> events;
    late StreamSubscription<MpEarnedEvent> sub;

    setUp(() {
      gameService = ProductionGameService(testMode: true);
      events = [];
      sub = gameService.onMpEarned.listen(events.add);
    });

    tearDown(() async {
      await sub.cancel();
      gameService.dispose();
    });

    test('completeHubMilestone emits MpEarnedEvent with amount 1 and milestone title', () async {
      gameService.testSetState(
        gameService.state.copyWith(products: {'box': 15}),
      );

      final success = await gameService.completeHubMilestone('t1_packaging');
      await Future<void>.delayed(Duration.zero);

      expect(success, isTrue);
      expect(events, hasLength(1));
      expect(events.first.amount, 1);
      expect(events.first.source, contains('HUB Milestone'));
      expect(events.first.source, contains('Packaging Line'));
    });

    test('completeProjectPhase emits MpEarnedEvent with amount 3 and phase title', () async {
      gameService.testSetState(
        gameService.state.copyWith(
          factoryTier: 2,
          money: 30000.0,
          products: {'modular_frame': 30, 'power_harness': 20},
        ),
      );

      final success = await gameService.completeProjectPhase(1);
      await Future<void>.delayed(Duration.zero);

      expect(success, isTrue);
      expect(events, hasLength(1));
      expect(events.first.amount, 3);
      expect(events.first.source, contains('Project Phase 1'));
    });

    test('crossing Industry Mastery Lv 2 emits MpEarnedEvent with branch name and Lv 2', () async {
      gameService.testSetState(
        gameService.state.copyWith(
          industryMasteryXp: {'consumerTech': 295},
          activeProductions: [
            ProductionTask(
              id: 'task_mastery_test',
              productId: 'box',
              startTime: DateTime.now().subtract(const Duration(minutes: 5)),
              durationSeconds: 3.0,
              quantity: 10,
            ),
          ],
        ),
      );

      gameService.updateProductions();
      await Future<void>.delayed(Duration.zero);

      expect(events, hasLength(1));
      expect(events.first.amount, greaterThanOrEqualTo(1));
      expect(events.first.source, contains(IndustryBranch.consumerTech.displayName));
      expect(events.first.source, contains('Lv 2'));
      expect(gameService.state.milestonePoints, 1);
    });
  });
}
