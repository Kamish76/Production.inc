import 'dart:convert';

// Production.INC Game Models

// Material that can be bought
class Material {
  final String id;
  final String name;
  final String description;
  final double buyPrice;
  final String emoji;

  const Material({
    required this.id,
    required this.name,
    required this.description,
    required this.buyPrice,
    required this.emoji,
  });
}

// Product tier levels for categorization
enum ProductLevel {
  material, // Base materials that can be bought
  basicParts, // Basic components made from materials
  intermediate, // Intermediate parts made from basic parts
  complex, // Complex items made from intermediate parts
  retail, // Final products for selling only
}

// Industry branch specialization for production lines (Phase 3)
enum IndustryBranch {
  consumerTech, // Phones, cameras, speakers, foundation electronics
  robotics,     // Automation, mechatronics, drones, robotic arms
  cleanEnergy,  // Solar, power storage, renewable generators
}

extension IndustryBranchExtension on IndustryBranch {
  String get displayName {
    switch (this) {
      case IndustryBranch.consumerTech:
        return 'Consumer Tech';
      case IndustryBranch.robotics:
        return 'Robotics & Automation';
      case IndustryBranch.cleanEnergy:
        return 'Renewable Energy';
    }
  }

  String get shortName {
    switch (this) {
      case IndustryBranch.consumerTech:
        return 'Consumer';
      case IndustryBranch.robotics:
        return 'Robotics';
      case IndustryBranch.cleanEnergy:
        return 'Clean Energy';
    }
  }

  String get emoji {
    switch (this) {
      case IndustryBranch.consumerTech:
        return '📱';
      case IndustryBranch.robotics:
        return '🤖';
      case IndustryBranch.cleanEnergy:
        return '⚡';
    }
  }
}

// Product that can be produced and sold
class Product {
  final String id;
  final String name;
  final String description;
  final double sellPrice;
  final String emoji;
  final Map<String, int> requiredMaterials; // materialId -> quantity needed
  final double productionTimeSeconds;
  final double
  baseShippingTimeSeconds; // Base shipping time (was shippingTimeSeconds)
  final double
  shippingScalingFactor; // Per-item scaling factor (fixed at 0.9 for now)
  final ProductLevel levelId; // What tier/level this product belongs to
  final IndustryBranch industryBranch; // Phase 3: industry branch categorization
  final bool isPrototype; // Phase 5: Prestige Prototype blueprint
  final bool isProjectPart; // Non-retail Project Assembly part for Macro Phases

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.sellPrice,
    required this.emoji,
    required this.requiredMaterials,
    required this.productionTimeSeconds,
    required this.baseShippingTimeSeconds,
    required this.levelId,
    this.shippingScalingFactor = 0.9, // Fixed scaling factor
    this.industryBranch = IndustryBranch.consumerTech,
    this.isPrototype = false,
    this.isProjectPart = false,
  });

  // Calculate total shipping time for a given quantity
  double calculateShippingTime(int quantity) {
    return baseShippingTimeSeconds + (quantity * shippingScalingFactor);
  }
}

// Machine for automation (future feature)
class Machine {
  final String id;
  final String name;
  final String description;
  final Map<String, int>
  requiredMaterials; // materialId -> quantity needed to craft
  final String emoji;
  final MachineType type;

  const Machine({
    required this.id,
    required this.name,
    required this.description,
    required this.requiredMaterials,
    required this.emoji,
    required this.type,
  });
}

enum MachineType {
  materialBuyer, // Auto-buys materials
  producer, // Auto-produces items
  seller, // Auto-sells products
}

// Shipping system models
class ShippingItem {
  final String productId;
  final int quantity;

  const ShippingItem({required this.productId, required this.quantity});
}

// Represents a shipping order in progress
class ShippingOrder {
  final String id;
  final List<ShippingItem> items;
  final DateTime startTime;
  final double totalShippingTime;
  final double totalRevenue;
  final String? contractId; // Links to CorporateContract.id for B2B shipments (null for regular sells)

  const ShippingOrder({
    required this.id,
    required this.items,
    required this.startTime,
    required this.totalShippingTime,
    required this.totalRevenue,
    this.contractId,
  });

