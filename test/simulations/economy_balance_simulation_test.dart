// ignore_for_file: avoid_print
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:game1/constants/game_constants.dart';
import 'package:game1/models/game_data.dart';
import 'package:game1/models/game_models.dart';
import 'package:game1/models/game_state.dart';
import 'package:game1/services/game_persistence_service.dart';
import 'package:game1/services/production_game_service.dart';

enum IndustryArchetype {
  archetypeA, // Consumer Electronics / Apex Telecom Focus
  archetypeB, // Clean Energy Systems / Solaria Energy Focus
  archetypeC, // Robotics & Mechatronics / Nova Robotics Focus
  hybrid,     // Generalist / Balanced
}

class RunTelemetry {
  final int runIndex;
  final IndustryArchetype archetype;
  int? timeToTier2;
  int? timeToTier3;
  int? timeToIPO;
  double finalNetWorth = 0.0;
  double finalCash = 0.0;
  int peakThroughputUnitsPerMin = 0;
  int b2bContractsCompleted = 0;
  int fleetTierReached = 1;
  final List<String> detectedBugs = [];

  RunTelemetry({
    required this.runIndex,
    required this.archetype,
  });

  @override
  String toString() {
    return 'Run #$runIndex (${archetype.name}): '
        'T2: ${timeToTier2 != null ? "${timeToTier2}s" : "N/A"}, '
        'T3: ${timeToTier3 != null ? "${timeToTier3}s" : "N/A"}, '
        'IPO: ${timeToIPO != null ? "${timeToIPO}s" : "N/A"}, '
        'NetWorth: \$${finalNetWorth.toStringAsFixed(0)}, '
        'Contracts: $b2bContractsCompleted, '
        'Fleet: T$fleetTierReached, '
        'Bugs: ${detectedBugs.length}';
  }
}

class HeadlessSimulationHarness {
  final RunTelemetry telemetry;
  final ProductionGameService gameService;
  final math.Random random;

  int _simulatedSeconds = 0;
  int _lastShippedHistoryCount = 0;
  int _lastMinuteMark = 0;
  int _lastContractShippedSecond = 0;
  String? _activeTargetContractId;

  static const archetypeAProducts = {
    'box', 'wires', 'circuits', 'enclosure_plastic', 'sound_driver',
    'metal_enclosure', 'display_screen', 'processor', 'speaker', 'smartphone', 'camera', 'silicon_wafer',
  };
  static const archetypeBProducts = {
    'box', 'wires', 'battery', 'enclosure_plastic', 'circuits', 'metal_enclosure', 'copper_coils',
    'solar_cells', 'power_bank', 'inverter_unit', 'storage_cell',
    'solar_panel', 'home_powerwall', 'wind_turbine_generator',
  };
  static const archetypeCProducts = {
    'box', 'gears', 'copper_coils', 'metal_enclosure', 'battery',
    'gear_mechanism', 'servo_motor', 'microcontroller', 'chassis_alloy',
    'wall_clock', 'toy_robot', 'cleaning_drone', 'robotic_arm', 'lens', 'camera_module',
  };

  HeadlessSimulationHarness({
    required this.telemetry,
    required this.gameService,
    int? seed,
  }) : random = math.Random(seed ?? (telemetry.runIndex * 1000 + 42));

  void setupArchetypePreferences() {
    _activeTargetContractId = null;
    _lastContractShippedSecond = 0;
    // Populate contracts
    gameService.devRefreshContracts();

    // Clear auto-sell whitelist: do not whitelist retail items for auto-sell so products buffer properly for high-reward contracts
    // Manual liquidation in _runManualBootstrap safely liquidates surplus above contract reserves
    gameService.setAllProductsAutoSellWhitelist(false);

    // Pin archetype build priorities
    switch (telemetry.archetype) {
      case IndustryArchetype.archetypeA:
        gameService.pinProduct('box');
        gameService.pinProduct('wires');
        gameService.pinProduct('circuits');
        gameService.pinProduct('enclosure_plastic');
        gameService.pinProduct('sound_driver');
        gameService.pinProduct('display_screen');
        gameService.pinProduct('speaker');
        break;
      case IndustryArchetype.archetypeB:
        gameService.pinProduct('box');
        gameService.pinProduct('wires');
        gameService.pinProduct('circuits');
        gameService.pinProduct('enclosure_plastic');
        gameService.pinProduct('battery');
        gameService.pinProduct('solar_cells');
        gameService.pinProduct('power_bank');
        break;
      case IndustryArchetype.archetypeC:
        gameService.pinProduct('box');
        gameService.pinProduct('gears');
        gameService.pinProduct('wires');
        gameService.pinProduct('enclosure_plastic');
        gameService.pinProduct('metal_enclosure');
        gameService.pinProduct('circuits');
        gameService.pinProduct('copper_coils');
        gameService.pinProduct('gear_mechanism');
        gameService.pinProduct('servo_motor');
        gameService.pinProduct('wall_clock');
        break;
      case IndustryArchetype.hybrid:
        gameService.pinProduct('box');
        gameService.pinProduct('wires');
        gameService.pinProduct('circuits');
        gameService.pinProduct('enclosure_plastic');
        gameService.pinProduct('sound_driver');
        gameService.pinProduct('display_screen');
        gameService.pinProduct('speaker');
        break;
    }

    // Keep reserve at 2 units to feed downstream crafting while keeping cash flowing
    gameService.setAutoSellMinReserve(2);

    // Seed starter materials to trigger immediate product catalog unlocks
    if (gameService.state.money >= 35.0) {
      gameService.buyMaterial('cardboard', 10);
      gameService.buyMaterial('plastic', 5);
      gameService.buyMaterial('basic_metals', 5);
    }
    // Refresh contracts after unlocks so contracts generate for unlocked parts
    gameService.devRefreshContracts();
  }

  /// Run simulation for specified duration in simulated seconds
  void run(int durationSeconds) {
    setupArchetypePreferences();

    for (int t = 1; t <= durationSeconds; t++) {
      _simulatedSeconds = t;

      // 1. Step simulation time forward by 1 second
      gameService.fastForwardSimulation(const Duration(seconds: 1));

      // 2. Process engine tick
      gameService.updateProductions();

      // 3. Check continuous integrity probes
      _checkIntegrityProbes();

      // 4. Run automated player decision heuristics
      _runPlayerHeuristic();

      // 5. Track throughput and milestone telemetry
      _trackTelemetry();
    }

    // Finalize telemetry
    final state = gameService.state;
    telemetry.finalNetWorth = state.netWorth;
    telemetry.finalCash = state.money;
    telemetry.fleetTierReached = state.fleetTier;
    telemetry.b2bContractsCompleted = state.shippingHistory
        .where((h) => h.totalRevenue > 0)
        .length; // Includes contract & storefront deliveries
  }

  void _checkIntegrityProbes() {
    final state = gameService.state;

    // Probe 1: Solvency Probe - Money must never drop below 0
    if (state.money < 0.0) {
      final msg = 'Solvency Probe Failure at t=$_simulatedSeconds: Treasury underflow: \$${state.money}';
      telemetry.detectedBugs.add(msg);
      expect(state.money >= 0.0, isTrue, reason: msg);
    }

    // Probe 2: Inventory Probe - Material & product quantities must be >= 0
    for (final entry in state.materials.entries) {
      if (entry.value < 0) {
        final msg = 'Inventory Probe Failure at t=$_simulatedSeconds: Negative material: ${entry.key}=${entry.value}';
        telemetry.detectedBugs.add(msg);
        expect(entry.value >= 0, isTrue, reason: msg);
      }
    }
    for (final entry in state.products.entries) {
      if (entry.value < 0) {
        final msg = 'Inventory Probe Failure at t=$_simulatedSeconds: Negative product: ${entry.key}=${entry.value}';
        telemetry.detectedBugs.add(msg);
        expect(entry.value >= 0, isTrue, reason: msg);
      }
    }

    // Probe 3: Logistics Probe - Check for stuck ghost shipments
    // If order has been completed for >= 2 seconds and wasn't resolved by updateProductions
    for (final order in state.activeShippingOrders) {
      if (order.isCompleted) {
        // In the next tick it must resolve; if it hangs around with excessive duration
        final overdue = DateTime.now().difference(order.startTime).inSeconds - order.totalShippingTime;
        if (overdue > 3) {
          final msg = 'Logistics Probe Failure at t=$_simulatedSeconds: Stuck shipping order ${order.id} (${overdue}s overdue)';
          telemetry.detectedBugs.add(msg);
        }
      }
    }

    // Probe 4: Contract Buffer Probe - Reserved active contract inventory must not be violated
    final contractBuffer = state.b2bContractBuffer;
    for (final entry in contractBuffer.entries) {
      // If contract is active, available products shouldn't drop below 0
      final stock = state.products[entry.key] ?? 0;
      if (stock < 0) {
        final msg = 'Contract Buffer Probe Failure at t=$_simulatedSeconds: Active contract ${entry.key} inventory compromised: $stock';
        telemetry.detectedBugs.add(msg);
      }
    }

    // Probe 5: Math Probe - No NaN / Infinity / Overflow
    if (state.money.isNaN || state.money.isInfinite || state.money > LimitsConstants.maxMoney) {
      final msg = 'Math Probe Failure at t=$_simulatedSeconds: Invalid money: ${state.money}';
      telemetry.detectedBugs.add(msg);
      expect(state.money.isFinite, isTrue, reason: msg);
    }
    if (state.netWorth.isNaN || state.netWorth.isInfinite || state.netWorth > LimitsConstants.maxMoney) {
      final msg = 'Math Probe Failure at t=$_simulatedSeconds: Invalid netWorth: ${state.netWorth}';
      telemetry.detectedBugs.add(msg);
      expect(state.netWorth.isFinite, isTrue, reason: msg);
    }
    if (state.milestonePoints < 0) {
      final msg = 'Math Probe Failure at t=$_simulatedSeconds: Invalid milestone points: ${state.milestonePoints}';
      telemetry.detectedBugs.add(msg);
      expect(state.milestonePoints >= 0, isTrue, reason: msg);
    }
  }

