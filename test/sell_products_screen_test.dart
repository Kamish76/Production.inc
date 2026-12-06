import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/screens/sell_products_screen.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SellProductsScreen Storefront', () {
    late ProductionGameService gameService;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      final testDbName =
          'test_db_sell_screen_${DateTime.now().microsecondsSinceEpoch}.db';
      GamePersistenceService.initializeDatabaseFactory(
        testDatabaseName: testDbName,
      );
      gameService = ProductionGameService(testMode: true);
    });

    tearDown(() {
      gameService.dispose();
    });

    testWidgets(
      'displays newly added Tier 3-5 items and Project Parts with ValueKeyed tiers',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        gameService.testSetState(
          gameService.state.copyWith(
            products: {
              'actuator_assembly': 2,
              'neural_chip': 3,
              'quantum_core': 1,
              'orbital_satellite': 1,
              'modular_frame': 5,
              'power_harness': 4,
              'orbital_relay': 1,
            },
          ),
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<ProductionGameService>.value(
            value: gameService,
            child: const MaterialApp(
              home: Scaffold(body: SellProductsScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('Complex')), findsOneWidget);
        expect(find.byKey(const ValueKey('Retail')), findsOneWidget);

        expect(find.text('Actuator Assembly'), findsOneWidget);
        expect(find.text('Neural Chip'), findsOneWidget);
        expect(find.text('Quantum Core'), findsOneWidget);
        expect(find.text('Modular Frame'), findsOneWidget);
        expect(find.text('Power Harness'), findsOneWidget);
        expect(find.text('Orbital Relay'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Orbital Satellite'),
          300,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('Orbital Satellite'), findsOneWidget);
      },
    );

    testWidgets(
      'shows empty-state with Show All Branches when branch filter has no stocked items',
      (tester) async {
        tester.view.physicalSize = const Size(900, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        gameService.testSetState(
          gameService.state.copyWith(
            products: {'actuator_assembly': 2},
          ),
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<ProductionGameService>.value(
            value: gameService,
            child: const MaterialApp(
              home: Scaffold(body: SellProductsScreen()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Actuator Assembly'), findsOneWidget);

        await tester.tap(find.text('Clean Energy'));
        await tester.pumpAndSettle();

        expect(find.text('No Products in This Branch'), findsOneWidget);
        expect(find.text('Show All Branches'), findsOneWidget);

        await tester.tap(find.text('Show All Branches'));
        await tester.pumpAndSettle();

        expect(find.text('Actuator Assembly'), findsOneWidget);
      },
    );
  });
}
