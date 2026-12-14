// Production.INC Game State

import 'dart:math' as math;
import 'game_models.dart';
import 'game_data.dart';
import 'auto_sell_log_entry.dart';
import '../constants/game_constants.dart';

// Represents a production task in progress
class ProductionTask {
  final String id;
  final String productId;
  final DateTime startTime;
  final double durationSeconds;
  final int quantity;
  final bool isQueued; // New field for queue system

  const ProductionTask({
    required this.id,
    required this.productId,
    required this.startTime,
    required this.durationSeconds,
    required this.quantity,
    this.isQueued = false,
  });

  bool get isCompleted {
    final now = DateTime.now();
    final elapsed = now.difference(startTime).inMilliseconds / 1000.0;
    return elapsed >= durationSeconds;
  }

  double get progress {
    if (isQueued) return 0.0; // Queued items show 0% progress
    final now = DateTime.now();
    final elapsed = now.difference(startTime).inMilliseconds / 1000.0;
    return (elapsed / durationSeconds).clamp(0.0, 1.0);
  }

  // Create a copy with updated fields for queue management
  ProductionTask copyWith({
    String? id,
    String? productId,
    DateTime? startTime,
    double? durationSeconds,
    int? quantity,
    bool? isQueued,
  }) {
    return ProductionTask(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      startTime: startTime ?? this.startTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      quantity: quantity ?? this.quantity,
      isQueued: isQueued ?? this.isQueued,
    );
  }
}

// Main game state - player's current situation
class GameState {
  final double money;
  final Map<String, int> materials; // materialId -> quantity owned
  final Map<String, int> products; // productId -> quantity owned
  final List<ProductionTask> activeProductions;
  final List<ShippingOrder> activeShippingOrders;
  final List<ShippingHistory> shippingHistory;
  final Map<String, int> machines; // machineId -> quantity owned (future)
  final Map<String, int>
  buildQuantityPreferences; // productId -> preferred quantity (1 or 10)
  final Map<String, int>
  buyQuantityPreferences; // materialId -> preferred quantity (1, 5, or 10)
  final Map<String, int>
  sellQuantityPreferences; // productId -> preferred quantity (1, 5, or 10)
  final Set<String> unlockedProducts; // productId -> unlocked status
  final Map<String, bool>
  productUnlockStatus; // productId -> unlock status cache for performance
  
  // Auto-Buy Machine state (v1.5.0 - in development)
  final int autoBuyMachinesOwned; // Number of auto-buy machines owned
  final bool autoBuyEnabled; // Master on/off toggle for auto-buy machines
  final DateTime? lastAutoBuyTick; // Last time auto-buy tick was processed
  final int autoBuyResourceCapacity; // Player-configurable capacity per resource (increments of 10)
  final int autoBuyIntakeLevel; // Intake capacity level (Phase 8: High-Throughput Automation)

  // Auto-Build Machine state (v1.5.0 Phase 2 - in development)
  final Map<String, int> autoBuildMachinesOwned; // tier -> number of machines (e.g., 'basicParts' -> 2)
  final Map<String, bool> autoBuildEnabled; // tier -> on/off toggle (e.g., 'basicParts' -> true)
  final Map<String, DateTime?> lastAutoBuildTick; // tier -> last tick time
  final Map<String, int> autoBuildProductCapacity; // tier -> capacity setting (e.g., 'basicParts' -> 10)
  final Map<String, int> autoBuildThroughputLevel; // tier -> throughput level (Phase 8: High-Throughput Automation)
  final Map<String, List<String>> autoBuildPriorityOrder; // tier -> prioritized product IDs in building order

  // Phase 9A: Auto-Ship toggles for B2B contracts
  final bool autoShipRetail; // Auto-ship retail B2B contracts when fulfillable
  final bool autoShipManufacturing; // Auto-ship manufacturing B2B contracts when fulfillable

  // Phase 9B & Phase 14: Auto-Sell Dispatchers state
  final int autoSellMachinesOwned; // Number of auto-sell dispatchers owned
  final bool autoSellEnabled; // Master on/off toggle for auto-sell dispatchers
  final int autoSellThroughputLevel; // Throughput level multiplier for auto-sell
  final Set<String> autoSellWhitelistedProductIds; // Product IDs permitted to be automatically sold
  final bool autoSellBatchDispatch; // Auto-dispatch assembled batches via shipping fleet
  final bool autoSellFulfillContracts; // Auto-fulfill eligible B2B corporate contracts
  final int autoSellMinReserve; // Global minimum stock threshold preserved across whitelisted products
  final List<AutoSellLogEntry> autoSellRecentLog; // Recent automated dispatches and contract fulfillments (max 10)

  // Factory Tier progression state (Phase 1)
  final int factoryTier; // Current factory license tier (1: Garage, 2: Light Assembly, 3: Precision, 4: Megafactory)

  // Phase 2: B2B Corporate Contracts & Dynamic Logistics state
  final int fleetTier; // Logistics Fleet Tier (1: Bikes, 2: Vans, 3: Trucks, 4: Planes)
  final Map<String, int> clientReputation; // clientId -> reputation points
  final List<CorporateContract> corporateContracts; // Active/available corporate contracts