  ShippingOrder copyWith({
    String? id,
    List<ShippingItem>? items,
    DateTime? startTime,
    double? totalShippingTime,
    double? totalRevenue,
    String? contractId,
  }) {
    return ShippingOrder(
      id: id ?? this.id,
      items: items ?? this.items,
      startTime: startTime ?? this.startTime,
      totalShippingTime: totalShippingTime ?? this.totalShippingTime,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      contractId: contractId ?? this.contractId,
    );
  }

  // Helper method to calculate shipping time using new formula
  static double calculateTotalShippingTime(
    List<ShippingItem> items,
    List<Product> products,
  ) {
    double totalTime = 0.0;

    for (final item in items) {
      final product = products.firstWhere((p) => p.id == item.productId);
      totalTime += product.calculateShippingTime(item.quantity);
    }

    return totalTime;
  }

  bool get isCompleted {
    final now = DateTime.now();
    final elapsed = now.difference(startTime).inMilliseconds / 1000.0;
    return elapsed >= totalShippingTime;
  }

  double get progress {
    final now = DateTime.now();
    final elapsed = now.difference(startTime).inMilliseconds / 1000.0;
    return (elapsed / totalShippingTime).clamp(0.0, 1.0);
  }

  double get remainingTime {
    final now = DateTime.now();
    final elapsed = now.difference(startTime).inMilliseconds / 1000.0;
    return (totalShippingTime - elapsed).clamp(0.0, totalShippingTime);
  }
}

// Represents a completed shipping order for history
class ShippingHistory {
  final String id;
  final List<ShippingItem> items;
  final DateTime completedTime;
  final double totalRevenue;

  const ShippingHistory({
    required this.id,
    required this.items,
    required this.completedTime,
    required this.totalRevenue,
  });
}

// Factory Tier model for factory expansion and licensing progression
class FactoryTier {
  final int tierNumber;
  final String name;
  final String description;
  final String emoji;
  final double upgradeCost;
  final Map<String, int> requiredShippedProducts; // productId -> count required
  final int autoBuyCapacityLimit;
  final int machineLimit;
  final int throughputLimit;
  final List<String> perkHighlights;
  final Set<ProductLevel> allowedProductLevels;
  final int baseContractSlots;
  final int contractRefillSeconds;
  final int? phaseGateNumber;

  const FactoryTier({
    required this.tierNumber,
    required this.name,
    required this.description,
    required this.emoji,
    required this.upgradeCost,
    this.requiredShippedProducts = const {},
    required this.autoBuyCapacityLimit,
    required this.machineLimit,
    this.throughputLimit = 5,
    required this.perkHighlights,
    required this.allowedProductLevels,
    this.baseContractSlots = 0,
    this.contractRefillSeconds = 180,
    this.phaseGateNumber,
  });
}

// Phase 2: Corporate Client definition
class CorporateClient {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final String emoji;
  final int primaryColorHex;
  final List<String> discountMaterialIds;
  final List<String> demandedProductIds;

  const CorporateClient({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.emoji,
    required this.primaryColorHex,
    required this.discountMaterialIds,
    required this.demandedProductIds,
  });
}

/// Defines the category of a B2B corporate contract.
enum ContractType {
  /// Premium finished goods, small quantities, single-product orders.
  retail,
  /// Bulk intermediate parts, large quantities, multi-product orders.
  manufacturing,
}

// Status of a corporate contract
enum ContractStatus {
  available, // Offered to player, countdown to accept/fulfill
  active,    // Player accepted (kept for backward compatibility)
  shipping,  // Items locked, fleet slot consumed, shipping timer active
  completed, // Fulfilled and rewards claimed
  expired,   // Time ran out
}

// Corporate contract model
class CorporateContract {
  final String id;
  final String clientId;
  final String title;
  final String description;
  final ContractType contractType;
  final Map<String, int> requiredProducts; // productId -> quantity required
  final double cashReward;
  final int repReward;
  final DateTime expiresAt;
  final ContractStatus status;
  final DateTime createdAt;
  final String? shippingOrderId; // Links to ShippingOrder.id when in shipping status
  final DateTime? completedAt; // Timestamp when delivery finished and contract was fulfilled