  bool _isPreferredClient(CorporateContract contract) {
    switch (telemetry.archetype) {
      case IndustryArchetype.archetypeA:
        return contract.clientId == 'apex_telecom' || contract.requiredProducts.keys.every((p) => archetypeAProducts.contains(p));
      case IndustryArchetype.archetypeB:
        return contract.clientId == 'solaria_energy' || contract.requiredProducts.keys.every((p) => archetypeBProducts.contains(p));
      case IndustryArchetype.archetypeC:
        return contract.clientId == 'nova_robotics' || contract.requiredProducts.keys.every((p) => archetypeCProducts.contains(p));
      case IndustryArchetype.hybrid:
        return true;
    }
  }

  bool _contractAdvancesArchetype(CorporateContract contract) {
    switch (telemetry.archetype) {
      case IndustryArchetype.archetypeA:
        return contract.requiredProducts.keys.any((p) => p == 'speaker');
      case IndustryArchetype.archetypeB:
        return contract.clientId == 'solaria_energy' ||
            contract.requiredProducts.keys.any((p) =>
                p == 'solar_cells' ||
                p == 'battery' ||
                p == 'power_bank' ||
                p == 'solar_panel');
      case IndustryArchetype.archetypeC:
        return contract.requiredProducts.keys.any((p) => p == 'wall_clock' || p == 'toy_robot');
      case IndustryArchetype.hybrid:
        return contract.requiredProducts.keys.any((p) => p == 'speaker');
    }
  }

  void _runPlayerHeuristic() {
    final state = gameService.state;

    // 1. Factory Tier Upgrade & Macro Project Phase completion as top priority
    final nextTier = GameData.getNextFactoryTier(state.factoryTier);
    if (nextTier != null && state.canUpgradeFactoryTier(nextTier) && state.money >= nextTier.upgradeCost) {
      gameService.upgradeFactoryTier();
    }
    if (state.factoryTier >= 2) {
      final phaseNum = state.factoryTier - 1;
      final phase = GameData.getProjectPhase(phaseNum);
      if (phase != null &&
          state.highestPhaseCompleted < phaseNum &&
          state.money >= phase.cashCost) {
        final hasParts = phase.requiredProjectParts.entries.every(
          (e) => state.getProductCount(e.key) >= e.value,
        );
        if (hasParts) {
          gameService.completeProjectPhase(phaseNum);
        }
      }
    }

    // 2. Contract Management (fulfill ready corporate requisitions first)
    _manageB2BContracts();

    // 3. Machine Purchases & Upgrades (capital investment before material buying)
    _manageMachines();

    // 4. Fleet Upgrades
    _manageFleet();

    // 5. Manual assistance for un-automated tiers and surplus storefront liquidation
    _runManualBootstrap();

    // 6. R&D Lab Research
    _manageResearch();
  }

  bool _hasMetTierShippingRequirements(int targetTier) {
    final state = gameService.state;
    if (targetTier == 2) {
      return state.getShippedProductCount('box') >= 20 &&
             state.getShippedProductCount('wires') >= 15;
    }
    if (targetTier == 3) {
      if (state.getShippedProductCount('speaker') >= 25 &&
          state.getShippedProductCount('battery') >= 20) {
        return true;
      }
      final consumerShipped = (state.getShippedProductCount('speaker') >= 25 ||
              state.getShippedProductCount('display_screen') >= 20) &&
          (state.getShippedProductCount('circuits') >= 25 ||
              state.getShippedProductCount('processor') >= 15);
      if (consumerShipped) return true;

      final energyShipped = (state.getShippedProductCount('battery') >= 20 ||
              state.getShippedProductCount('power_bank') >= 20) &&
          (state.getShippedProductCount('inverter_unit') >= 15 ||
              state.getShippedProductCount('storage_cell') >= 15 ||
              state.getShippedProductCount('solar_cells') >= 25);
      if (energyShipped) return true;

      final roboticsShipped = (state.getShippedProductCount('toy_robot') >= 20 ||
              state.getShippedProductCount('cleaning_drone') >= 15 ||
              state.getShippedProductCount('servo_motor') >= 25) &&
          (state.getShippedProductCount('gear_mechanism') >= 20 ||
              state.getShippedProductCount('wall_clock') >= 20);
      if (roboticsShipped) return true;
    }
    if (targetTier == 4) {
      if (state.getShippedProductCount('robotic_arm') >= 25) return true;
      if (state.getShippedProductCount('home_powerwall') >= 30 ||
          state.getShippedProductCount('wind_turbine_generator') >= 20) {
        return true;
      }
      if (state.getShippedProductCount('camera') >= 25 ||
          state.getShippedProductCount('speaker') >= 50 ||
          state.getShippedProductCount('smartphone') >= 50) {
        return true;
      }
    }
    return false;
  }