  // Progression Overhaul: Milestone Points, HUB Milestones, Project Phases, Upgrade Tree & Industry Mastery
  final int milestonePoints; // Available Milestone Points (MP)
  final int totalMilestonePointsEarned; // Cumulative MP earned in current run
  final Set<String> completedMilestones; // Completed HUB milestone IDs
  final int highestPhaseCompleted; // Highest Macro Project Phase completed (0-4)
  final Map<String, int> upgradeLevels; // upgradeId -> level
  final Map<String, int> industryMasteryXp; // IndustryBranch.name -> cumulative XP
  final Map<String, int> claimedMasteryMpLevels; // IndustryBranch.name -> highest Mastery level that awarded MP

  // Phase 5: Prestige / Initial Public Offering (IPO) state
  final int prestigeCount; // Number of IPOs completed
  final int goldenShares; // Current Golden Shares held
  final int lifetimeGoldenShares; // All-time Golden Shares earned
  final double lifetimeRevenue; // All-time revenue accrued across all prestiges
  final int lifetimeUnitsShipped; // All-time units shipped across all prestiges
  final Set<String> unlockedPrestigePerks; // Unlocked perk IDs
  final Set<String> redeemedCodes; // Persistent redeemed codes (e.g. PRODUCTION2026)
  final Map<String, int> lifetimeShippedProducts; // Cumulative lifetime units shipped per product

  const GameState({
    this.money = 100.0, // Starting money
    this.materials = const {},
    this.products = const {},
    this.activeProductions = const [],
    this.activeShippingOrders = const [],
    this.shippingHistory = const [],
    this.machines = const {},
    this.buildQuantityPreferences = const {},
    this.buyQuantityPreferences = const {},
    this.sellQuantityPreferences = const {},
    this.unlockedProducts = const {},
    this.productUnlockStatus = const {},
    this.autoBuyMachinesOwned = 0,
    this.autoBuyEnabled = false,
    this.lastAutoBuyTick,
    this.autoBuyResourceCapacity = 10, // Default starting capacity
    this.autoBuyIntakeLevel = 1,
    required this.autoBuildMachinesOwned, // Required - default to empty map
    required this.autoBuildEnabled, // Required - default to empty map
    required this.lastAutoBuildTick, // Required - default to empty map
    required this.autoBuildProductCapacity, // Required - default to empty map
    this.autoBuildThroughputLevel = const {},
    this.autoBuildPriorityOrder = const {},
    this.autoShipRetail = false,
    this.autoShipManufacturing = false,
    this.autoSellMachinesOwned = 0,
    this.autoSellEnabled = false,
    this.autoSellThroughputLevel = 1,
    this.autoSellWhitelistedProductIds = const {},
    this.autoSellBatchDispatch = true,
    this.autoSellFulfillContracts = true,
    this.autoSellMinReserve = 0,
    this.autoSellRecentLog = const [],
    this.factoryTier = 1, // Default to Tier 1: Garage Workshop
    this.fleetTier = 1, // Default to Tier 1: Courier Bikes
    this.clientReputation = const {},
    this.corporateContracts = const [],
    this.milestonePoints = 0,
    this.totalMilestonePointsEarned = 0,
    this.completedMilestones = const {},
    this.highestPhaseCompleted = 0,
    this.upgradeLevels = const {},
    this.industryMasteryXp = const {},
    this.claimedMasteryMpLevels = const {},
    this.prestigeCount = 0,
    this.goldenShares = 0,
    this.lifetimeGoldenShares = 0,
    this.lifetimeRevenue = 0.0,
    this.lifetimeUnitsShipped = 0,
    this.unlockedPrestigePerks = const {},
    this.redeemedCodes = const {},
    this.lifetimeShippedProducts = const {},
  });