  const CorporateContract({
    required this.id,
    required this.clientId,
    required this.title,
    required this.description,
    required this.contractType,
    required this.requiredProducts,
    required this.cashReward,
    required this.repReward,
    required this.expiresAt,
    this.status = ContractStatus.available,
    required this.createdAt,
    this.shippingOrderId,
    this.completedAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isCompleted => status == ContractStatus.completed;

  Duration get remainingDuration {
    final diff = expiresAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Whether this contract is currently in the shipping pipeline.
  bool get isShipping => status == ContractStatus.shipping;

  /// Total number of units required across all products.
  int get totalRequiredUnits =>
      requiredProducts.values.fold(0, (a, b) => a + b);

  /// Whether all required products are available in the given inventory.
  bool canFulfill(Map<String, int> inventory) {
    for (final entry in requiredProducts.entries) {
      if ((inventory[entry.key] ?? 0) < entry.value) return false;
    }
    return true;
  }

  CorporateContract copyWith({
    String? id,
    String? clientId,
    String? title,
    String? description,
    ContractType? contractType,
    Map<String, int>? requiredProducts,
    double? cashReward,
    int? repReward,
    DateTime? expiresAt,
    ContractStatus? status,
    DateTime? createdAt,
    String? shippingOrderId,
    DateTime? completedAt,
  }) {
    return CorporateContract(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      title: title ?? this.title,
      description: description ?? this.description,
      contractType: contractType ?? this.contractType,
      requiredProducts: requiredProducts ?? this.requiredProducts,
      cashReward: cashReward ?? this.cashReward,
      repReward: repReward ?? this.repReward,
      expiresAt: expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      shippingOrderId: shippingOrderId ?? this.shippingOrderId,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client_id': clientId,
      'title': title,
      'description': description,
      'contract_type': contractType.name,
      'required_products': jsonEncode(requiredProducts),
      'cash_reward': cashReward,
      'rep_reward': repReward,
      'expires_at': expiresAt.millisecondsSinceEpoch,
      'status': status.name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'shipping_order_id': shippingOrderId,
      'completed_at': completedAt?.millisecondsSinceEpoch,
    };
  }

  factory CorporateContract.fromMap(Map<String, dynamic> map) {
    ContractStatus parseStatus(String? name) {
      for (final s in ContractStatus.values) {
        if (s.name == name) return s;
      }
      return ContractStatus.available;
    }

    // Auto-migration: if old format (target_product_id) detected, convert to new format
    final Map<String, int> requiredProducts;
    if (map.containsKey('required_products') && map['required_products'] != null) {
      requiredProducts = Map<String, int>.from(
        jsonDecode(map['required_products'] as String) as Map,
      );
    } else {
      // Legacy migration: convert single targetProductId + requiredQuantity
      requiredProducts = {
        map['target_product_id'] as String: map['required_quantity'] as int,
      };
    }

    // Auto-migration: default old contracts to retail type
    final ContractType contractType;
    if (map.containsKey('contract_type') && map['contract_type'] != null) {
      contractType = ContractType.values.byName(map['contract_type'] as String);
    } else {
      contractType = ContractType.retail;
    }

    return CorporateContract(
      id: map['id'] as String,
      clientId: map['client_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      contractType: contractType,
      requiredProducts: requiredProducts,
      cashReward: (map['cash_reward'] as num).toDouble(),
      repReward: map['rep_reward'] as int,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(map['expires_at'] as int),
      status: parseStatus(map['status'] as String?),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      ),
      shippingOrderId: map['shipping_order_id'] as String?,
      completedAt: map['completed_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completed_at'] as int)
          : null,
    );
  }
}

// Logistics Fleet Tier model for Phase 2 dynamic shipping
class LogisticsFleetTier {
  final int tierNumber;
  final String name;
  final String description;
  final String emoji;
  final double upgradeCost;
  final double speedMultiplier; // e.g. 1.0, 1.25, 1.6, 2.5
  final int maxSimultaneousShipments; // e.g. 2, 4, 7, 12
  final int maxPayloadUnits; // e.g. 20, 60, 200, 600 (Phase 10)
  final int maxProductVarieties; // e.g. 2, 4, 7, 12 (Phase 10)
  final int maxUnitsPerType; // e.g. 10, 20, 50, 100 (Phase 10)
  final List<String> perkHighlights;

  const LogisticsFleetTier({
    required this.tierNumber,
    required this.name,
    required this.description,
    required this.emoji,
    required this.upgradeCost,
    required this.speedMultiplier,
    required this.maxSimultaneousShipments,
    required this.maxPayloadUnits,
    required this.maxProductVarieties,
    required this.maxUnitsPerType,
    required this.perkHighlights,
  });
}

// Milestone Upgrade Tree & HUB Progression Models
enum UpgradeBranch {
  oemParts,
  coreFactory,
  retailBrand,
}

extension UpgradeBranchExtension on UpgradeBranch {
  String get displayName {
    switch (this) {
      case UpgradeBranch.oemParts:
        return 'OEM Parts';
      case UpgradeBranch.coreFactory:
        return 'Core Factory';
      case UpgradeBranch.retailBrand:
        return 'Retail Brand';
    }
  }

  String get subtitle {
    switch (this) {
      case UpgradeBranch.oemParts:
        return 'High-Volume Parts & B2B Manufacturing';
      case UpgradeBranch.coreFactory:
        return 'Machine Caps, Contracts & Synergy';
      case UpgradeBranch.retailBrand:
        return 'Flagship Margins & Express Assembly';
    }
  }

  String get emoji {
    switch (this) {
      case UpgradeBranch.oemParts:
        return '⚙️';
      case UpgradeBranch.coreFactory:
        return '🏭';
      case UpgradeBranch.retailBrand:
        return '🛍️';
    }
  }
}

class HubMilestone {
  final String id;
  final int tierNumber;
  final String title;
  final String description;
  final Map<String, int> requiredItems; // productId -> quantity to deliver
  final double cashCost;
  final int mpReward;
  final String unlockSummary;

  const HubMilestone({
    required this.id,
    required this.tierNumber,
    required this.title,
    required this.description,
    required this.requiredItems,
    this.cashCost = 0.0,
    this.mpReward = 1,
    required this.unlockSummary,
  });
}

class ProjectPhase {
  final int phaseNumber;
  final int targetTierNumber;
  final String title;
  final String description;
  final Map<String, int> requiredProjectParts; // projectPartId -> quantity
  final double cashCost;
  final int mpReward;

  const ProjectPhase({
    required this.phaseNumber,
    required this.targetTierNumber,
    required this.title,
    required this.description,
    required this.requiredProjectParts,
    required this.cashCost,
    this.mpReward = 3,
  });
}

class UpgradeNode {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final UpgradeBranch branch;
  final int maxLevel;
  final List<int> mpCostPerLevel;
  final int requiredTier;
  final List<String> prerequisiteIds;
  final List<double> effectValues;
  final List<String> levelDescriptions;

  const UpgradeNode({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.branch,
    required this.maxLevel,
    required this.mpCostPerLevel,
    this.requiredTier = 1,
    this.prerequisiteIds = const [],
    required this.effectValues,
    this.levelDescriptions = const [],
  });

  int? getCostForNextLevel(int currentLevel) {
    if (currentLevel >= maxLevel || currentLevel < 0) return null;
    if (currentLevel >= mpCostPerLevel.length) return null;
    return mpCostPerLevel[currentLevel];
  }

  double getEffectAtLevel(int level) {
    if (level <= 0) return 0.0;
    final idx = (level - 1).clamp(0, effectValues.length - 1);
    return effectValues[idx];
  }
}

// Phase 5: Prestige / Initial Public Offering (IPO) Models
class PrestigePerk {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final int goldenShareCost;
  final List<String> perkHighlights;

  const PrestigePerk({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.goldenShareCost,
    required this.perkHighlights,
  });
}