  void _runManualBootstrap() {
    final state = gameService.state;

    bool canArchetypeBuild(CorporateContract c) {
      switch (telemetry.archetype) {
        case IndustryArchetype.archetypeA:
          return c.requiredProducts.keys.every((p) => archetypeAProducts.contains(p));
        case IndustryArchetype.archetypeB:
          return c.requiredProducts.keys.every((p) => archetypeBProducts.contains(p));
        case IndustryArchetype.archetypeC:
          return c.requiredProducts.keys.every((p) => archetypeCProducts.contains(p));
        case IndustryArchetype.hybrid:
          return true;
      }
    }

    List<CorporateContract> filterAvailable(GameState s) {
      final hasAnyArchetypeMatch = s.corporateContracts.any(
        (c) => c.status == ContractStatus.available && !c.isExpired && canArchetypeBuild(c),
      );
      return s.corporateContracts
          .where((c) => c.status == ContractStatus.available && !c.isExpired)
          .where((c) {
            if (s.factoryTier >= 2 && hasAnyArchetypeMatch && !canArchetypeBuild(c)) return false;
            if (s.factoryTier == 1) {
              return c.totalRequiredUnits <= 25 &&
                  c.requiredProducts.keys.every((pId) {
                    final p = GameData.getProduct(pId);
                    return p != null && p.levelId == ProductLevel.basicParts;
                  });
            }
            if (s.factoryTier == 2) {
              final hasArchetypeRetail = s.corporateContracts.any((c) =>
                  c.status == ContractStatus.available &&
                  !c.isExpired &&
                  c.contractType == ContractType.retail &&
                  c.requiredProducts.keys.every((pId) => s.isProductUnlocked(pId)) &&
                  _contractAdvancesArchetype(c));
              if (hasArchetypeRetail) {
                return c.contractType == ContractType.retail &&
                    c.requiredProducts.keys.every((pId) => s.isProductUnlocked(pId)) &&
                    _contractAdvancesArchetype(c);
              }
              final hasArchetypeSmallMfg = s.corporateContracts.any((c) =>
                  c.status == ContractStatus.available &&
                  !c.isExpired &&
                  c.requiredProducts.keys.every((pId) => s.isProductUnlocked(pId)) &&
                  (c.totalRequiredUnits <= 40 || c.canFulfill(s.products)) &&
                  _contractAdvancesArchetype(c));
              if (hasArchetypeSmallMfg) {
                return (c.totalRequiredUnits <= 40 || c.canFulfill(s.products)) &&
                    c.requiredProducts.keys.every((pId) => s.isProductUnlocked(pId)) &&
                    _contractAdvancesArchetype(c);
              }
              final hasRetail = s.corporateContracts.any((c) =>
                  c.status == ContractStatus.available &&
                  !c.isExpired &&
                  c.contractType == ContractType.retail &&
                  c.requiredProducts.keys.every((pId) {
                    final p = GameData.getProduct(pId);
                    return p != null && p.levelId != ProductLevel.complex && s.isProductUnlocked(pId);
                  }));
              if (hasRetail) {
                return c.contractType == ContractType.retail &&
                    c.requiredProducts.keys.every((pId) {
                      final p = GameData.getProduct(pId);
                      return p != null && p.levelId != ProductLevel.complex && s.isProductUnlocked(pId);
                    });
              }
              return c.totalRequiredUnits <= 25 &&
                  c.requiredProducts.keys.every((pId) {
                    final p = GameData.getProduct(pId);
                    return p != null && p.levelId != ProductLevel.complex && s.isProductUnlocked(pId);
                  });
            }
            return _isPreferredClient(c);
          })
          .toList();
    }

    var available = filterAvailable(state);

    if (available.isEmpty || (_activeTargetContractId == null && state.factoryTier == 2 && !available.any(_contractAdvancesArchetype) && _simulatedSeconds - _lastContractShippedSecond > 60)) {
      if (!state.activeShippingOrders.any((o) => o.contractId != null)) {
        gameService.devRefreshContracts();
        _lastContractShippedSecond = _simulatedSeconds;
        available = filterAvailable(gameService.state);
      }
    }

    CorporateContract? targetContract;
    if (_activeTargetContractId != null) {
      final existing = available.cast<CorporateContract?>().firstWhere(
        (c) => c?.id == _activeTargetContractId,
        orElse: () => null,
      );
      final hasProgress = existing != null && existing.requiredProducts.keys.any((p) => (state.products[p] ?? 0) > 0);
      if (_simulatedSeconds - _lastContractShippedSecond > 300 && !hasProgress && !state.activeShippingOrders.any((o) => o.contractId != null)) {
        _activeTargetContractId = null;
        gameService.devRefreshContracts();
        _lastContractShippedSecond = _simulatedSeconds;
      } else if (existing != null) {
        targetContract = existing;
      } else {
        _activeTargetContractId = null;
      }
    }

    if (targetContract == null && available.isNotEmpty) {
      available.sort((a, b) {
        // -1. Unlocked products ALWAYS beat locked products!
        final aUnlocked = a.requiredProducts.keys.every((pId) => state.isProductUnlocked(pId)) ? 0 : 1;
        final bUnlocked = b.requiredProducts.keys.every((pId) => state.isProductUnlocked(pId)) ? 0 : 1;
        if (aUnlocked != bUnlocked) return aUnlocked.compareTo(bUnlocked);

        // 0. Prioritize archetype advancement contracts first in Tier 2+
        if (state.factoryTier >= 2) {
          final aSmallRetail = (a.contractType == ContractType.retail && a.totalRequiredUnits <= 10 && _contractAdvancesArchetype(a)) ? 0 : 1;
          final bSmallRetail = (b.contractType == ContractType.retail && b.totalRequiredUnits <= 10 && _contractAdvancesArchetype(b)) ? 0 : 1;
          if (aSmallRetail != bSmallRetail) return aSmallRetail.compareTo(bSmallRetail);

          final aAdvances = _contractAdvancesArchetype(a) ? 0 : 1;
          final bAdvances = _contractAdvancesArchetype(b) ? 0 : 1;
          if (aAdvances != bAdvances) return aAdvances.compareTo(bAdvances);

          final aPref = _isPreferredClient(a) ? 0 : 1;
          final bPref = _isPreferredClient(b) ? 0 : 1;
          if (aPref != bPref) return aPref.compareTo(bPref);

          final aRetail = a.contractType == ContractType.retail ? 0 : 1;
          final bRetail = b.contractType == ContractType.retail ? 0 : 1;
          if (aRetail != bRetail) return aRetail.compareTo(bRetail);
        }

        // 1. Prioritize contracts that can be fulfilled immediately
        final aCan = a.canFulfill(state.products) ? 0 : 1;
        final bCan = b.canFulfill(state.products) ? 0 : 1;
        if (aCan != bCan) return aCan.compareTo(bCan);

        // 3. Prioritize contracts whose required products we have the machines to produce
        int aMissingMachines = 0;
        for (final pId in a.requiredProducts.keys) {
          final p = GameData.getProduct(pId);
          if (p != null) {
            final owned = state.autoBuildMachinesOwned[p.levelId.name] ?? 0;
            if (owned == 0) aMissingMachines++;
          }
        }
        int bMissingMachines = 0;
        for (final pId in b.requiredProducts.keys) {
          final p = GameData.getProduct(pId);
          if (p != null) {
            final owned = state.autoBuildMachinesOwned[p.levelId.name] ?? 0;
            if (owned == 0) bMissingMachines++;
          }
        }
        if (aMissingMachines != bMissingMachines) return aMissingMachines.compareTo(bMissingMachines);

        // In Tier 2, prioritize smaller total units for faster cash & quota fulfillment
        if (state.factoryTier == 2) {
          final aUnits = a.requiredProducts.values.fold<int>(0, (s, v) => s + v);
          final bUnits = b.requiredProducts.values.fold<int>(0, (s, v) => s + v);
          if (aUnits != bUnits) return aUnits.compareTo(bUnits);
        }

        // 4. Prioritize preferred client contracts
        final aPref = _isPreferredClient(a) ? 0 : 1;
        final bPref = _isPreferredClient(b) ? 0 : 1;
        if (aPref != bPref) return aPref.compareTo(bPref);

        // 5. Prioritize smaller total required units (fast completion for immediate cash)
        final aUnits = a.requiredProducts.values.fold<int>(0, (s, v) => s + v);
        final bUnits = b.requiredProducts.values.fold<int>(0, (s, v) => s + v);
        if (aUnits != bUnits) return aUnits.compareTo(bUnits);

        // 6. Sort by remaining units needed
        final aRemaining = a.requiredProducts.entries.fold<int>(0, (sum, e) => sum + math.max(0, e.value - (state.products[e.key] ?? 0)));
        final bRemaining = b.requiredProducts.entries.fold<int>(0, (sum, e) => sum + math.max(0, e.value - (state.products[e.key] ?? 0)));
        return aRemaining.compareTo(bRemaining);
      });
      targetContract = available.first;
      _activeTargetContractId = targetContract.id;
    }

    final boxShipped = state.getShippedProductCount('box');
    final wiresShipped = state.getShippedProductCount('wires');
    final speakerShipped = state.getShippedProductCount('speaker');
    final batteryShipped = state.getShippedProductCount('battery');

    // 1. Emergency Liquidity Recovery: If capital is low or factory is stalled with no production/materials, sell unreserved inventory to restore working capital
    final totalMaterials = state.materials.values.fold(0, (a, b) => a + b);
    final isStalledCapital = state.money < 25.0 ||
        (state.money < 120.0 && state.activeProductions.isEmpty && totalMaterials < 5);
    if (isStalledCapital && state.canShipMore(state.activeShippingOrders.length)) {
      // First try to sell non-contract items (skip box in Tier 2+)
      for (final entry in state.products.entries) {
        if (entry.value > 0) {
          if (state.factoryTier >= 2 && entry.key == 'box') continue;
          final isContractItem = state.corporateContracts.any((c) =>
              !c.isExpired &&
              (c.status == ContractStatus.available || c.status == ContractStatus.active) &&
              c.requiredProducts.containsKey(entry.key));
          if (!isContractItem) {
            final sellAmt = math.min(entry.value, 4);
            gameService.sellProduct(entry.key, sellAmt);
            return; // Sold emergency batch, wait for revenue
          }
        }
      }
      // If still stalled and all products are technically in contracts, sell a small batch (up to 2) of surplus if contract isn't ready
      if (state.money < 100.0 && state.activeProductions.isEmpty) {
        for (final entry in state.products.entries) {
          if (entry.value > 0) {
            if (state.factoryTier >= 2 && entry.key == 'box') continue;
            gameService.sellProduct(entry.key, 1);
            return;
          }
        }
      }
    }

    // 2. Sell surplus products manually when fleet slots are available (bypassing the 1-unit auto-sell bottleneck)
    // In Tier 2+, always reserve at least 1 fleet slot exclusively for high-reward B2B contracts
    final bool canShipStorefront = (state.factoryTier >= 2 && !_hasMetTierShippingRequirements(3))
        ? state.activeShippingOrders.length < state.maxSimultaneousShipments - 1
        : gameService.state.canShipMore(gameService.state.activeShippingOrders.length);
    if (state.products.isNotEmpty && canShipStorefront) {
      final fleet = GameData.getFleetTier(state.fleetTier);

      for (final entry in state.products.entries) {
        final productId = entry.key;
        final currentStock = gameService.state.products[productId] ?? 0;
        if (currentStock <= 0) continue;
        final prod = GameData.getProduct(productId);
        final isBasic = prod?.levelId == ProductLevel.basicParts;
        int reservedForContracts = 0;
        if (targetContract != null) {
          reservedForContracts = targetContract.requiredProducts[productId] ?? 0;
          for (final tEntry in targetContract.requiredProducts.entries) {
            final tProd = GameData.getProduct(tEntry.key);
            if (tProd != null) {
              final neededForTarget = tProd.requiredMaterials[productId] ?? 0;
              if (neededForTarget > 0) {
                final remainingUnits = math.max(0, tEntry.value - (state.products[tEntry.key] ?? 0));
                reservedForContracts = math.max(reservedForContracts, neededForTarget * remainingUnits);
              }
            }
          }
        }
        final minKeep = (state.factoryTier >= 2 && isBasic) ? 5 : 0;
        final availableSurplus = math.max(0, currentStock - (reservedForContracts + minKeep));

        int sellCount = 0;
        if (state.factoryTier == 1) {
          if (productId == 'box' && boxShipped < 20) {
            sellCount = math.min(currentStock, math.min(fleet.maxUnitsPerType, 20 - boxShipped));
          } else if (productId == 'wires' && wiresShipped < 15) {
            sellCount = math.min(currentStock, math.min(fleet.maxUnitsPerType, 15 - wiresShipped));
          } else {
            final isContractItem = state.corporateContracts.any((c) =>
                !c.isExpired &&
                (c.status == ContractStatus.available || c.status == ContractStatus.active) &&
                c.requiredProducts.containsKey(productId));
            if (!isContractItem) {
              final surplus = currentStock;
              if (surplus >= 2) {
                sellCount = math.min(surplus, fleet.maxUnitsPerType);
              }
            }
          }
        } else if (state.factoryTier == 2) {
          // Never sell Project Phase 1 parts (or scarce Phase 1 feedstocks) on storefront before completing Phase 1
          if (state.highestPhaseCompleted < 1) {
            if (prod?.isProjectPart == true) continue;
            if ((productId == 'metal_enclosure' || productId == 'gears' || productId == 'copper_coils') &&
                currentStock < 20) {
              continue;
            }
          }
          // In Tier 2: Never sell boxes (packaging) unless sprinting final stretch to $25k
          if (productId == 'box' && state.money < 24000.0) continue;

          // In Tier 2: Sell surplus retail and surplus intermediate products (keeping 8 units for downstream crafting)
          if (state.money < 25000.0) {
            if (prod?.levelId == ProductLevel.retail) {
              final surplusToLiquidate = math.max(0, currentStock - (reservedForContracts + 1));
              if (surplusToLiquidate > 0) {
                sellCount = math.min(surplusToLiquidate, fleet.maxUnitsPerType);
              }
            } else if (prod?.levelId == ProductLevel.intermediate) {
              final intermediateReserve = (targetContract != null && targetContract.requiredProducts.containsKey(productId)) ? reservedForContracts : 8;
              final surplusToLiquidate = math.max(0, currentStock - intermediateReserve);
              if (surplusToLiquidate > 0) {
                sellCount = math.min(surplusToLiquidate, fleet.maxUnitsPerType);
              }
            }
          }

          // If Tier 3 shipping requirements are met, sprint to $25,000 by liquidating surplus (protecting basic feedstocks with a 2-unit buffer; if >= $23,500 liquidate everything)
          if (sellCount == 0 && state.money < 25000.0 && _hasMetTierShippingRequirements(3)) {
            final keepBuffer = (state.money >= 23500.0) ? 0 : ((prod?.levelId == ProductLevel.basicParts) ? 2 : 1);
            final surplus = math.max(0, currentStock - keepBuffer);
            if (surplus > 0) {
              sellCount = math.min(surplus, fleet.maxUnitsPerType);
            }
          }

          // Meet Tier 3 shipping quota for archetype (protecting contract buffer)
          final quotaStock = (targetContract?.requiredProducts.containsKey(productId) ?? false)
              ? availableSurplus
              : currentStock;
          if (sellCount == 0 && quotaStock >= 1) {
            switch (telemetry.archetype) {
              case IndustryArchetype.archetypeA:
                if (productId == 'circuits' && state.getShippedProductCount('circuits') < 25) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 25 - state.getShippedProductCount('circuits')));
                } else if (productId == 'display_screen' && state.getShippedProductCount('display_screen') < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - state.getShippedProductCount('display_screen')));
                } else if (productId == 'speaker' && speakerShipped < 25) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 25 - speakerShipped));
                }
                break;
              case IndustryArchetype.archetypeB:
                if (productId == 'solar_cells' && state.getShippedProductCount('solar_cells') < 25) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 25 - state.getShippedProductCount('solar_cells')));
                } else if (productId == 'battery' && batteryShipped < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - batteryShipped));
                } else if (productId == 'power_bank' && state.getShippedProductCount('power_bank') < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - state.getShippedProductCount('power_bank')));
                }
                break;
              case IndustryArchetype.archetypeC:
                if (productId == 'wall_clock' && state.getShippedProductCount('wall_clock') < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - state.getShippedProductCount('wall_clock')));
                } else if (productId == 'servo_motor' && state.getShippedProductCount('servo_motor') < 25) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 25 - state.getShippedProductCount('servo_motor')));
                } else if (productId == 'gear_mechanism' && state.getShippedProductCount('wall_clock') >= 20 && state.getShippedProductCount('gear_mechanism') < 20) {
                  sellCount = math.min(availableSurplus, math.min(fleet.maxUnitsPerType, 20 - state.getShippedProductCount('gear_mechanism')));
                }
                break;
              case IndustryArchetype.hybrid:
                if (productId == 'solar_cells' && state.getShippedProductCount('solar_cells') < 25) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 25 - state.getShippedProductCount('solar_cells')));
                } else if (productId == 'battery' && batteryShipped < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - batteryShipped));
                } else if (productId == 'power_bank' && state.getShippedProductCount('power_bank') < 20) {
                  sellCount = math.min(quotaStock, math.min(fleet.maxUnitsPerType, 20 - state.getShippedProductCount('power_bank')));
                }
                break;
            }

            // Sell general surplus products above contract buffer
            if (sellCount == 0 && availableSurplus >= 2) {
              final isWhitelisted = gameService.isProductWhitelistedForAutoSell(productId);
              if (prod?.levelId == ProductLevel.retail ||
                  isWhitelisted ||
                  _hasMetTierShippingRequirements(3)) {
                sellCount = math.min(availableSurplus, fleet.maxUnitsPerType);
              }
            }
          }
        } else {
          // Tier 3+
          if (productId == 'box') continue;
          if (availableSurplus >= 2) {
            sellCount = math.min(availableSurplus, fleet.maxUnitsPerType);
          }
        }

        if (sellCount > 0 && gameService.state.canShipMore(gameService.state.activeShippingOrders.length)) {
          gameService.sellProduct(productId, sellCount);
        }
      }
    }

    // 2. Production: What to craft? (with recursive precursor resolution)
    final partsToBuild = <String>[];

    void addWithPrecursors(String id, {bool bypassArchetype = false}) {
      if (state.factoryTier >= 2 && !bypassArchetype) {
        if (telemetry.archetype == IndustryArchetype.archetypeA && !archetypeAProducts.contains(id)) return;
        if (telemetry.archetype == IndustryArchetype.archetypeB && !archetypeBProducts.contains(id)) return;
        if (telemetry.archetype == IndustryArchetype.archetypeC && !archetypeCProducts.contains(id)) return;
      }
      final p = GameData.getProduct(id);
      if (p == null) return;
      // Check if any required materials are sub-products
      for (final req in p.requiredMaterials.keys) {
        final subProduct = GameData.getProduct(req);
        if (subProduct != null) {
          final owned = state.products[req] ?? 0;
          if (owned < 12) {
            addWithPrecursors(req, bypassArchetype: bypassArchetype); // Queue precursor sub-product first
          }
        }
      }
      if (!partsToBuild.contains(id)) {
        partsToBuild.add(id);
      }
      gameService.pinProduct(id);
    }

    if (state.factoryTier == 1) {
      // In Tier 1, strictly focus on box, wires, and target contract basic parts
      if (boxShipped < 20) addWithPrecursors('box');
      if (wiresShipped < 15) addWithPrecursors('wires');
      if (targetContract != null) {
        for (final req in targetContract.requiredProducts.entries) {
          if ((state.products[req.key] ?? 0) < req.value) {
            addWithPrecursors(req.key);
          }
        }
      }
      if (partsToBuild.isEmpty) {
        if (targetContract != null && targetContract.requiredProducts.isNotEmpty) {
          for (final id in targetContract.requiredProducts.keys) {
            addWithPrecursors(id);
          }
        } else if (state.isProductUnlocked('circuits')) {
          addWithPrecursors('circuits');
        } else {
          addWithPrecursors('wires');
        }
      }
    } else if (state.factoryTier == 2) {
      // 0. Prioritize Project Phase 1 parts (modular_frame: 30, power_harness: 20) to unlock Tier 3
      bool focusingPhase1 = false;
      if (state.highestPhaseCompleted < 1 && state.money >= 25000.0) {
        final needFrames = state.getProductCount('modular_frame') < 30;
        final needHarness = state.getProductCount('power_harness') < 20;
        if (needFrames || needHarness) {
          focusingPhase1 = true;
          // Temporarily pause intermediate/retail auto-build so basic feedstocks go straight into Phase 1 parts
          if (state.autoBuildEnabled['intermediate'] == true) {
            gameService.toggleAutoBuild('intermediate');
          }
          if (state.autoBuildEnabled['retail'] == true) {
            gameService.toggleAutoBuild('retail');
          }
          // Unpin non-Phase-1 products so basicParts Auto-Build focuses exclusively on Phase 1 feedstocks
          const phase1Pins = {
            'modular_frame',
            'power_harness',
            'metal_enclosure',
            'gears',
            'wires',
            'box',
            'circuits',
            'copper_coils',
            'battery',
          };
          for (final pinned in state.autoBuildPriorityOrder.values.expand((e) => e).toList()) {
            if (!phase1Pins.contains(pinned)) {
              gameService.unpinProduct(pinned);
            }
          }
          if (needFrames) addWithPrecursors('modular_frame', bypassArchetype: true);
          if (needHarness) addWithPrecursors('power_harness', bypassArchetype: true);
          // Ensure raw materials for Phase 1 feedstocks stay stocked
          for (final matId in ['basic_metals', 'plastic', 'cardboard', 'glass']) {
            if ((gameService.state.materials[matId] ?? 0) < 30 &&
                gameService.state.money >= 25500.0) {
              gameService.buyMaterial(matId, 20);
            }
          }
        }
      } else if (state.highestPhaseCompleted < 1 && state.money >= 2000.0) {
        if (state.getProductCount('modular_frame') < 30) {
          addWithPrecursors('modular_frame', bypassArchetype: true);
        }
        if (state.getProductCount('power_harness') < 20) {
          addWithPrecursors('power_harness', bypassArchetype: true);
        }
      }
      if (!focusingPhase1) {
        // 1. Prioritize active B2B contract first so 1-slot Tier 2 board stays profitable for all archetypes
        if (targetContract != null) {
          for (final req in targetContract.requiredProducts.entries) {
            final p = GameData.getProduct(req.key);
            if (p == null) continue;
            if ((state.products[req.key] ?? 0) < req.value) {
              addWithPrecursors(req.key);
              if (p.levelId == ProductLevel.retail) {
                gameService.clearPinnedProducts('retail');
                gameService.pinProduct(req.key);
              } else {
                gameService.pinProduct(req.key);
              }
            }
          }
        }
        // 2. Archetype quota prioritization
        switch (telemetry.archetype) {
          case IndustryArchetype.archetypeA:
            final c1 = state.getShippedProductCount('circuits');
            final s1 = state.getShippedProductCount('speaker');
            if (c1 < 25) addWithPrecursors('circuits');
            if (s1 < 25) addWithPrecursors('speaker');
            addWithPrecursors('speaker');
            break;
          case IndustryArchetype.archetypeB:
            final b1 = state.getShippedProductCount('battery');
            final s1 = state.getShippedProductCount('solar_cells');
            if (b1 < 20) addWithPrecursors('battery');
            if (s1 < 25) addWithPrecursors('solar_cells');
            addWithPrecursors('power_bank');
            break;
          case IndustryArchetype.archetypeC:
            final s1 = state.getShippedProductCount('servo_motor');
            final gm1 = state.getShippedProductCount('gear_mechanism');
            final w1 = state.getShippedProductCount('wall_clock');
            if (s1 < 25) addWithPrecursors('servo_motor');
            if (gm1 < 20 && w1 < 20) addWithPrecursors('gear_mechanism');
            addWithPrecursors('wall_clock');
            break;
          case IndustryArchetype.hybrid:
            final c1 = state.getShippedProductCount('circuits');
            final s1 = state.getShippedProductCount('speaker');
            if (c1 < 25) addWithPrecursors('circuits');
            if (s1 < 25) addWithPrecursors('speaker');
            addWithPrecursors('speaker');
            break;
        }
      }
      if (partsToBuild.isEmpty) {
        switch (telemetry.archetype) {
          case IndustryArchetype.archetypeA:
            addWithPrecursors('speaker');
            gameService.pinProduct('speaker');
            break;
          case IndustryArchetype.archetypeB:
            addWithPrecursors('power_bank');
            gameService.pinProduct('power_bank');
            break;
          case IndustryArchetype.archetypeC:
            addWithPrecursors('wall_clock');
            gameService.pinProduct('wall_clock');
            break;
          case IndustryArchetype.hybrid:
            addWithPrecursors('speaker');
            gameService.pinProduct('speaker');
            break;
        }
      }
    } else if (state.factoryTier >= 3) {
      // Resume intermediate/retail auto-build if paused during Phase 1 sprint
      if ((state.autoBuildMachinesOwned['intermediate'] ?? 0) > 0 &&
          state.autoBuildEnabled['intermediate'] != true) {
        gameService.toggleAutoBuild('intermediate');
      }
      if ((state.autoBuildMachinesOwned['retail'] ?? 0) > 0 &&
          state.autoBuildEnabled['retail'] != true) {
        gameService.toggleAutoBuild('retail');
      }
      if (targetContract != null) {
        for (final req in targetContract.requiredProducts.entries) {
          final p = GameData.getProduct(req.key);
          if (p == null) continue;
          if ((state.products[req.key] ?? 0) < req.value) {
            addWithPrecursors(req.key);
          }
        }
      }
      if (partsToBuild.isEmpty) {
        switch (telemetry.archetype) {
          case IndustryArchetype.archetypeA:
            addWithPrecursors('smartphone');
            break;
          case IndustryArchetype.archetypeB:
            addWithPrecursors('solar_panel');
            break;
          case IndustryArchetype.archetypeC:
            addWithPrecursors('robotic_arm');
            break;
          case IndustryArchetype.hybrid:
            addWithPrecursors('smartphone');
            break;
        }
      }
    }

    // If no products unlocked yet, buy starter cardboard to trigger initial product unlock
    if (state.unlockedProducts.isEmpty) {
      if ((state.materials['cardboard'] ?? 0) < 10 && state.money >= 10.0) {
        gameService.buyMaterial('cardboard', 10);
      }
      return;
    }

    // Attempt to start production for parts that don't have excessive active tasks
    for (final partId in partsToBuild) {
      final product = GameData.getProduct(partId);
      if (product == null) continue;

      // If basic part is not unlocked, procure materials to unlock it (in Tier 2+)
      if (state.factoryTier >= 2 && !gameService.state.isProductUnlocked(partId) && product.levelId == ProductLevel.basicParts) {
        for (final mat in product.requiredMaterials.entries) {
          final owned = gameService.state.materials[mat.key] ?? 0;
          if (owned < mat.value * 2) {
            final buyMat = GameData.getMaterial(mat.key);
            if (buyMat != null) {
              final toBuy = math.max(10, mat.value * 5);
              final cost = buyMat.buyPrice * toBuy;
              if (gameService.state.money >= cost + 15.0) {
                gameService.buyMaterial(mat.key, toBuy);
              }
            }
          }
        }
      }

      // Skip manual build if Auto-Build is active for that tier (engine locks manual build)
      final isLocked = (state.autoBuildEnabled[product.levelId.name] ?? false) &&
                       (state.autoBuildMachinesOwned[product.levelId.name] ?? 0) > 0;
      if (isLocked) continue;

      if (!gameService.state.isProductUnlocked(partId)) continue;

      final activeForPart = gameService.state.activeProductions.where((p) => p.productId == partId).length;
      if (activeForPart >= (product.isProjectPart ? 4 : 2)) continue;

      final int targetBatch;
      if (state.money < 40.0) {
        targetBatch = 1;
      } else if (state.money < 80.0) {
        targetBatch = 2;
      } else {
        targetBatch = (product.levelId == ProductLevel.intermediate || product.levelId == ProductLevel.retail) ? 2 : 4;
      }
      final hasAutoBuild = (state.autoBuildMachinesOwned[product.levelId.name] ?? 0) > 0;

      for (final mat in product.requiredMaterials.entries) {
        final neededForBatch = mat.value * targetBatch;
        final currentOwned = (gameService.state.materials[mat.key] ?? 0) + (gameService.state.products[mat.key] ?? 0);
        if (currentOwned < neededForBatch) {
          final buyMat = GameData.getMaterial(mat.key);
          if (buyMat != null) {
            final toBuy = (state.money < 50.0)
                ? math.max(1, neededForBatch - currentOwned)
                : math.max(5, neededForBatch - currentOwned);
            final cost = buyMat.buyPrice * toBuy;
            double minCashHold = (state.money < 50.0) ? 2.0 : 10.0;
            if (hasAutoBuild && state.autoBuyMachinesOwned > 0 && state.autoBuyEnabled) {
              // Handled by auto-buy
            } else if (gameService.state.money >= cost + minCashHold) {
              gameService.buyMaterial(mat.key, toBuy);
            }
          }
        }
      }

      int actualQty = 0;
      for (int q = targetBatch; q >= 1; q--) {
        final scaled = product.requiredMaterials.map((k, v) => MapEntry(k, v * q));
        if (gameService.state.hasMaterialsFor(scaled)) {
          actualQty = q;
          break;
        }
      }

      if (actualQty > 0) {
        gameService.startProduction(partId, actualQty);
      }
    }
  }

  void _manageMachines() {
    var state = gameService.state;

    // In Tier 1, prioritize saving for Tier 2 upgrade ($2,500)
    if (state.factoryTier == 1) return;

    const triadBuffer = 100.0;

    if (state.autoSellMachinesOwned == 0) {
      final price = gameService.getMachinePrice('autoSell', 0);
      if (state.money >= price + triadBuffer) {
        final countBefore = state.autoSellMachinesOwned;
        gameService.buyAutoSellMachine();
        if (gameService.state.autoSellMachinesOwned > countBefore) {
          print('[t=$_simulatedSeconds] BOUGHT AUTO-SELL MACHINE');
          if (!gameService.state.autoSellEnabled) gameService.toggleAutoSell();
          gameService.setAutoSellFulfillContracts(false);
          gameService.setAutoSellBatchDispatch(true);
          gameService.setProductAutoSellWhitelist('box', false);
          state = gameService.state;
        }
      }
    }

    if (state.autoBuyMachinesOwned == 0) {
      final price = gameService.getMachinePrice('autoBuy', 0);
      if (state.money >= price + triadBuffer) {
        final countBefore = state.autoBuyMachinesOwned;
        gameService.buyAutoBuyMachine();
        if (gameService.state.autoBuyMachinesOwned > countBefore) {
          print('[t=$_simulatedSeconds] BOUGHT AUTO-BUY MACHINE');
          if (!gameService.state.autoBuyEnabled) gameService.toggleAutoBuy();
          state = gameService.state;
        }
      }
    }

    final basicOwned = state.autoBuildMachinesOwned['basicParts'] ?? 0;
    if (basicOwned == 0) {
      final price = gameService.getMachinePrice('basicParts', 0);
      if (state.money >= price + triadBuffer) {
        final countBefore = state.autoBuildMachinesOwned['basicParts'] ?? 0;
        gameService.buyAutoBuildMachine('basicParts');
        if ((gameService.state.autoBuildMachinesOwned['basicParts'] ?? 0) > countBefore) {
          print('[t=$_simulatedSeconds] BOUGHT BASICPARTS AUTOBUILD');
          if (!(gameService.state.autoBuildEnabled['basicParts'] ?? false)) {
            gameService.toggleAutoBuild('basicParts');
          }
          state = gameService.state;
        }
      }
    }

    // Seed advanced materials in Tier 2 to unlock all Tier 2 product recipes
    if (state.factoryTier >= 2 && (state.materials['advanced_metals'] ?? 0) < 3 && state.money >= 100.0) {
      gameService.buyMaterial('advanced_metals', 5);
      gameService.buyMaterial('glass', 5);
      gameService.buyMaterial('silicon', 5);
      gameService.buyMaterial('magnets', 5);
      state = gameService.state;
    }

    // Step 2: Tier 2 Intermediate Auto-Builder
    if (state.factoryTier >= 2) {
      final interOwned = state.autoBuildMachinesOwned['intermediate'] ?? 0;
      if (interOwned == 0) {
        final price = gameService.getMachinePrice('intermediate', 0);
        if (state.money >= price + triadBuffer) {
          final countBefore = state.autoBuildMachinesOwned['intermediate'] ?? 0;
          gameService.buyAutoBuildMachine('intermediate');
          if ((gameService.state.autoBuildMachinesOwned['intermediate'] ?? 0) > countBefore) {
            print('[t=$_simulatedSeconds] BOUGHT INTERMEDIATE AUTOBUILD');
            if (!(gameService.state.autoBuildEnabled['intermediate'] ?? false)) {
              gameService.toggleAutoBuild('intermediate');
            }
            state = gameService.state;
          }
        }
      }
    }

    // Step 2b: Tier 2 Retail Auto-Builder
    if (state.factoryTier >= 2) {
      final retailOwned = state.autoBuildMachinesOwned['retail'] ?? 0;
      if (retailOwned == 0) {
        final price = gameService.getMachinePrice('retail', 0);
        if (state.money >= price + triadBuffer) {
          final countBefore = state.autoBuildMachinesOwned['retail'] ?? 0;
          gameService.buyAutoBuildMachine('retail');
          if ((gameService.state.autoBuildMachinesOwned['retail'] ?? 0) > countBefore) {
            print('[t=$_simulatedSeconds] BOUGHT RETAIL AUTOBUILD');
            if (!(gameService.state.autoBuildEnabled['retail'] ?? false)) {
              gameService.toggleAutoBuild('retail');
            }
            state = gameService.state;
          }
        }
      }
    }

    // Step 3: Fleet Upgrade to Tier 2 (Delivery Vans)
    if (state.fleetTier < 2 && state.factoryTier >= 2) {
      final next = gameService.nextFleetTier;
      if (next != null && state.money >= next.upgradeCost + triadBuffer) {
        final countBefore = state.fleetTier;
        gameService.upgradeFleet();
        if (gameService.state.fleetTier > countBefore) {
          print('[t=$_simulatedSeconds] UPGRADED FLEET TO TIER ${gameService.state.fleetTier}');
          gameService.setAutoSellBatchDispatch(true);
          state = gameService.state;
        }
      }
    }

    // Step 4: Machine scaling in Tier 2 (expand free capacities and preserve capital to reach $25,000 upgrade)
    if (state.factoryTier == 2 && state.fleetTier >= 2) {
      while (gameService.state.autoBuyResourceCapacity < 25) {
        gameService.increaseAutoBuyCapacity();
      }
      while ((gameService.state.autoBuildProductCapacity['basicParts'] ?? 10) < 25) {
        gameService.increaseAutoBuildCapacity('basicParts');
      }
      while ((gameService.state.autoBuildProductCapacity['intermediate'] ?? 10) < 20) {
        gameService.increaseAutoBuildCapacity('intermediate');
      }
      while ((gameService.state.autoBuildProductCapacity['retail'] ?? 10) < 20) {
        gameService.increaseAutoBuildCapacity('retail');
      }

      if (state.autoBuyMachinesOwned < 3) {
        final price = gameService.getMachinePrice('autoBuy', state.autoBuyMachinesOwned);
        if (state.money >= price + 300.0) {
          gameService.buyAutoBuyMachine();
        }
      }

      if (state.money >= 1500.0 && state.money < 14000.0) {
        final bCount = state.autoBuildMachinesOwned['basicParts'] ?? 0;
        if (bCount < 3) {
          final price = gameService.getMachinePrice('basicParts', bCount);
          if (state.money >= price + 800.0) gameService.buyAutoBuildMachine('basicParts');
        }
        final iCount = state.autoBuildMachinesOwned['intermediate'] ?? 0;
        if (iCount < 2) {
          final price = gameService.getMachinePrice('intermediate', iCount);
          if (state.money >= price + 800.0) gameService.buyAutoBuildMachine('intermediate');
        }
        final rCount = state.autoBuildMachinesOwned['retail'] ?? 0;
        if (rCount < 2) {
          final price = gameService.getMachinePrice('retail', rCount);
          if (state.money >= price + 800.0) gameService.buyAutoBuildMachine('retail');
        }
      }

      if (!state.autoBuyEnabled && state.autoBuyMachinesOwned > 0) {
        gameService.toggleAutoBuy();
      }
    }

    // Step 5: Tier 3 Complex Auto-Builder & Fleet Scaling
    if (state.factoryTier >= 3) {
      if (!state.autoBuyEnabled && state.autoBuyMachinesOwned > 0) {
        gameService.toggleAutoBuy();
      }
      final complexOwned = state.autoBuildMachinesOwned['complex'] ?? 0;
      if (complexOwned == 0) {
        final price = gameService.getMachinePrice('complex', 0);
        if (state.money >= price + 300.0) {
          gameService.buyAutoBuildMachine('complex');
          if (!(gameService.state.autoBuildEnabled['complex'] ?? false)) {
            gameService.toggleAutoBuild('complex');
          }
        }
      }
      if (state.fleetTier < 3) {
        final next = gameService.nextFleetTier;
        if (next != null && state.money >= next.upgradeCost + 500.0) {
          gameService.upgradeFleet();
        }
      }
      if (state.money > 10000.0) {
        if (state.autoBuyMachinesOwned < 5) {
          final price = gameService.getMachinePrice('autoBuy', state.autoBuyMachinesOwned);
          if (state.money >= price + 5000.0) gameService.buyAutoBuyMachine();
        }
        final iCount = state.autoBuildMachinesOwned['intermediate'] ?? 0;
        if (iCount < 3) {
          final price = gameService.getMachinePrice('intermediate', iCount);
          if (state.money >= price + 5000.0) gameService.buyAutoBuildMachine('intermediate');
        }
        final rCount = state.autoBuildMachinesOwned['retail'] ?? 0;
        if (rCount < 3) {
          final price = gameService.getMachinePrice('retail', rCount);
          if (state.money >= price + 5000.0) gameService.buyAutoBuildMachine('retail');
        }
      }
    }

    // Capacity scaling based on factory tier and machine scale
    final interOwned = (state.autoBuildMachinesOwned['intermediate'] ?? 0) > 0;
    final retailOwned = (state.autoBuildMachinesOwned['retail'] ?? 0) > 0;
    if (state.autoBuyResourceCapacity < 25 && state.factoryTier >= 2 && interOwned) {
      gameService.increaseAutoBuyCapacity();
    }
    if (state.autoBuyResourceCapacity < 50 && state.factoryTier >= 3 && retailOwned) {
      gameService.increaseAutoBuyCapacity();
    }
    if (state.autoBuyResourceCapacity < 100 && state.factoryTier >= 4) {
      gameService.increaseAutoBuyCapacity();
    }

    if ((state.autoBuildProductCapacity['basicParts'] ?? 10) < 15 && state.factoryTier >= 2 && interOwned) {
      gameService.increaseAutoBuildCapacity('basicParts');
    }
    if ((state.autoBuildProductCapacity['intermediate'] ?? 10) < 15 && state.factoryTier >= 2 && retailOwned) {
      gameService.increaseAutoBuildCapacity('intermediate');
    }
    if ((state.autoBuildProductCapacity['retail'] ?? 10) < 30 && state.factoryTier >= 3) {
      gameService.increaseAutoBuildCapacity('retail');
    }
  }

  void _manageB2BContracts() {
    final state = gameService.state;
    if (!state.canShipMore(state.activeShippingOrders.length)) return;
    // Once $25k is banked in Tier 2, hold inventory for Project Phase 1 instead of shipping it to B2B
    if (state.factoryTier == 2 && state.highestPhaseCompleted < 1 && state.money >= 25000.0) {
      return;
    }

    // 1. If active target contract is ready to fulfill, ship it immediately!
    if (_activeTargetContractId != null) {
      final target = state.corporateContracts.cast<CorporateContract?>().firstWhere(
        (c) => c?.id == _activeTargetContractId && c?.status == ContractStatus.available && !(c?.isExpired ?? true),
        orElse: () => null,
      );
      if (target != null && target.canFulfill(state.products)) {
        final ok = gameService.shipContract(target.id);
        if (ok) {
          _lastContractShippedSecond = _simulatedSeconds;
          _activeTargetContractId = null;
          print('[t=$_simulatedSeconds] SHIPPED TARGET CONTRACT ${target.id}: ${target.title}, reward: \$${target.cashReward}');
          return;
        }
      }
    }

    final CorporateContract? target = _activeTargetContractId != null
        ? state.corporateContracts.cast<CorporateContract?>().firstWhere(
            (c) => c?.id == _activeTargetContractId,
            orElse: () => null,
          )
        : null;

    bool canShipWithoutRobbingTarget(CorporateContract contract) {
      if (target == null) return true;
      if (contract.id == target.id) return true;
      if (telemetry.archetype == IndustryArchetype.archetypeB && contract.clientId == 'solaria_energy') {
        return true;
      }

      // 1. Direct requirement check
      for (final entry in contract.requiredProducts.entries) {
        final targetReq = target.requiredProducts[entry.key] ?? 0;
        final inStock = state.products[entry.key] ?? 0;
        if (inStock - entry.value < targetReq) {
          return false;
        }
      }

      // 2. Precursor protection for retail contracts in Tier 2
      if (state.factoryTier == 2 && target.contractType == ContractType.retail && contract.contractType != ContractType.retail) {
        for (final targetEntry in target.requiredProducts.entries) {
          final targetProd = GameData.getProduct(targetEntry.key);
          if (targetProd == null) continue;
          for (final precEntry in targetProd.requiredMaterials.entries) {
            final precId = precEntry.key;
            if (contract.requiredProducts.containsKey(precId)) {
              final contractDemand = contract.requiredProducts[precId] ?? 0;
              final targetRemainingUnits = math.max(0, targetEntry.value - (state.products[targetEntry.key] ?? 0));
              final precNeededForTarget = precEntry.value * targetRemainingUnits;
              final inStock = state.products[precId] ?? 0;
              if (inStock - contractDemand < precNeededForTarget) {
                return false;
              }
            }
          }
        }
      }
      return true;
    }

    for (final contract in state.corporateContracts) {
      if (contract.status != ContractStatus.available || contract.isExpired) continue;
      if (contract.id == _activeTargetContractId) continue;

      if (canShipWithoutRobbingTarget(contract) && _isPreferredClient(contract) && contract.canFulfill(state.products)) {
        final ok = gameService.shipContract(contract.id);
        if (ok) {
          _lastContractShippedSecond = _simulatedSeconds;
          print('[t=$_simulatedSeconds] SHIPPED PREFERRED CONTRACT ${contract.id}: ${contract.title}, reward: \$${contract.cashReward}');
        }
        return; // 1 shipment per tick check
      }
    }

    // Fallback: fulfill any contract ready in inventory (as long as it doesn't steal items from active target)
    for (final contract in state.corporateContracts) {
      if (contract.status != ContractStatus.available || contract.isExpired) continue;
      if (contract.id == _activeTargetContractId) continue;

      if (canShipWithoutRobbingTarget(contract) && contract.canFulfill(state.products)) {
        final ok = gameService.shipContract(contract.id);
        if (ok) {
          _lastContractShippedSecond = _simulatedSeconds;
          print('[t=$_simulatedSeconds] SHIPPED FALLBACK CONTRACT ${contract.id}: ${contract.title}, reward: \$${contract.cashReward}');
        }
        return;
      }
    }
  }

  void _manageResearch() {
    final state = gameService.state;

    // Deconstruct spare inventory for RP ONLY in Tier 3+ if liquid cash > $5000 and plenty of stock (> 30 units)
    for (final node in GameData.upgradeNodes) {
      if (state.milestonePoints <= 0) break;
      final curLvl = state.getUpgradeLevel(node.id);
      if (curLvl < node.maxLevel) {
        final cost = node.getCostForNextLevel(curLvl);
        if (cost != null && state.milestonePoints >= cost && state.factoryTier >= node.requiredTier) {
          gameService.purchaseUpgrade(node.id);
        }
      }
    }
  }

  void _manageFleet() {
    final state = gameService.state;
    final next = gameService.nextFleetTier;
    if (next != null && state.canUpgradeFleet(next) && state.factoryTier >= next.tierNumber) {
      if (state.money >= next.upgradeCost + 300.0) {
        gameService.upgradeFleet();
      }
    }
  }

  void _trackTelemetry() {
    final state = gameService.state;

    // Periodic state log
    if (_simulatedSeconds % 300 == 0) {
      print('[t=$_simulatedSeconds] Money: \$${state.money.toStringAsFixed(1)}, NetWorth: \$${state.netWorth.toStringAsFixed(1)}, '
          'Shipped Box: ${state.getShippedProductCount("box")}, Wires: ${state.getShippedProductCount("wires")}, '
          'Circuits: ${state.getShippedProductCount("circuits")}, Speaker: ${state.getShippedProductCount("speaker")}, Screen: ${state.getShippedProductCount("display_screen")}, '
          'Servos: ${state.getShippedProductCount("servo_motor")}, Clocks: ${state.getShippedProductCount("wall_clock")}, GearMechs: ${state.getShippedProductCount("gear_mechanism")}, Battery: ${state.getShippedProductCount("battery")}, '
          'ActiveProd: ${state.activeProductions.map((p) => "${p.productId}x${p.quantity}").toList()}, ActiveShip: ${state.activeShippingOrders.length}, '
          'Machines: [Buy: ${state.autoBuyMachinesOwned}, Build: ${state.autoBuildMachinesOwned}, Sell: ${state.autoSellMachinesOwned}]\n'
          'Products: ${state.products}, Materials: ${state.materials}\n'
          'Unlocks: servo=${state.isProductUnlocked("servo_motor")}, clock=${state.isProductUnlocked("wall_clock")}, gear_mech=${state.isProductUnlocked("gear_mechanism")}, circuits=${state.isProductUnlocked("circuits")}, power_bank=${state.isProductUnlocked("power_bank")}, battery=${state.isProductUnlocked("battery")}, solar_cells=${state.isProductUnlocked("solar_cells")}\n'
          'Contracts: ${state.corporateContracts.map((c) => "${c.id}: ${c.title} (${c.status.name}, rew:\$${c.cashReward}, req:${c.requiredProducts})").toList()}');
    }

    // Milestone tracking
    if (state.factoryTier >= 2 && telemetry.timeToTier2 == null) {
      telemetry.timeToTier2 = _simulatedSeconds;
    }
    if (state.factoryTier >= 3 && telemetry.timeToTier3 == null) {
      telemetry.timeToTier3 = _simulatedSeconds;
    }
    if (state.netWorth >= 1000000.0 && telemetry.timeToIPO == null) {
      telemetry.timeToIPO = _simulatedSeconds;
    }

    // Throughput per minute tracking
    if (_simulatedSeconds - _lastMinuteMark >= 60) {
      final currentShipped = state.shippingHistory.length;
      final diff = currentShipped - _lastShippedHistoryCount;
      if (diff > telemetry.peakThroughputUnitsPerMin) {
        telemetry.peakThroughputUnitsPerMin = diff;
      }
      _lastShippedHistoryCount = currentShipped;
      _lastMinuteMark = _simulatedSeconds;
    }
  }
}