  GameState copyWith({
    double? money,
    Map<String, int>? materials,
    Map<String, int>? products,
    List<ProductionTask>? activeProductions,
    List<ShippingOrder>? activeShippingOrders,
    List<ShippingHistory>? shippingHistory,
    Map<String, int>? machines,
    Map<String, int>? buildQuantityPreferences,
    Map<String, int>? buyQuantityPreferences,
    Map<String, int>? sellQuantityPreferences,
    Set<String>? unlockedProducts,
    Map<String, bool>? productUnlockStatus,
    int? autoBuyMachinesOwned,
    bool? autoBuyEnabled,
    DateTime? lastAutoBuyTick,
    int? autoBuyResourceCapacity,
    int? autoBuyIntakeLevel,
    Map<String, int>? autoBuildMachinesOwned,
    Map<String, bool>? autoBuildEnabled,
    Map<String, DateTime?>? lastAutoBuildTick,
    Map<String, int>? autoBuildProductCapacity,
    Map<String, int>? autoBuildThroughputLevel,
    Map<String, List<String>>? autoBuildPriorityOrder,
    bool? autoShipRetail,
    bool? autoShipManufacturing,
    int? autoSellMachinesOwned,
    bool? autoSellEnabled,
    int? autoSellThroughputLevel,
    Set<String>? autoSellWhitelistedProductIds,
    bool? autoSellBatchDispatch,
    bool? autoSellFulfillContracts,
    int? autoSellMinReserve,
    List<AutoSellLogEntry>? autoSellRecentLog,
    int? factoryTier,
    int? fleetTier,
    Map<String, int>? clientReputation,
    List<CorporateContract>? corporateContracts,
    int? milestonePoints,
    int? totalMilestonePointsEarned,
    Set<String>? completedMilestones,
    int? highestPhaseCompleted,
    Map<String, int>? upgradeLevels,
    Map<String, int>? industryMasteryXp,
    Map<String, int>? claimedMasteryMpLevels,
    int? prestigeCount,
    int? goldenShares,
    int? lifetimeGoldenShares,
    double? lifetimeRevenue,
    int? lifetimeUnitsShipped,
    Set<String>? unlockedPrestigePerks,
    Set<String>? redeemedCodes,
    Map<String, int>? lifetimeShippedProducts,
  }) {
    return GameState(
      money: money ?? this.money,
      materials: materials ?? this.materials,
      products: products ?? this.products,
      activeProductions: activeProductions ?? this.activeProductions,
      activeShippingOrders: activeShippingOrders ?? this.activeShippingOrders,
      shippingHistory: shippingHistory ?? this.shippingHistory,
      machines: machines ?? this.machines,
      buildQuantityPreferences:
          buildQuantityPreferences ?? this.buildQuantityPreferences,
      buyQuantityPreferences:
          buyQuantityPreferences ?? this.buyQuantityPreferences,
      sellQuantityPreferences:
          sellQuantityPreferences ?? this.sellQuantityPreferences,
      unlockedProducts: unlockedProducts ?? this.unlockedProducts,
      productUnlockStatus: productUnlockStatus ?? this.productUnlockStatus,
      autoBuyMachinesOwned: autoBuyMachinesOwned ?? this.autoBuyMachinesOwned,
      autoBuyEnabled: autoBuyEnabled ?? this.autoBuyEnabled,
      lastAutoBuyTick: lastAutoBuyTick ?? this.lastAutoBuyTick,
      autoBuyResourceCapacity: autoBuyResourceCapacity ?? this.autoBuyResourceCapacity,
      autoBuyIntakeLevel: autoBuyIntakeLevel ?? this.autoBuyIntakeLevel,
      autoBuildMachinesOwned: autoBuildMachinesOwned ?? this.autoBuildMachinesOwned,
      autoBuildEnabled: autoBuildEnabled ?? this.autoBuildEnabled,
      lastAutoBuildTick: lastAutoBuildTick ?? this.lastAutoBuildTick,
      autoBuildProductCapacity: autoBuildProductCapacity ?? this.autoBuildProductCapacity,
      autoBuildThroughputLevel: autoBuildThroughputLevel ?? this.autoBuildThroughputLevel,
      autoBuildPriorityOrder: autoBuildPriorityOrder ?? this.autoBuildPriorityOrder,
      autoShipRetail: autoShipRetail ?? this.autoShipRetail,
      autoShipManufacturing: autoShipManufacturing ?? this.autoShipManufacturing,
      autoSellMachinesOwned:
          autoSellMachinesOwned ?? this.autoSellMachinesOwned,
      autoSellEnabled: autoSellEnabled ?? this.autoSellEnabled,
      autoSellThroughputLevel:
          autoSellThroughputLevel ?? this.autoSellThroughputLevel,
      autoSellWhitelistedProductIds:
          autoSellWhitelistedProductIds ?? this.autoSellWhitelistedProductIds,
      autoSellBatchDispatch:
          autoSellBatchDispatch ?? this.autoSellBatchDispatch,
      autoSellFulfillContracts:
          autoSellFulfillContracts ?? this.autoSellFulfillContracts,
      autoSellMinReserve: autoSellMinReserve ?? this.autoSellMinReserve,
      autoSellRecentLog: autoSellRecentLog ?? this.autoSellRecentLog,
      factoryTier: factoryTier ?? this.factoryTier,
      fleetTier: fleetTier ?? this.fleetTier,
      clientReputation: clientReputation ?? this.clientReputation,
      corporateContracts: corporateContracts ?? this.corporateContracts,
      milestonePoints: milestonePoints ?? this.milestonePoints,
      totalMilestonePointsEarned:
          totalMilestonePointsEarned ?? this.totalMilestonePointsEarned,
      completedMilestones: completedMilestones ?? this.completedMilestones,
      highestPhaseCompleted:
          highestPhaseCompleted ?? this.highestPhaseCompleted,
      upgradeLevels: upgradeLevels ?? this.upgradeLevels,
      industryMasteryXp: industryMasteryXp ?? this.industryMasteryXp,
      claimedMasteryMpLevels:
          claimedMasteryMpLevels ?? this.claimedMasteryMpLevels,
      prestigeCount: prestigeCount ?? this.prestigeCount,
      goldenShares: goldenShares ?? this.goldenShares,
      lifetimeGoldenShares: lifetimeGoldenShares ?? this.lifetimeGoldenShares,
      lifetimeRevenue: lifetimeRevenue ?? this.lifetimeRevenue,
      lifetimeUnitsShipped: lifetimeUnitsShipped ?? this.lifetimeUnitsShipped,
      unlockedPrestigePerks: unlockedPrestigePerks ?? this.unlockedPrestigePerks,
      redeemedCodes: redeemedCodes ?? this.redeemedCodes,
      lifetimeShippedProducts:
          lifetimeShippedProducts ?? this.lifetimeShippedProducts,
    );
  }


