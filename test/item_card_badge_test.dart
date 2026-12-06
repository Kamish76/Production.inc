import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:game1/widgets/item_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ItemCard inventory count badge', () {
    late ProductionGameService gameService;

    setUp(() {
      final testDbName =
          'test_db_item_card_badge_${DateTime.now().microsecondsSinceEpoch}.db';
      GamePersistenceService.initializeDatabaseFactory(
        testDatabaseName: testDbName,
      );
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() async {
      gameService.dispose();
    });

    testWidgets('formats 4+ digit material counts compactly without overflow', (
      tester,
    ) async {
      final cardboard = GameData.materials[0];
      final basicMetals = GameData.materials[1];

      gameService.testSetState(
        gameService.state.copyWith(
          money: 1000.0,
          materials: {
            cardboard.id: 425,
            basicMetals.id: 1200,
          },
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ItemCard(
                  item: cardboard,
                  gameService: gameService,
                  mode: ItemCardMode.buy,
                ),
                ItemCard(
                  item: basicMetals,
                  gameService: gameService,
                  mode: ItemCardMode.buy,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('425'), findsOneWidget);
      expect(find.text('1.2k'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