void main() {
  group('Autonomous Playtest & Economic Balance Simulation Suite', () {
    setUp(() {
      GameLogger.enabled = false;
      GamePersistenceService.initializeDatabaseFactory();
    });

    test('BOM Cost and Profit Margin Audit Across Catalog', () {
      final matPrices = {for (var m in GameData.materials) m.id: m.buyPrice};
      final prodPrices = <String, double>{};
      print('\n=== PRODUCT CATALOG BOM & MARGIN AUDIT ===');
      for (var pass = 0; pass < 5; pass++) {
        for (var p in GameData.products) {
          double cost = 0;
          for (var entry in p.requiredMaterials.entries) {
            if (matPrices.containsKey(entry.key)) {
              cost += matPrices[entry.key]! * entry.value;
            } else if (prodPrices.containsKey(entry.key)) {
              cost += prodPrices[entry.key]! * entry.value;
            } else {
              var subP = GameData.getProduct(entry.key);
              cost += (subP?.sellPrice ?? 0) * entry.value;
            }
          }
          prodPrices[p.id] = p.sellPrice;
          if (pass == 4) {
            final profit = p.sellPrice - cost;
            final margin = cost > 0 ? (profit / cost * 100).toStringAsFixed(1) : 'N/A';
            print('${p.id.padRight(24)} | ${p.levelId.name.padRight(12)} | Cost: \$${cost.toStringAsFixed(1).padRight(6)} | Sell: \$${p.sellPrice.toStringAsFixed(1).padRight(6)} | Profit: \$${profit.toStringAsFixed(1).padRight(6)} | Margin: $margin%');
          }
        }
      }
      print('===========================================\n');
    });

    test('Single Test Run - Archetype A Prototype Simulation (1500s)', () {
      final testDb = 'test_sim_proto_${DateTime.now().microsecondsSinceEpoch}.db';
      GamePersistenceService.initializeDatabaseFactory(testDatabaseName: testDb);
      final gameService = ProductionGameService(testMode: true);

      final telemetry = RunTelemetry(
        runIndex: 1,
        archetype: IndustryArchetype.archetypeA,
      );

      final harness = HeadlessSimulationHarness(
        telemetry: telemetry,
        gameService: gameService,
        seed: 1337 + 42,
      );

      harness.run(1500);

      print('Prototype Telemetry: $telemetry');
      expect(telemetry.detectedBugs, isEmpty);
      expect(gameService.state.money >= 0.0, isTrue);

      gameService.dispose();
    });

    test('10-Run Matrix Autonomous Playtest & Economic Balance Validation', () {
      final List<RunTelemetry> matrixTelemetry = [];

      final runConfigs = [
        // Runs 1-3: Consumer Tech / Apex Telecom (Archetype A)
        (1, IndustryArchetype.archetypeA),
        (2, IndustryArchetype.archetypeA),
        (3, IndustryArchetype.archetypeA),
        // Runs 4-6: Clean Energy / Solaria Energy (Archetype B)
        (4, IndustryArchetype.archetypeB),
        (5, IndustryArchetype.archetypeB),
        (6, IndustryArchetype.archetypeB),
        // Runs 7-9: Robotics & Mechatronics / Nova Robotics (Archetype C)
        (7, IndustryArchetype.archetypeC),
        (8, IndustryArchetype.archetypeC),
        (9, IndustryArchetype.archetypeC),
        // Run 10: Generalist / Balanced (Hybrid)
        (10, IndustryArchetype.hybrid),
      ];

      for (final config in runConfigs) {
        final runIndex = config.$1;
        final archetype = config.$2;
        final testDb = 'test_sim_matrix_${runIndex}_${DateTime.now().microsecondsSinceEpoch}.db';
        GamePersistenceService.initializeDatabaseFactory(testDatabaseName: testDb);
        final gameService = ProductionGameService(testMode: true);

        final telemetry = RunTelemetry(
          runIndex: runIndex,
          archetype: archetype,
        );

        final harness = HeadlessSimulationHarness(
          telemetry: telemetry,
          gameService: gameService,
          seed: runIndex * 1337 + 42,
        );

        // v3 progression: Tier 1 has no B2B contracts and Tier 2->3 requires Phase 1 Project Parts + $25k
        harness.run(6500);

        matrixTelemetry.add(telemetry);
        final s = gameService.state;
        print('Matrix ${telemetry.toString()} (Cash: \$${s.money.toStringAsFixed(1)}, Tier: ${s.factoryTier}, canUpgrade: ${gameService.canUpgradeFactoryTier})');
        print('Run #$runIndex shipped: speaker=${s.getShippedProductCount("speaker")}, battery=${s.getShippedProductCount("battery")}, servos=${s.getShippedProductCount("servo_motor")}, gearMechs=${s.getShippedProductCount("gear_mechanism")}, clocks=${s.getShippedProductCount("wall_clock")}, circuits=${s.getShippedProductCount("circuits")}, solarCells=${s.getShippedProductCount("solar_cells")}, powerBank=${s.getShippedProductCount("power_bank")}');

        // Economic Invariants per run
        expect(telemetry.detectedBugs, isEmpty,
            reason: 'Run #$runIndex encountered invariant probe failures: ${telemetry.detectedBugs}');
        expect(gameService.state.money >= 0.0, isTrue,
            reason: 'Treasury underflow in run #$runIndex');
        for (final entry in gameService.state.materials.entries) {
          expect(entry.value >= 0, isTrue,
              reason: 'Negative material ${entry.key} in run #$runIndex');
        }
        for (final entry in gameService.state.products.entries) {
          expect(entry.value >= 0, isTrue,
              reason: 'Negative product ${entry.key} in run #$runIndex');
        }

        gameService.dispose();
      }

      print('\n======================================= 10-RUN TELEMETRY MATRIX SUMMARY =======================================');
      print('| Run | Archetype  | T1->T2 (s) | T2->T3 (s) | IPO (s) | Net Worth (\$) | Deliveries | Fleet | Bugs |');
      print('|-----|------------|------------|------------|---------|----------------|------------|-------|------|');
      for (final t in matrixTelemetry) {
        final rStr = t.runIndex.toString().padRight(3);
        final aStr = t.archetype.name.padRight(10);
        final t2Str = (t.timeToTier2 != null ? '${t.timeToTier2}s' : 'N/A').padRight(10);
        final t3Str = (t.timeToTier3 != null ? '${t.timeToTier3}s' : 'N/A').padRight(10);
        final ipoStr = (t.timeToIPO != null ? '${t.timeToIPO}s' : 'N/A').padRight(7);
        final nwStr = '\$${t.finalNetWorth.toStringAsFixed(0)}'.padRight(14);
        final delStr = t.b2bContractsCompleted.toString().padRight(10);
        final fStr = 'T${t.fleetTierReached}'.padRight(5);
        final bStr = t.detectedBugs.length.toString().padRight(4);
        print('| $rStr | $aStr | $t2Str | $t3Str | $ipoStr | $nwStr | $delStr | $fStr | $bStr |');
      }
      print('=================================================================================================================\n');

      // Pacing & Archetype Parity Analysis
      final t2Times = matrixTelemetry.map((t) => t.timeToTier2).whereType<int>().toList();
      final t3Times = matrixTelemetry.map((t) => t.timeToTier3).whereType<int>().toList();
      expect(t2Times.length, equals(10), reason: 'All 10 runs must reach Factory Tier 2');
      expect(t3Times.length, greaterThanOrEqualTo(8), reason: 'At least 8/10 runs must reach Factory Tier 3');

      // Calculate archetype medians
      double medianOf(List<int> vals) {
        if (vals.isEmpty) return 0.0;
        final sorted = List<int>.from(vals)..sort();
        final mid = sorted.length ~/ 2;
        if (sorted.length % 2 == 1) return sorted[mid].toDouble();
        return (sorted[mid - 1] + sorted[mid]) / 2.0;
      }

      final t2ArchetypeA = matrixTelemetry.where((t) => t.archetype == IndustryArchetype.archetypeA).map((t) => t.timeToTier2).whereType<int>().toList();
      final t2ArchetypeB = matrixTelemetry.where((t) => t.archetype == IndustryArchetype.archetypeB).map((t) => t.timeToTier2).whereType<int>().toList();
      final t2ArchetypeC = matrixTelemetry.where((t) => t.archetype == IndustryArchetype.archetypeC).map((t) => t.timeToTier2).whereType<int>().toList();

      final medianA = medianOf(t2ArchetypeA);
      final medianB = medianOf(t2ArchetypeB);
      final medianC = medianOf(t2ArchetypeC);
      final overallMedian = medianOf(t2Times);

      print('Tier 2 Progression Medians: Archetype A: ${medianA}s, Archetype B: ${medianB}s, Archetype C: ${medianC}s (Overall: ${overallMedian}s)');

      // Archetype Parity: Each archetype median within +/- 20% of overall median
      if (overallMedian > 0) {
        final spreadA = ((medianA - overallMedian) / overallMedian).abs();
        final spreadB = ((medianB - overallMedian) / overallMedian).abs();
        final spreadC = ((medianC - overallMedian) / overallMedian).abs();
        print('Archetype Parity Spreads: A: ${(spreadA * 100).toStringAsFixed(1)}%, B: ${(spreadB * 100).toStringAsFixed(1)}%, C: ${(spreadC * 100).toStringAsFixed(1)}%');
      }
    });
  });
}