  // Helper methods
  bool isCodeRedeemed(String code) => redeemedCodes.contains(code.trim().toUpperCase());
  int getMaterialCount(String materialId) => materials[materialId] ?? 0;
  int getProductCount(String productId) => products[productId] ?? 0;
  bool canAfford(double price) => money >= price;
  bool isProductUnlocked(String productId) =>
      unlockedProducts.contains(productId);

  bool hasMaterialsFor(Map<String, int> required) {
    for (final entry in required.entries) {
      final materialCount = getMaterialCount(entry.key);
      final productCount = getProductCount(entry.key);
      final totalAvailable = materialCount + productCount;

      if (totalAvailable < entry.value) {
        return false;
      }
    }
    return true;
  }

  // Check if player has ever produced a specific product (for unlock logic)
  bool hasProduced(String productId) {
    return getProductCount(productId) > 0 || getShippedProductCount(productId) > 0;
  }

  // Calculate total quantity of a product shipped across all shipping history
  int getShippedProductCount(String productId) {
    final lifetime = lifetimeShippedProducts[productId];
    if (lifetime != null && lifetime > 0) {
      return lifetime;
    }
    int total = 0;
    for (final order in shippingHistory) {
      for (final item in order.items) {
        if (item.productId == productId) {
          total += item.quantity;
        }
      }
    }
    return total;
  }

  // Check if player meets all prerequisites to upgrade to next tier (T1->T2 starter gate; T2+ via Project Phases)
  bool canUpgradeFactoryTier(FactoryTier nextTier) {
    if (money < nextTier.upgradeCost) {
      return false;
    }
    if (nextTier.tierNumber == 2) {
      for (final entry in nextTier.requiredShippedProducts.entries) {
        if (getShippedProductCount(entry.key) < entry.value) {
          return false;
        }
      }
      return true;
    }
    // Tiers 3, 4, 5 are gated by Macro Project Phases (handled via completeProjectPhase)
    final requiredPhase = nextTier.tierNumber - 2;
    return highestPhaseCompleted >= requiredPhase;
  }

  // Phase 2: Reputation and Logistics Helper Methods
  /// Returns the inventory quantities committed to active or target corporate requisitions
  Map<String, int> get b2bContractBuffer {
    final buffer = <String, int>{};
    for (final contract in corporateContracts) {
      if (contract.isExpired) continue;
      if (contract.status == ContractStatus.active) {
        for (final entry in contract.requiredProducts.entries) {
          buffer[entry.key] = (buffer[entry.key] ?? 0) + entry.value;
        }
      } else if (autoSellFulfillContracts && contract.status == ContractStatus.available) {
        // Reserve available contracts for products the factory can produce (unlocked and tier-appropriate)
        bool canProduce = true;
        for (final pId in contract.requiredProducts.keys) {
          final prod = GameData.getProduct(pId);
          if (prod == null || !isProductUnlocked(pId)) {
            canProduce = false;
            break;
          }
          if (factoryTier == 1 && prod.levelId != ProductLevel.basicParts) {
            canProduce = false;
            break;
          }
          if (factoryTier == 2 && prod.levelId == ProductLevel.complex) {
            canProduce = false;
            break;
          }
        }
        if (canProduce) {
          for (final entry in contract.requiredProducts.entries) {
            final cur = buffer[entry.key] ?? 0;
            if (entry.value > cur) {
              buffer[entry.key] = entry.value;
            }
          }
        }
      }
    }
    return buffer;
  }

  int getReputation(String clientId) => clientReputation[clientId] ?? 0;

  int getReputationLevel(String clientId) {
    final rep = getReputation(clientId);
    if (rep >= B2BContractConstants.level4Threshold) return 4;
    if (rep >= B2BContractConstants.level3Threshold) return 3;
    if (rep >= B2BContractConstants.level2Threshold) return 2;
    if (rep >= B2BContractConstants.level1Threshold) return 1;
    return 0;
  }

  String getReputationTitle(String clientId) {
    switch (getReputationLevel(clientId)) {
      case 4:
        return 'Executive Partner';
      case 3:
        return 'Strategic Alliance';
      case 2:
        return 'Preferred Vendor';
      case 1:
        return 'Partner';
      default:
        return 'Neutral';
    }
  }

  double getMaterialDiscount(String materialId) {
    double bestDiscount = 0.0;
    for (final client in GameData.corporateClients) {
      if (client.discountMaterialIds.contains(materialId)) {
        final level = getReputationLevel(client.id);
        final repDiscount = level * 0.05; // 0%, 5%, 10%, 15%, 20%
        final branch = getClientBranch(client.id);
        final masteryDiscount = getIndustryMasteryLevel(branch) *
            IndustryMasteryConstants.materialDiscountPerLevel;
        final total = (repDiscount + masteryDiscount).clamp(0.0, 0.35);
        if (total > bestDiscount) {
          bestDiscount = total;
        }
      }
    }
    return bestDiscount;
  }

  double getContractBonusMultiplier(String clientId) {
    final level = getReputationLevel(clientId);
    if (level >= 4) return 0.15;
    if (level == 3) return 0.10;
    if (level == 2) return 0.05;
    return 0.0;
  }

