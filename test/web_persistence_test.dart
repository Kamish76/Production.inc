import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/models/auto_sell_log_entry.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/production_game_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Web persistence round-trips full GameState including in-flight and progression fields', () async {
    final service = GamePersistenceService();
    final now = DateTime.fromMillisecondsSinceEpoch(1765000000000);

    final original = GameState(
      money: 42500.75,
      materials: const {'copper_ore': 18, 'silicon_sand': 9},
      products: const {'wires': 12, 'circuits': 4},
      activeProductions: [
        ProductionTask(
          id: 'prod_1',
          productId: 'circuits',
          startTime: now,
          durationSeconds: 15.0,
          quantity: 3,
          isQueued: false,
        ),
      ],
      activeShippingOrders: [
        ShippingOrder(
          id: 'ship_1',
          items: const [ShippingItem(productId: 'wires', quantity: 5)],
          startTime: now,
          totalShippingTime: 12.5,
          totalRevenue: 250.0,
          contractId: 'contract_1',
        ),
      ],
      shippingHistory: [
        ShippingHistory(
          id: 'hist_1',
          items: const [ShippingItem(productId: 'box', quantity: 10)],
          completedTime: now,
          totalRevenue: 120.0,
        ),
      ],
      corporateContracts: [
        CorporateContract(
          id: 'contract_1',
          clientId: 'client_alpha',
          title: 'Wire Supply',
          description: 'Deliver wires',
          contractType: ContractType.manufacturing,
          requiredProducts: const {'wires': 5},
          cashReward: 500.0,
          repReward: 10,
          expiresAt: now.add(const Duration(hours: 1)),
          status: ContractStatus.shipping,
          createdAt: now,
          shippingOrderId: 'ship_1',
        ),
      ],
      autoBuildMachinesOwned: const {'basicParts': 2},
      autoBuildEnabled: const {'basicParts': true},
      lastAutoBuildTick: {'basicParts': now},
      autoBuildProductCapacity: const {'basicParts': 20},
      autoBuildPriorityOrder: const {
        'basicParts': ['wires', 'box'],
      },
      autoSellRecentLog: [
        AutoSellLogEntry(
          id: 'log_1',
          timestamp: now,
          actionType: AutoSellActionType.batchDispatch,
          title: 'Batch Dispatch',
          items: const {'wires': 4},
          totalRevenue: 80.0,
          clientOrBatchName: 'Storefront',
        ),
      ],
      milestonePoints: 7,
      totalMilestonePointsEarned: 15,
      completedMilestones: const {'ms_1', 'ms_2'},
      highestPhaseCompleted: 2,
      upgradeLevels: const {'oem_speed': 3},
      industryMasteryXp: const {'consumerElectronics': 1200},
      claimedMasteryMpLevels: const {'consumerElectronics': 2},
      redeemedCodes: const {'PRODUCTION2026'},
    );

    await service.saveWebStateForTest(original);
    final restored = await service.loadWebStateForTest();

    expect(restored.money, 42500.75);
    expect(restored.materials, {'copper_ore': 18, 'silicon_sand': 9});
    expect(restored.products, {'wires': 12, 'circuits': 4});
    expect(restored.activeProductions.length, 1);
    expect(restored.activeProductions.first.id, 'prod_1');
    expect(restored.activeProductions.first.productId, 'circuits');
    expect(restored.activeProductions.first.quantity, 3);
    expect(restored.activeShippingOrders.length, 1);
    expect(restored.activeShippingOrders.first.id, 'ship_1');
    expect(restored.activeShippingOrders.first.contractId, 'contract_1');
    expect(restored.shippingHistory.length, 1);
    expect(restored.shippingHistory.first.id, 'hist_1');
    expect(restored.corporateContracts.length, 1);
    expect(restored.corporateContracts.first.id, 'contract_1');
    expect(restored.corporateContracts.first.status, ContractStatus.shipping);
    expect(restored.milestonePoints, 7);
    expect(restored.totalMilestonePointsEarned, 15);
    expect(restored.completedMilestones, {'ms_1', 'ms_2'});
    expect(restored.highestPhaseCompleted, 2);
    expect(restored.upgradeLevels, {'oem_speed': 3});
    expect(restored.industryMasteryXp, {'consumerElectronics': 1200});
    expect(restored.claimedMasteryMpLevels, {'consumerElectronics': 2});
    expect(restored.autoBuildPriorityOrder, {
      'basicParts': ['wires', 'box'],
    });
    expect(restored.autoSellRecentLog.length, 1);
    expect(restored.autoSellRecentLog.first.id, 'log_1');
    expect(restored.redeemedCodes, {'PRODUCTION2026'});
  });

  test('Pre-load save guard prevents saveGame from clobbering state before load completes', () async {
    final persistence = GamePersistenceService();
    const existingSave = GameState(
      money: 9999.0,
      autoBuildMachinesOwned: {},
      autoBuildEnabled: {},
      lastAutoBuildTick: {},
      autoBuildProductCapacity: {},
    );
    await persistence.saveWebStateForTest(existingSave);

    final gameService = ProductionGameService(testMode: false);
    addTearDown(() => gameService.dispose());

    expect(gameService.isLoaded, isFalse);

    // Simulate a pre-load lifecycle pause & manual save before async load finishes.
    gameService.handleAppLifecycleChange(AppLifecycleState.paused);
    final saved = await gameService.saveGame();
    expect(saved, isFalse);

    // Existing web save must still have money: 9999.0 (not clobbered by default 100.0).
    final reloaded = await persistence.loadWebStateForTest();
    expect(reloaded.money, 9999.0);
  });
}