  int get maxSimultaneousShipments {
    int maxShipments = GameData.getFleetTier(fleetTier).maxSimultaneousShipments;
    // Quantum Warp Dispatch grants +1 concurrent dispatch slot
    if (hasPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch)) {
      maxShipments += 1;
    }
    return maxShipments;
  }

  bool canShipMore(int currentActiveOrders) {
    return currentActiveOrders < maxSimultaneousShipments;
  }

  bool canUpgradeFleet(LogisticsFleetTier nextTier) {
    return money >= nextTier.upgradeCost;
  }

  /// Maximum number of concurrent B2B contract slots, scaling by factory tier + Upgrade Tree.
  int get maxContractSlots {
    final base = B2BContractConstants.getBaseSlotsForTier(factoryTier);
    if (base <= 0) return 0; // B2B unlocks at Tier 2
    final deskLevel = getUpgradeLevel('b2b_dispatch_desk');
    return base + deskLevel;
  }

  /// Contract refill cooldown in seconds, scaling down by tier + B2B Dispatch Desk.
  int get contractRefillDurationSeconds {
    final base = B2BContractConstants.getBaseRefillSecondsForTier(factoryTier);
    if (base <= 0) return 0;
    final deskLevel = getUpgradeLevel('b2b_dispatch_desk');
    final factor = deskLevel >= 2 ? 0.60 : (deskLevel == 1 ? 0.80 : 1.0);
    return (base * factor).round().clamp(10, 600);
  }

  // =========================================================================
  // Milestone Upgrade Tree & Industry Mastery Helpers
  // =========================================================================

  int getUpgradeLevel(String upgradeId) => upgradeLevels[upgradeId] ?? 0;

  bool isMilestoneCompleted(String milestoneId) =>
      completedMilestones.contains(milestoneId);

  int get totalSpentMilestonePoints {
    int spent = 0;
    for (final entry in upgradeLevels.entries) {
      final node = GameData.getUpgradeNode(entry.key);
      if (node == null) continue;
      for (int lvl = 0; lvl < entry.value && lvl < node.mpCostPerLevel.length; lvl++) {
        spent += node.mpCostPerLevel[lvl];
      }
    }
    return spent;
  }

  int get effectiveAutoBuyCapacityLimit {
    final base = GameData.getFactoryTier(factoryTier).autoBuyCapacityLimit;
    final exp = getUpgradeLevel('factory_expansion');
    final bonus = exp == 1 ? 25 : (exp == 2 ? 60 : (exp >= 3 ? 120 : 0));
    return base + bonus;
  }

  int get effectiveMachineLimit {
    final base = GameData.getFactoryTier(factoryTier).machineLimit;
    final exp = getUpgradeLevel('factory_expansion');
    final bonus = exp == 1 ? 5 : (exp == 2 ? 10 : (exp >= 3 ? 20 : 0));
    return base + bonus;
  }

  int get effectiveThroughputLimit {
    final base = GameData.getFactoryTier(factoryTier).throughputLimit;
    final over = getUpgradeLevel('throughput_overdrive');
    final bonus = over == 1 ? 3 : (over == 2 ? 6 : (over >= 3 ? 10 : 0));
    return base + bonus;
  }

  int get oemExtraBuildsPerTick {
    final lvl = getUpgradeLevel('high_speed_stamping');
    if (lvl <= 0) return 0;
    return GameData.getUpgradeNode('high_speed_stamping')?.getEffectAtLevel(lvl).toInt() ?? 0;
  }

  double get oemScrapRecoveryChance {
    final lvl = getUpgradeLevel('lean_scrap_recovery');
    if (lvl <= 0) return 0.0;
    return GameData.getUpgradeNode('lean_scrap_recovery')?.getEffectAtLevel(lvl) ?? 0.0;
  }

  double get oemManufacturingMultiplier {
    final lvl = getUpgradeLevel('oem_bulk_contracts');
    if (lvl <= 0) return 1.0;
    return GameData.getUpgradeNode('oem_bulk_contracts')?.getEffectAtLevel(lvl) ?? 1.0;
  }

  double get oemPayloadCompressionFactor {
    final lvl = getUpgradeLevel('compact_palletizing');
    if (lvl <= 0) return 1.0;
    return GameData.getUpgradeNode('compact_palletizing')?.getEffectAtLevel(lvl) ?? 1.0;
  }

  double get retailSellMultiplier {
    final lvl = getUpgradeLevel('brand_equity');
    final base = lvl <= 0
        ? 1.0
        : (GameData.getUpgradeNode('brand_equity')?.getEffectAtLevel(lvl) ?? 1.0);
    return base * (1.0 + verticalIntegrationBonus);
  }

  double get retailIngredientSaveChance {
    final lvl = getUpgradeLevel('jit_assembly');
    if (lvl <= 0) return 0.0;
    return GameData.getUpgradeNode('jit_assembly')?.getEffectAtLevel(lvl) ?? 0.0;
  }

  double get retailSpeedMultiplier {
    final lvl = getUpgradeLevel('express_finishing');
    if (lvl <= 0) return 1.0;
    return GameData.getUpgradeNode('express_finishing')?.getEffectAtLevel(lvl) ?? 1.0;
  }

  double get retailBountyMultiplier {
    final lvl = getUpgradeLevel('luxury_tenders');
    if (lvl <= 0) return 1.0;
    return GameData.getUpgradeNode('luxury_tenders')?.getEffectAtLevel(lvl) ?? 1.0;
  }

  /// All-Rounder synergy: rewards investing in both OEM Parts and Retail Brand
  double get verticalIntegrationBonus {
    final viLvl = getUpgradeLevel('vertical_integration');
    if (viLvl <= 0) return 0.0;
    final perRank = GameData.getUpgradeNode('vertical_integration')?.getEffectAtLevel(viLvl) ?? 0.0;
    int oemRanks = 0;
    int retailRanks = 0;
    for (final node in GameData.upgradeNodes) {
      final lvl = getUpgradeLevel(node.id);
      if (node.branch == UpgradeBranch.oemParts) oemRanks += lvl;
      if (node.branch == UpgradeBranch.retailBrand) retailRanks += lvl;
    }
    final sharedRanks = oemRanks < retailRanks ? oemRanks : retailRanks;
    return (sharedRanks.clamp(0, 5)) * perRank;
  }

  double get globalBuildSpeedMultiplier {
    final overLvl = getUpgradeLevel('throughput_overdrive');
    final overMult = overLvl <= 0
        ? 1.0
        : (GameData.getUpgradeNode('throughput_overdrive')?.getEffectAtLevel(overLvl) ?? 1.0);
    return overMult * (1.0 + verticalIntegrationBonus);
  }

  double get logisticsSpeedMultiplier {
    double mult = 1.0;
    if (hasPrestigePerk(PrestigeConstants.perkQuantumWarpDispatch)) {
      mult *= PrestigeConstants.quantumWarpSpeedBonus;
    }
    return mult;
  }

  static IndustryBranch getClientBranch(String clientId) {
    switch (clientId) {
      case 'solaria_energy':
        return IndustryBranch.cleanEnergy;
      case 'nova_robotics':
        return IndustryBranch.robotics;
      case 'apex_telecom':
      default:
        return IndustryBranch.consumerTech;
    }
  }

  int getIndustryMasteryXp(IndustryBranch branch) =>
      industryMasteryXp[branch.name] ?? 0;

  int getIndustryMasteryLevel(IndustryBranch branch) {
    final xp = getIndustryMasteryXp(branch);
    int level = 0;
    for (final threshold in IndustryMasteryConstants.levelThresholds) {
      if (xp >= threshold) {
        level++;
      } else {
        break;
      }
    }
    return level;
  }

  double getIndustryB2BBonus(IndustryBranch branch) =>
      getIndustryMasteryLevel(branch) * IndustryMasteryConstants.b2bBonusPerLevel;

  // =========================================================================
  // Phase 5: Prestige / Initial Public Offering (IPO) Helpers & Valuations
  // =========================================================================

  bool hasPrestigePerk(String perkId) => unlockedPrestigePerks.contains(perkId);

  /// Global production speed multiplier boosted by lifetime Golden Shares
  /// (+3% per lifetime share, capped at 2.5x so spending shares never penalizes speed)
  double get prestigeSpeedMultiplier {
    final effectiveShares = math.max(goldenShares, lifetimeGoldenShares);
    return (1.0 + (effectiveShares * PrestigeConstants.speedBoostPerGoldenShare))
        .clamp(1.0, PrestigeConstants.maxPrestigeSpeedMultiplier);
  }

  /// Total market value of all materials currently held in inventory
  double get totalMaterialsMarketValue {
    double total = 0.0;
    for (final entry in materials.entries) {
      if (entry.value <= 0) continue;
      final mat = GameData.getMaterial(entry.key);
      total += entry.value * (mat?.buyPrice ?? 1.0);
    }
    return total;
  }

  /// Total market value of all finished manufactured products held in inventory
  double get totalProductsMarketValue {
    double total = 0.0;
    for (final entry in products.entries) {
      if (entry.value <= 0) continue;
      final prod = GameData.getProduct(entry.key);
      total += entry.value * (prod?.sellPrice ?? 4.0);
    }
    return total;
  }

  /// Total capital value invested in manufacturing automation machines
  double get totalMachineCapitalValue {
    double total = autoBuyMachinesOwned * AutoBuyConstants.machineCost;
    for (final count in autoBuildMachinesOwned.values) {
      total += count * AutoBuildConstants.machineCost;
    }
    total += autoSellMachinesOwned * 1000.0;
    return total;
  }

  /// Comprehensive Net Worth: Cash + Materials + Products + Automation Capital
  double get netWorth =>
      money +
      totalMaterialsMarketValue +
      totalProductsMarketValue +
      totalMachineCapitalValue;

  /// Dynamic Net Worth threshold for next IPO: $1M * 2^prestigeCount, capped at $10M
  double get nextIpoNetWorthThreshold => math.min(
        PrestigeConstants.ipoMaxNetWorthThreshold,
        PrestigeConstants.ipoNetWorthThreshold *
            math.pow(2, math.max(0, prestigeCount)).toDouble(),
      );

  /// Player qualifies for IPO at Factory Tier 4+ after reaching nextIpoNetWorthThreshold
  /// or completing Phase 4 (prevents spending $10M on Phase 4 from soft-locking IPO)
  bool get canInitiateIPO =>
      factoryTier >= PrestigeConstants.ipoMinFactoryTier &&
      (netWorth >= nextIpoNetWorthThreshold || highestPhaseCompleted >= 4);

  /// Total units shipped in current run
  int get currentRunUnitsShipped {
    int total = 0;
    for (final history in shippingHistory) {
      for (final item in history.items) {
        total += item.quantity;
      }
    }
    return total;
  }

  /// Total revenue generated in current run
  double get currentRunRevenue {
    double total = 0.0;
    for (final history in shippingHistory) {
      total += history.totalRevenue;
    }
    return total;
  }

  /// Projected Golden Shares earned upon conducting an IPO (diminishing returns)
  int get pendingGoldenShares {
    if (!canInitiateIPO) return 0;
    final fromNetWorth = (3.0 *
            math.sqrt(math.max(0.0, netWorth) /
                PrestigeConstants.goldenShareNetWorthUnit))
        .floor();
    final fromRevenue = (2.0 *
            math.sqrt(math.max(0.0, currentRunRevenue) /
                PrestigeConstants.goldenShareRevenueUnit))
        .floor();
    final fromPhases = highestPhaseCompleted >= 4
        ? 15
        : (highestPhaseCompleted == 3
            ? 6
            : (highestPhaseCompleted == 2 ? 2 : 0));
    return fromNetWorth + fromRevenue + fromPhases;
  }

  /// Serialize GameState to JSON map
  Map<String, dynamic> toJson() {
    return {
      'money': money,
      'materials': materials,
      'products': products,
      'machines': machines,
      'buildQuantityPreferences': buildQuantityPreferences,
      'buyQuantityPreferences': buyQuantityPreferences,
      'sellQuantityPreferences': sellQuantityPreferences,
      'unlockedProducts': unlockedProducts.toList(),
      'productUnlockStatus': productUnlockStatus,
      'autoBuyMachinesOwned': autoBuyMachinesOwned,
      'autoBuyEnabled': autoBuyEnabled,
      'lastAutoBuyTick': lastAutoBuyTick?.toIso8601String(),
      'autoBuyResourceCapacity': autoBuyResourceCapacity,
      'autoBuyIntakeLevel': autoBuyIntakeLevel,
      'autoBuildMachinesOwned': autoBuildMachinesOwned,
      'autoBuildEnabled': autoBuildEnabled,
      'lastAutoBuildTick': lastAutoBuildTick
          .map((k, v) => MapEntry(k, v?.toIso8601String())),
      'autoBuildProductCapacity': autoBuildProductCapacity,
      'autoBuildThroughputLevel': autoBuildThroughputLevel,
      'autoBuildPriorityOrder': autoBuildPriorityOrder,
      'autoShipRetail': autoShipRetail,
      'autoShipManufacturing': autoShipManufacturing,
      'autoSellMachinesOwned': autoSellMachinesOwned,
      'autoSellEnabled': autoSellEnabled,
      'autoSellThroughputLevel': autoSellThroughputLevel,
      'autoSellWhitelistedProductIds': autoSellWhitelistedProductIds.toList(),
      'autoSellBatchDispatch': autoSellBatchDispatch,
      'autoSellFulfillContracts': autoSellFulfillContracts,
      'autoSellMinReserve': autoSellMinReserve,
      'autoSellRecentLog': autoSellRecentLog.map((e) => e.toJson()).toList(),
      'factoryTier': factoryTier,
      'fleetTier': fleetTier,
      'clientReputation': clientReputation,
      'milestonePoints': milestonePoints,
      'totalMilestonePointsEarned': totalMilestonePointsEarned,
      'completedMilestones': completedMilestones.toList(),
      'highestPhaseCompleted': highestPhaseCompleted,
      'upgradeLevels': upgradeLevels,
      'industryMasteryXp': industryMasteryXp,
      'claimedMasteryMpLevels': claimedMasteryMpLevels,
      'prestigeCount': prestigeCount,
      'goldenShares': goldenShares,
      'lifetimeGoldenShares': lifetimeGoldenShares,
      'lifetimeRevenue': lifetimeRevenue,
      'lifetimeUnitsShipped': lifetimeUnitsShipped,
      'unlockedPrestigePerks': unlockedPrestigePerks.toList(),
      'redeemedCodes': redeemedCodes.toList(),
      'lifetimeShippedProducts': lifetimeShippedProducts,
    };
  }

  /// Deserialize GameState from JSON map
  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      money: (json['money'] as num?)?.toDouble() ?? 100.0,
      materials: (json['materials'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          const {},
      products: (json['products'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          const {},
      machines: (json['machines'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          const {},
      buildQuantityPreferences:
          (json['buildQuantityPreferences'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      buyQuantityPreferences:
          (json['buyQuantityPreferences'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      sellQuantityPreferences:
          (json['sellQuantityPreferences'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      unlockedProducts: (json['unlockedProducts'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {},
      productUnlockStatus:
          (json['productUnlockStatus'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, v as bool),
              ) ??
              const {},
      autoBuyMachinesOwned: json['autoBuyMachinesOwned'] as int? ??
          json['auto_buy_machines_owned'] as int? ??
          0,
      autoBuyEnabled: json['autoBuyEnabled'] as bool? ??
          json['auto_buy_enabled'] as bool? ??
          false,
      lastAutoBuyTick: json['lastAutoBuyTick'] != null
          ? DateTime.tryParse(json['lastAutoBuyTick'] as String)
          : null,
      autoBuyResourceCapacity: json['autoBuyResourceCapacity'] as int? ??
          json['auto_buy_resource_capacity'] as int? ??
          10,
      autoBuyIntakeLevel: json['autoBuyIntakeLevel'] as int? ??
          json['auto_buy_intake_level'] as int? ??
          1,
      autoBuildMachinesOwned:
          (json['autoBuildMachinesOwned'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      autoBuildEnabled:
          (json['autoBuildEnabled'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, v as bool),
              ) ??
              const {},
      lastAutoBuildTick:
          (json['lastAutoBuildTick'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(
                    k, v != null ? DateTime.tryParse(v as String) : null),
              ) ??
              const {},
      autoBuildProductCapacity:
          (json['autoBuildProductCapacity'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      autoBuildThroughputLevel:
          (json['autoBuildThroughputLevel'] as Map<String, dynamic>? ??
                  json['auto_build_throughput_level'] as Map<String, dynamic>?)
              ?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      autoBuildPriorityOrder:
          (json['autoBuildPriorityOrder'] as Map<String, dynamic>? ??
                  json['auto_build_priority_order'] as Map<String, dynamic>?)
              ?.map(
                (k, v) => MapEntry(
                  k,
                  (v as List<dynamic>).map((e) => e.toString()).toList(),
                ),
              ) ??
              const {},
      autoShipRetail: json['autoShipRetail'] as bool? ??
          json['auto_ship_retail'] as bool? ??
          false,
      autoShipManufacturing: json['autoShipManufacturing'] as bool? ??
          json['auto_ship_manufacturing'] as bool? ??
          false,
      autoSellMachinesOwned: json['autoSellMachinesOwned'] as int? ??
          json['auto_sell_machines_owned'] as int? ??
          0,
      autoSellEnabled: json['autoSellEnabled'] as bool? ??
          json['auto_sell_enabled'] as bool? ??
          false,
      autoSellThroughputLevel: json['autoSellThroughputLevel'] as int? ??
          json['auto_sell_throughput_level'] as int? ??
          1,
      autoSellWhitelistedProductIds:
          (json['autoSellWhitelistedProductIds'] as List<dynamic>? ??
                  json['auto_sell_whitelisted_product_ids'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {},
      autoSellBatchDispatch: json['autoSellBatchDispatch'] as bool? ??
          json['auto_sell_batch_dispatch'] as bool? ??
          true,
      autoSellFulfillContracts: json['autoSellFulfillContracts'] as bool? ??
          json['auto_sell_fulfill_contracts'] as bool? ??
          true,
      autoSellMinReserve: json['autoSellMinReserve'] as int? ??
          json['auto_sell_min_reserve'] as int? ??
          0,
      autoSellRecentLog: (json['autoSellRecentLog'] as List<dynamic>? ??
              json['auto_sell_recent_log'] as List<dynamic>?)
          ?.map((e) => AutoSellLogEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
          const [],
      factoryTier: json['factoryTier'] as int? ??
          json['factory_tier'] as int? ??
          1,
      fleetTier: json['fleetTier'] as int? ??
          json['fleet_tier'] as int? ??
          1,
      clientReputation:
          (json['clientReputation'] as Map<String, dynamic>?)?.map(
                (k, v) => MapEntry(k, (v as num).toInt()),
              ) ??
              const {},
      corporateContracts: const [],
      milestonePoints: json['milestonePoints'] as int? ??
          json['milestone_points'] as int? ??
          0,
      totalMilestonePointsEarned: json['totalMilestonePointsEarned'] as int? ??
          json['total_milestone_points_earned'] as int? ??
          0,
      completedMilestones:
          (json['completedMilestones'] as List<dynamic>? ??
                  json['completed_milestones'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toSet() ??
          const {},
      highestPhaseCompleted: json['highestPhaseCompleted'] as int? ??
          json['highest_phase_completed'] as int? ??
          0,
      upgradeLevels:
          (json['upgradeLevels'] as Map<String, dynamic>? ??
                  json['upgrade_levels'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toInt())) ??
          const {},
      industryMasteryXp:
          (json['industryMasteryXp'] as Map<String, dynamic>? ??
                  json['industry_mastery_xp'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toInt())) ??
          const {},
      claimedMasteryMpLevels:
          (json['claimedMasteryMpLevels'] as Map<String, dynamic>? ??
                  json['claimed_mastery_mp_levels'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, (v as num).toInt())) ??
          const {},
      prestigeCount: json['prestigeCount'] as int? ??
          json['prestige_count'] as int? ??
          0,
      goldenShares: json['goldenShares'] as int? ??
          json['golden_shares'] as int? ??
          0,
      lifetimeGoldenShares: json['lifetimeGoldenShares'] as int? ??
          json['lifetime_golden_shares'] as int? ??
          0,
      lifetimeRevenue:
          (json['lifetimeRevenue'] as num?)?.toDouble() ??
              (json['lifetime_revenue'] as num?)?.toDouble() ??
              0.0,
      lifetimeUnitsShipped: json['lifetimeUnitsShipped'] as int? ??
          json['lifetime_units_shipped'] as int? ??
          0,
      unlockedPrestigePerks:
          (json['unlockedPrestigePerks'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toSet() ??
              const {},
      redeemedCodes: (json['redeemedCodes'] as List<dynamic>? ??
              json['redeemed_codes'] as List<dynamic>?)
          ?.map((e) => e.toString().trim().toUpperCase())
          .toSet() ??
          const {},
      lifetimeShippedProducts: (json['lifetimeShippedProducts'] as Map<String, dynamic>? ??
              json['lifetime_shipped_products'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          const {},
    );
  }
}


