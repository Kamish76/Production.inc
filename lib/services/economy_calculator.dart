/// Deterministic Per-Tier Economy Progression Analysis Suite.
///
/// Pure Dart analytical calculator coupled directly to live [GameData],
/// [GameConstants], [GameState], [ProductUnlockService], and [prestige_helper].
/// Models Minimum (speedrun), Maximum (casual), and Completionist (100% per-tier)
/// progression across Factory Tiers 1–5 and Phase 4 Endgame, incorporating:
/// - Recursive Bill-of-Materials (cost, raw unit count, full chain craft time)
/// - Auto-Build & Auto-Sell batch throughput upgrades (`1000 * 1.15^(L-1)`)
/// - Auto-Buy raw material supply ceiling (`5 buys/machine/5s`)
/// - Auto-Sell storefront dispatch ceiling & idle contribution
/// - Fleet logistics capacity & consolidated transit time
/// - Industry Mastery XP, level bonuses (+8% B2B, -1.5% mat cost, extra MP)
/// - MP-budgeted Tech Tree upgrades & B2B corporate contracts
/// - Optional Prestige / IPO overlays
library;

import 'dart:math' as math;

import '../constants/game_constants.dart';
import '../models/game_data.dart';
import '../models/game_models.dart';
import '../models/game_state.dart';
import 'prestige_helper.dart';
import 'product_unlock_service.dart';

/// Player progression archetype evaluated for each tier.
enum PlayerProfile {
  /// Optimal product selection, 100% active dispatch, positive-ROI machines &
  /// throughput upgrades, optimal B2B & Tech Tree; advances immediately at gates.
  minimum,

  /// Relaxed / casual play (~30% active duty cycle, supplemented by Auto-Sell
  /// once unlocked), median/lower-quartile product choice, delayed upgrades.
  maximum,

  /// 100% per-tier before advancing: full tier machineLimit, maxed Auto-Build
  /// & Auto-Sell throughput upgrades up to tier limit, matching Fleet Tier,
  /// all 3 Hub Milestones, all tier-unlocked Tech Tree nodes (within earned MP),
  /// crafting every unlocked item, and the tier's Project Phase.
  completionist,
}

/// Configuration for a full-game economy analysis run.
class EconomyRunConfig {
  final String label;
  final int goldenShares;
  final Set<String> unlockedPrestigePerks;
  final double minActiveDutyCycle;
  final double maxActiveDutyCycle;
  final double completionistDutyCycle;

  const EconomyRunConfig({
    this.label = 'Run 1 (Fresh Start)',
    this.goldenShares = 0,
    this.unlockedPrestigePerks = const {},
    this.minActiveDutyCycle = 1.0,
    this.maxActiveDutyCycle = 0.30,
    this.completionistDutyCycle = 0.75,
  });
}

/// Recursive Bill-of-Materials & throughput metrics for a single product.
class ProductEconomyMetrics {
  final String productId;
  final String productName;
  final ProductLevel level;
  final double sellPrice;
  final double rawMaterialCost;
  final int rawMaterialUnitCount;
  final double netProfit;
  final double profitMarginPercent;
  final double directCraftTimeSeconds;
  final double fullChainCraftTimeSeconds;
  final double rawProfitPerSec;
  final double effectiveProfitPerSec;
  final double craftProfitPerSec;
  final double shippingProfitPerSec;
  final double autoBuyProfitCeilingPerSec;
  final double autoSellProfitCeilingPerSec;

  const ProductEconomyMetrics({
    required this.productId,
    required this.productName,
    required this.level,
    required this.sellPrice,
    required this.rawMaterialCost,
    required this.rawMaterialUnitCount,
    required this.netProfit,
    required this.profitMarginPercent,
    required this.directCraftTimeSeconds,
    required this.fullChainCraftTimeSeconds,
    required this.rawProfitPerSec,
    required this.effectiveProfitPerSec,
    required this.craftProfitPerSec,
    required this.shippingProfitPerSec,
    required this.autoBuyProfitCeilingPerSec,
    required this.autoSellProfitCeilingPerSec,
  });
}

/// Detailed progression estimate for a single [PlayerProfile] within a tier.
class ProfileTierEstimate {
  final PlayerProfile profile;
  final double totalCashNeeded;
  final double mandatoryCashNeeded;
  final double optionalCashSpent;
  final double throughputUpgradeCostSpent;
  final double partAssemblySeconds;
  final double craftingCashflowPerSec;
  final double b2bCashflowPerSec;
  final double totalCashflowPerSec;
  final double durationSeconds;
  final double cumulativeSeconds;
  final String bottleneck;
  final String chosenProductId;
  final int totalMachinesOwned;
  final int throughputLevelReached;
  final int fleetTierUsed;
  final int masteryLevelReached;
  final double estimatedExitNetWorth;
  final double estimatedCumulativeRevenue;
  final int projectedCurrentIpoShares;

  const ProfileTierEstimate({
    required this.profile,
    required this.totalCashNeeded,
    required this.mandatoryCashNeeded,
    required this.optionalCashSpent,
    required this.throughputUpgradeCostSpent,
    required this.partAssemblySeconds,
    required this.craftingCashflowPerSec,
    required this.b2bCashflowPerSec,
    required this.totalCashflowPerSec,
    required this.durationSeconds,
    required this.cumulativeSeconds,
    required this.bottleneck,
    required this.chosenProductId,
    required this.totalMachinesOwned,
    required this.throughputLevelReached,
    required this.fleetTierUsed,
    required this.masteryLevelReached,
    required this.estimatedExitNetWorth,
    required this.estimatedCumulativeRevenue,
    required this.projectedCurrentIpoShares,
  });
}

/// Aggregated analysis for a single Factory Tier transition.
class TierAnalysisResult {
  final int tierNumber;
  final String tierName;
  final String stageLabel;
  final int unlockedSellableCount;
  final List<ProductEconomyMetrics> topProducts;
  final ProfileTierEstimate minimum;
  final ProfileTierEstimate maximum;
  final ProfileTierEstimate completionist;

  const TierAnalysisResult({
    required this.tierNumber,
    required this.tierName,
    required this.stageLabel,
    required this.unlockedSellableCount,
    required this.topProducts,
    required this.minimum,
    required this.maximum,
    required this.completionist,
  });
}

/// Automated economy balance anomaly detected during analysis.
class EconomyAnomaly {
  final String severity; // CRITICAL, WARNING, INFO
  final String category;
  final String message;

  const EconomyAnomaly({
    required this.severity,
    required this.category,
    required this.message,
  });
}

/// Complete gameplay-loop analysis report for a given [EconomyRunConfig].
class EconomyAnalysisReport {
  final EconomyRunConfig config;
  final List<TierAnalysisResult> tiers;
  final List<EconomyAnomaly> anomalies;

  const EconomyAnalysisReport({
    required this.config,
    required this.tiers,
    required this.anomalies,
  });

  /// Formats the full analysis report as clean Markdown tables.
  String formatMarkdown() {
    final buf = StringBuffer();
    buf.writeln('## Economy Progression Analysis — ${config.label}');
    if (config.goldenShares > 0 || config.unlockedPrestigePerks.isNotEmpty) {
      buf.writeln(
        '- **Prestige Overlay:** ${config.goldenShares} Golden Shares, '
        'Perks: ${config.unlockedPrestigePerks.isEmpty ? "none" : config.unlockedPrestigePerks.join(", ")}',
      );
    }
    buf.writeln();

    // 1. Per-Tier Duration Summary Table
    buf.writeln('### 1. Per-Tier Progression Time (Min / Max / Completionist)');
    buf.writeln(
      '| Stage | Items | Min (Speedrun) | Max (Casual) | Completionist (100%) | Top Product (\$/s) | Bottleneck (Min / Comp) |',
    );
    buf.writeln('| :--- | :---: | :---: | :---: | :---: | :--- | :--- |');
    for (final t in tiers) {
      final top = t.topProducts.isNotEmpty ? t.topProducts.first : null;
      final topStr = top != null
          ? '${top.productName} (\$${top.effectiveProfitPerSec.toStringAsFixed(1)}/s)'
          : 'N/A';
      buf.writeln(
        '| ${t.stageLabel} | ${t.unlockedSellableCount} '
        '| ${_fmtDuration(t.minimum.durationSeconds)} '
        '| ${_fmtDuration(t.maximum.durationSeconds)} '
        '| ${_fmtDuration(t.completionist.durationSeconds)} '
        '| $topStr | ${t.minimum.bottleneck} / ${t.completionist.bottleneck} |',
      );
    }
    final last = tiers.last;
    buf.writeln(
      '| **Cumulative Total** | — '
      '| **${_fmtDuration(last.minimum.cumulativeSeconds)}** '
      '| **${_fmtDuration(last.maximum.cumulativeSeconds)}** '
      '| **${_fmtDuration(last.completionist.cumulativeSeconds)}** '
      '| — | — |',
    );
    buf.writeln();

    // 2. Cashflow, Throughput Sinks, Mastery & Exit Valuation Table
    buf.writeln('### 2. Cash Sinks, Cashflow, Mastery & Prestige Exit Snapshot');
    buf.writeln(
      '| Stage | Min Cash Req | Comp Cash Req (Throughput Sink) | Min \$/s (Craft + B2B) | Comp \$/s (Craft + B2B) | Mastery Lv (Min / Comp) | Exit Rev (Min / Comp) | Current IPO Shares |',
    );
    buf.writeln('| :--- | ---: | ---: | ---: | ---: | :---: | ---: | :---: |');
    for (final t in tiers) {
      final m = t.minimum;
      final c = t.completionist;
      buf.writeln(
        '| ${t.stageLabel} '
        '| ${_fmtMoney(m.totalCashNeeded)} '
        '| ${_fmtMoney(c.totalCashNeeded)} (${_fmtMoney(c.throughputUpgradeCostSpent)}) '
        '| \$${m.totalCashflowPerSec.toStringAsFixed(1)} (\$${m.craftingCashflowPerSec.toStringAsFixed(1)} + \$${m.b2bCashflowPerSec.toStringAsFixed(1)}) '
        '| \$${c.totalCashflowPerSec.toStringAsFixed(1)} (\$${c.craftingCashflowPerSec.toStringAsFixed(1)} + \$${c.b2bCashflowPerSec.toStringAsFixed(1)}) '
        '| Lv ${m.masteryLevelReached} / Lv ${c.masteryLevelReached} '
        '| ${_fmtMoney(m.estimatedCumulativeRevenue)} / ${_fmtMoney(c.estimatedCumulativeRevenue)} '
        '| ${m.projectedCurrentIpoShares} / ${c.projectedCurrentIpoShares} |',
      );
    }
    buf.writeln();

    // 3. Top Products Per Tier
    buf.writeln('### 3. Top 3 Products per Tier (Effective \$/sec under Min Profile)');
    for (final t in tiers) {
      final items = t.topProducts
          .map(
            (p) =>
                '${p.productName} (sell ${_fmtMoney(p.sellPrice)}, BOM ${_fmtMoney(p.rawMaterialCost)} / ${p.rawMaterialUnitCount} mats, '
                'chain ${p.fullChainCraftTimeSeconds.toStringAsFixed(0)}s, '
                '\$${p.effectiveProfitPerSec.toStringAsFixed(2)}/s)',
          )
          .join(' • ');
      buf.writeln('- **${t.stageLabel}:** $items');
    }
    buf.writeln();

    // 4. Detected Economy Anomalies
    buf.writeln('### 4. Detected Economy Anomalies (${anomalies.length})');
    if (anomalies.isEmpty) {
      buf.writeln('- None detected.');
    } else {
      for (final a in anomalies) {
        buf.writeln('- **[${a.severity}] ${a.category}:** ${a.message}');
      }
    }

    return buf.toString();
  }

  static String _fmtDuration(double seconds) {
    if (seconds < 60) return '${seconds.toStringAsFixed(0)}s';
    final mins = seconds / 60.0;
    if (mins < 60) return '${mins.toStringAsFixed(1)}m';
    final hrs = mins / 60.0;
    return '${hrs.toStringAsFixed(2)}h';
  }

  static String _fmtMoney(double amount) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(2)}M';
    }
    if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}k';
    }
    return '\$${amount.toStringAsFixed(0)}';
  }
}

/// Pure-Dart analytical engine for Production.INC economy progression.
class EconomyCalculator {
  /// Exact cumulative cost to upgrade a single throughput line from [fromLevel]
  /// to [toLevel] using `1000 * 1.15^(level - 1)`.
  static double throughputUpgradeTotalCost(int fromLevel, int toLevel) {
    if (toLevel <= fromLevel) return 0.0;
    double total = 0.0;
    for (int lvl = fromLevel; lvl < toLevel; lvl++) {
      total += 1000.0 * math.pow(1.15, lvl - 1).toDouble();
    }
    return total;
  }

  /// Recursively computes leaf raw material cost, total leaf material unit count,
  /// and full sequential chain craft time for [productId].
  static ({double rawMaterialCost, int rawMaterialUnits, double chainCraftTime})
      computeRecursiveBom(
    String productId, {
    Set<String>? visited,
  }) {
    final seen = visited ?? <String>{};
    if (seen.contains(productId)) {
      return (rawMaterialCost: 0.0, rawMaterialUnits: 0, chainCraftTime: 0.0);
    }

    final product = GameData.getProduct(productId);
    if (product == null) {
      final mat = GameData.getMaterial(productId);
      return (
        rawMaterialCost: mat?.buyPrice ?? 0.0,
        rawMaterialUnits: mat != null ? 1 : 0,
        chainCraftTime: 0.0,
      );
    }

    final nextSeen = {...seen, productId};
    double matCost = 0.0;
    int matUnits = 0;
    double craftTime = product.productionTimeSeconds;

    for (final entry in product.requiredMaterials.entries) {
      final reqId = entry.key;
      final qty = entry.value;
      final rawMat = GameData.getMaterial(reqId);
      if (rawMat != null) {
        matCost += rawMat.buyPrice * qty;
        matUnits += qty;
      } else {
        final sub = computeRecursiveBom(reqId, visited: nextSeen);
        matCost += sub.rawMaterialCost * qty;
        matUnits += sub.rawMaterialUnits * qty;
        craftTime += sub.chainCraftTime * qty;
      }
    }

    return (
      rawMaterialCost: matCost,
      rawMaterialUnits: matUnits,
      chainCraftTime: craftTime,
    );
  }

  /// Returns all sellable (non-project-part) products unlocked at [factoryTier].
  static List<Product> getUnlockedSellableProducts(int factoryTier) {
    ProductUnlockService.clearCache();
    final syntheticState = GameState(
      factoryTier: factoryTier,
      materials: {for (final m in GameData.materials) m.id: 100},
      products: {for (final p in GameData.products) p.id: 100},
      autoBuildMachinesOwned: const {},
      autoBuildEnabled: const {},
      lastAutoBuildTick: const {},
      autoBuildProductCapacity: const {},
    );

    final unlocked = <Product>[];
    for (final product in GameData.products) {
      if (product.isProjectPart) continue;
      if (ProductUnlockService.isProductUnlocked(product.id, syntheticState)) {
        unlocked.add(product);
      }
    }
    ProductUnlockService.clearCache();
    return unlocked;
  }

  /// Evaluates a single product's effective profit/sec under [state], incorporating
  /// batch throughput, Auto-Buy material supply, Fleet shipping, and Auto-Sell ceilings.
  static ProductEconomyMetrics analyzeProduct(
    Product product, {
    required GameState state,
    required double effectiveCraftingBatchRate,
    required double autoBuyMaterialUnitsPerSec,
    required double manualBuyMaterialUnitsPerSec,
    required int autoSellMachines,
    required int autoSellThroughputLevel,
  }) {
    final bom = computeRecursiveBom(product.id);

    // Apply Industry Mastery raw material discount + OEM scrap recovery + JIT retail conservation
    final masteryLevel = state.getIndustryMasteryLevel(product.industryBranch);
    final masteryDiscount =
        (masteryLevel * IndustryMasteryConstants.materialDiscountPerLevel).clamp(0.0, 0.15);
    double effectiveMatCost = bom.rawMaterialCost * (1.0 - masteryDiscount);

    if ((product.levelId == ProductLevel.basicParts ||
            product.levelId == ProductLevel.intermediate) &&
        state.oemScrapRecoveryChance > 0) {
      effectiveMatCost *= (1.0 - state.oemScrapRecoveryChance * 0.5);
    }
    if (product.levelId == ProductLevel.retail &&
        state.retailIngredientSaveChance > 0) {
      effectiveMatCost *= (1.0 - state.retailIngredientSaveChance * 0.5);
    }

    final effectiveSellPrice = product.levelId == ProductLevel.retail
        ? product.sellPrice * state.retailSellMultiplier
        : product.sellPrice;

    final netProfit = effectiveSellPrice - effectiveMatCost;
    final marginPct = effectiveSellPrice > 0 ? (netProfit / effectiveSellPrice) * 100.0 : 0.0;

    double speedMult = state.globalBuildSpeedMultiplier * state.prestigeSpeedMultiplier;
    if (product.levelId == ProductLevel.retail) {
      speedMult *= state.retailSpeedMultiplier;
    }
    final adjustedChainTime = math.max(0.1, bom.chainCraftTime / math.max(0.1, speedMult));
    final craftUnitsPerSec = effectiveCraftingBatchRate / adjustedChainTime;
    final craftProfitPerSec = math.max(0.0, netProfit) * craftUnitsPerSec;

    // Auto-Buy + manual raw material supply ceiling (AutoBuyConstants: 5 buys/machine/5s = 1/s/machine)
    final totalMaterialSupplyPerSec =
        autoBuyMaterialUnitsPerSec + manualBuyMaterialUnitsPerSec;
    final supplyUnitsPerSec = bom.rawMaterialUnits > 0
        ? totalMaterialSupplyPerSec / bom.rawMaterialUnits
        : craftUnitsPerSec;
    final autoBuyProfitCeilingPerSec = math.max(0.0, netProfit) * supplyUnitsPerSec;

    // Fleet shipping throughput ceiling for single-product consolidated dispatch
    final fleet = GameData.getFleetTier(state.fleetTier);
    final batchSize = fleet.maxUnitsPerType;
    final transitTime = calculateConsolidatedTransitTime(
      items: {product.id: batchSize},
      effectiveSpeedMultiplier: state.logisticsSpeedMultiplier,
    );
    final shipUnitsPerSec = transitTime > 0
        ? (batchSize * state.maxSimultaneousShipments) / transitTime
        : craftUnitsPerSec;
    final shipProfitPerSec = math.max(0.0, netProfit) * shipUnitsPerSec;

    // Auto-Sell storefront dispatch ceiling (runs every 5s, capped by fleet payload)
    final autoSellBatchPerTick = math.min(
      autoSellMachines * autoSellThroughputLevel,
      fleet.maxPayloadUnits,
    );
    final autoSellUnitsPerSec = autoSellBatchPerTick / 5.0;
    final autoSellProfitCeilingPerSec = math.max(0.0, netProfit) * autoSellUnitsPerSec;

    final effectiveProfitPerSec = math.min(
      math.min(craftProfitPerSec, shipProfitPerSec),
      autoBuyProfitCeilingPerSec,
    );
    final rawProfitPerSec = bom.chainCraftTime > 0
        ? (product.sellPrice - bom.rawMaterialCost) / bom.chainCraftTime
        : 0.0;

    return ProductEconomyMetrics(
      productId: product.id,
      productName: product.name,
      level: product.levelId,
      sellPrice: product.sellPrice,
      rawMaterialCost: bom.rawMaterialCost,
      rawMaterialUnitCount: bom.rawMaterialUnits,
      netProfit: netProfit,
      profitMarginPercent: marginPct,
      directCraftTimeSeconds: product.productionTimeSeconds,
      fullChainCraftTimeSeconds: bom.chainCraftTime,
      rawProfitPerSec: rawProfitPerSec,
      effectiveProfitPerSec: effectiveProfitPerSec,
      craftProfitPerSec: craftProfitPerSec,
      shippingProfitPerSec: shipProfitPerSec,
      autoBuyProfitCeilingPerSec: autoBuyProfitCeilingPerSec,
      autoSellProfitCeilingPerSec: autoSellProfitCeilingPerSec,
    );
  }

  /// Runs a complete Tier 1–5 + Phase 4 Endgame analysis for [config].
  static EconomyAnalysisReport analyze([
    EconomyRunConfig config = const EconomyRunConfig(),
  ]) {
    final results = <TierAnalysisResult>[];
    final anomalies = <EconomyAnomaly>[];

    // Track cumulative state per profile across tiers
    final cumSeconds = <PlayerProfile, double>{
      for (final p in PlayerProfile.values) p: 0.0,
    };
    final cumRevenue = <PlayerProfile, double>{
      for (final p in PlayerProfile.values) p: 0.0,
    };
    final prevMachines = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 0,
    };
    final prevThroughput = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 1,
    };
    final prevFleet = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 1,
    };
    final cumMasteryXp = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 0,
    };

    final stageLabels = {
      1: 'T1 → T2',
      2: 'T2 → T3 (+ Phase 1)',
      3: 'T3 → T4 (+ Phase 2)',
      4: 'T4 → T5 (+ Phase 3)',
      5: 'T5 → Endgame (+ Phase 4)',
    };

    for (int tier = 1; tier <= 5; tier++) {
      final tierData = GameData.getFactoryTier(tier);
      final nextTierData = GameData.getNextFactoryTier(tier);
      final phaseForTier = tierData.phaseGateNumber != null
          ? GameData.getProjectPhase(tierData.phaseGateNumber!)
          : null;
      final unlockedSellable = getUnlockedSellableProducts(tier);

      final profileOutputs = <PlayerProfile, ({
        ProfileTierEstimate estimate,
        List<ProductEconomyMetrics> rankedProducts,
        int newMasteryXp,
      })>{};

      for (final profile in PlayerProfile.values) {
        final out = _evaluateProfileForTier(
          tier: tier,
          tierData: tierData,
          nextTierData: nextTierData,
          phase: phaseForTier,
          unlockedSellable: unlockedSellable,
          profile: profile,
          config: config,
          prevCumulativeSeconds: cumSeconds[profile]!,
          prevCumulativeRevenue: cumRevenue[profile]!,
          prevMachinesOwned: prevMachines[profile]!,
          prevThroughputLevel: prevThroughput[profile]!,
          prevFleetTier: prevFleet[profile]!,
          prevMasteryXp: cumMasteryXp[profile]!,
        );
        cumSeconds[profile] = out.estimate.cumulativeSeconds;
        cumRevenue[profile] = out.estimate.estimatedCumulativeRevenue;
        prevMachines[profile] = out.estimate.totalMachinesOwned;
        prevThroughput[profile] = out.estimate.throughputLevelReached;
        prevFleet[profile] = out.estimate.fleetTierUsed;
        cumMasteryXp[profile] = out.newMasteryXp;
        profileOutputs[profile] = out;
      }

      final minOut = profileOutputs[PlayerProfile.minimum]!;
      final maxOut = profileOutputs[PlayerProfile.maximum]!;
      final compOut = profileOutputs[PlayerProfile.completionist]!;

      // Flag severe Fleet Logistics or Auto-Buy supply bottlenecks on optimal profile
      if (minOut.rankedProducts.isNotEmpty) {
        final best = minOut.rankedProducts.first;
        if (best.shippingProfitPerSec < best.craftProfitPerSec * 0.5) {
          anomalies.add(
            EconomyAnomaly(
              severity: 'WARNING',
              category: 'Fleet Logistics Bottleneck (Tier $tier)',
              message:
                  '${best.productName} crafting (\$${best.craftProfitPerSec.toStringAsFixed(1)}/s) '
                  'outpaces Fleet T${minOut.estimate.fleetTierUsed} shipping '
                  '(\$${best.shippingProfitPerSec.toStringAsFixed(1)}/s) by >2x.',
            ),
          );
        }
        if (best.autoBuyProfitCeilingPerSec < best.craftProfitPerSec * 0.5) {
          anomalies.add(
            EconomyAnomaly(
              severity: 'WARNING',
              category: 'Auto-Buy Supply Bottleneck (Tier $tier)',
              message:
                  '${best.productName} crafting (\$${best.craftProfitPerSec.toStringAsFixed(1)}/s) '
                  'is starved by Auto-Buy material supply '
                  '(\$${best.autoBuyProfitCeilingPerSec.toStringAsFixed(1)}/s ceiling).',
            ),
          );
        }
      }

      results.add(
        TierAnalysisResult(
          tierNumber: tier,
          tierName: tierData.name,
          stageLabel: stageLabels[tier]!,
          unlockedSellableCount: unlockedSellable.length,
          topProducts: minOut.rankedProducts.take(3).toList(),
          minimum: minOut.estimate,
          maximum: maxOut.estimate,
          completionist: compOut.estimate,
        ),
      );
    }

    anomalies.addAll(_scanGlobalAnomalies(results));

    return EconomyAnalysisReport(
      config: config,
      tiers: results,
      anomalies: anomalies,
    );
  }

  static ({
    ProfileTierEstimate estimate,
    List<ProductEconomyMetrics> rankedProducts,
    int newMasteryXp,
  }) _evaluateProfileForTier({
    required int tier,
    required FactoryTier tierData,
    required FactoryTier? nextTierData,
    required ProjectPhase? phase,
    required List<Product> unlockedSellable,
    required PlayerProfile profile,
    required EconomyRunConfig config,
    required double prevCumulativeSeconds,
    required double prevCumulativeRevenue,
    required int prevMachinesOwned,
    required int prevThroughputLevel,
    required int prevFleetTier,
    required int prevMasteryXp,
  }) {
    final dutyCycle = switch (profile) {
      PlayerProfile.minimum => config.minActiveDutyCycle,
      PlayerProfile.maximum => config.maxActiveDutyCycle,
      PlayerProfile.completionist => config.completionistDutyCycle,
    };

    // Fleet Tier target
    final targetFleetTier = switch (profile) {
      PlayerProfile.minimum => tier.clamp(1, 4),
      PlayerProfile.maximum => math.max(1, (tier - 1).clamp(1, 4)),
      PlayerProfile.completionist => tier.clamp(1, 4),
    };

    // Mastery level entering this tier (used for MP budget + discounts + B2B bonuses)
    final entryMasteryMap = {
      for (final b in IndustryBranch.values) b.name: prevMasteryXp,
    };
    final entryMasteryState = GameState(
      factoryTier: tier,
      industryMasteryXp: entryMasteryMap,
      autoBuildMachinesOwned: const {},
      autoBuildEnabled: const {},
      lastAutoBuildTick: const {},
      autoBuildProductCapacity: const {},
    );
    final entryMasteryLevel =
        entryMasteryState.getIndustryMasteryLevel(IndustryBranch.consumerTech);
    final masteryMpBonus = IndustryMasteryConstants.mpAwardLevels
        .where((lvl) => entryMasteryLevel >= lvl)
        .length;

    // Tech Tree snapshot respecting real MP budget (milestones + phases + mastery MP)
    final upgrades = _buildUpgradeSnapshot(
      tier: tier,
      profile: profile,
      extraMasteryMp: masteryMpBonus,
    );

    final preState = GameState(
      factoryTier: tier,
      fleetTier: targetFleetTier,
      highestPhaseCompleted: math.max(0, tier - 2),
      upgradeLevels: upgrades,
      industryMasteryXp: entryMasteryMap,
      goldenShares: config.goldenShares,
      lifetimeGoldenShares: config.goldenShares,
      unlockedPrestigePerks: config.unlockedPrestigePerks,
      autoBuildMachinesOwned: const {},
      autoBuildEnabled: const {},
      lastAutoBuildTick: const {},
      autoBuildProductCapacity: const {},
    );

    // Effective machine & throughput caps from Factory Tier + Tech Tree
    final effectiveMachineCap = preState.effectiveMachineLimit;
    final effectiveThroughputCap = preState.effectiveThroughputLimit;

    // Target total machines owned by end of tier
    final targetMachines = switch (profile) {
      PlayerProfile.minimum => tier == 1 ? 0 : effectiveMachineCap,
      PlayerProfile.maximum => tier <= 2 ? 0 : math.min(effectiveMachineCap, tier * 3),
      PlayerProfile.completionist => effectiveMachineCap,
    };

    // Target batch throughput level by end of tier
    final targetThroughputLevel = switch (profile) {
      PlayerProfile.minimum => switch (tier) {
          1 => 1,
          2 => math.min(effectiveThroughputCap, 3),
          3 => math.min(effectiveThroughputCap, 6),
          4 => math.min(effectiveThroughputCap, 12),
          _ => math.min(effectiveThroughputCap, 20),
        },
      PlayerProfile.maximum => switch (tier) {
          1 => 1,
          2 => 1,
          3 => 2,
          4 => 4,
          _ => 6,
        },
      PlayerProfile.completionist => effectiveThroughputCap,
    };

    // Machine allocation split: ~25% Auto-Buy, ~10% Auto-Sell (T2+), ~65% Auto-Build
    final avgMachines = (prevMachinesOwned + targetMachines) / 2.0;
    final avgAutoBuyMachines = tier == 1 ? 0.0 : math.max(1.0, avgMachines * 0.25);
    final autoSellMachines = tier == 1 ? 0 : math.max(1, (targetMachines * 0.10).round());
    final avgAutoBuildMachines = math.max(0.0, avgMachines - avgAutoBuyMachines - autoSellMachines);

    // Ramped average batch throughput level during the tier
    final avgThroughput = (prevThroughputLevel + targetThroughputLevel) / 2.0;

    // Effective crafting batch rate:
    // 1 manual unit + automated lines scaled by ramped batch throughput
    final effectiveCraftingBatchRate =
        1.0 + (avgAutoBuildMachines * 0.35 * avgThroughput);

    // Auto-Buy supply rate: 5 buys/machine per 5s tick = 1.0 raw material/sec/machine
    final autoBuySupplyPerSec =
        avgAutoBuyMachines * (AutoBuyConstants.buysPerMachinePerTick / AutoBuyConstants.tickIntervalSeconds);
    // Manual clicking material purchases (active players click bulk buy freely)
    final manualBuySupplyPerSec = switch (profile) {
      PlayerProfile.minimum => 60.0,
      PlayerProfile.completionist => 45.0,
      PlayerProfile.maximum => 8.0,
    };

    // Rank all unlocked sellable products by effective profit/sec
    final ranked = unlockedSellable
        .map(
          (p) => analyzeProduct(
            p,
            state: preState,
            effectiveCraftingBatchRate: effectiveCraftingBatchRate,
            autoBuyMaterialUnitsPerSec: autoBuySupplyPerSec,
            manualBuyMaterialUnitsPerSec: manualBuySupplyPerSec,
            autoSellMachines: autoSellMachines,
            autoSellThroughputLevel: avgThroughput.round(),
          ),
        )
        .where((m) => m.netProfit > 0)
        .toList()
      ..sort((a, b) => b.effectiveProfitPerSec.compareTo(a.effectiveProfitPerSec));

    final ProductEconomyMetrics chosen;
    if (ranked.isEmpty) {
      chosen = analyzeProduct(
        GameData.products.first,
        state: preState,
        effectiveCraftingBatchRate: effectiveCraftingBatchRate,
        autoBuyMaterialUnitsPerSec: autoBuySupplyPerSec,
        manualBuyMaterialUnitsPerSec: manualBuySupplyPerSec,
        autoSellMachines: autoSellMachines,
        autoSellThroughputLevel: avgThroughput.round(),
      );
    } else if (profile == PlayerProfile.maximum && ranked.length >= 3) {
      final idx = ((ranked.length - 1) * 0.65).floor();
      chosen = ranked[idx];
    } else {
      chosen = ranked.first;
    }

    // 1. Mandatory cash requirements (Next Tier upgrade + Project Phase cash + part BOM)
    double mandatoryCash = 0.0;
    if (nextTierData != null) {
      mandatoryCash += nextTierData.upgradeCost;
    }
    double partAssemblySeconds = 0.0;
    if (phase != null) {
      mandatoryCash += phase.cashCost;
      for (final entry in phase.requiredProjectParts.entries) {
        final bom = computeRecursiveBom(entry.key);
        mandatoryCash += bom.rawMaterialCost * entry.value;
        partAssemblySeconds += bom.chainCraftTime * entry.value;
      }
    }
    if (nextTierData != null && nextTierData.requiredShippedProducts.isNotEmpty) {
      for (final entry in nextTierData.requiredShippedProducts.entries) {
        final bom = computeRecursiveBom(entry.key);
        partAssemblySeconds += bom.chainCraftTime * entry.value;
      }
    }

    // 2. Optional / profile cash spent (Fleet, Machines, Throughput Upgrades, Milestones)
    double optionalCash = 0.0;
    for (int f = prevFleetTier + 1; f <= targetFleetTier; f++) {
      optionalCash += GameData.getFleetTier(f).upgradeCost;
    }
    final newMachines = math.max(0, targetMachines - prevMachinesOwned);
    optionalCash += newMachines * AutoBuildConstants.machineCost;

    // Batch throughput upgrade cost:
    // - Min upgrades 1 primary product line
    // - Max upgrades 1 line slowly
    // - Completionist maxes all unlocked product lines (1 in T1, 4 in T2+) + Auto-Sell (T2+)
    final int throughputLinesUpgraded = switch (profile) {
      PlayerProfile.minimum => 1,
      PlayerProfile.maximum => 1,
      PlayerProfile.completionist => tier == 1 ? 1 : 5, // 4 product levels + Auto-Sell
    };
    final throughputCost =
        throughputUpgradeTotalCost(prevThroughputLevel, targetThroughputLevel) *
            throughputLinesUpgraded;
    optionalCash += throughputCost;

    if (profile == PlayerProfile.completionist) {
      final tierMilestones = GameData.getMilestonesForTier(tier);
      for (final m in tierMilestones) {
        optionalCash += m.cashCost;
        for (final entry in m.requiredItems.entries) {
          final bom = computeRecursiveBom(entry.key);
          optionalCash += bom.rawMaterialCost * entry.value;
          partAssemblySeconds += bom.chainCraftTime * entry.value;
        }
      }
      // Craft at least 1 unit of every unlocked product in the tier
      for (final p in unlockedSellable) {
        final bom = computeRecursiveBom(p.id);
        optionalCash += bom.rawMaterialCost;
        partAssemblySeconds += bom.chainCraftTime;
      }
    }

    final startingCash = config.unlockedPrestigePerks.contains(
      PrestigeConstants.perkAngelSeedCapital,
    )
        ? PrestigeConstants.angelSeedCapitalAmount
        : 100.0;
    final totalCashNeeded = math.max(
      0.0,
      mandatoryCash + optionalCash - (tier == 1 ? startingCash : 0.0),
    );

    // 3. Cashflow calculation:
    // Active sales + idle Auto-Sell contribution (Auto-Sell keeps moving inventory during idle time)
    final activeSalesCashflow = chosen.effectiveProfitPerSec * dutyCycle;
    final idleFraction = (1.0 - dutyCycle).clamp(0.0, 1.0);
    final idleAutoSellCashflow = autoSellMachines > 0
        ? math.min(chosen.effectiveProfitPerSec, chosen.autoSellProfitCeilingPerSec) *
            idleFraction *
            0.50
        : 0.0;
    final craftingCashflowPerSec = activeSalesCashflow + idleAutoSellCashflow;

    final b2b = _estimateB2bCashflowPerSec(
      tier: tier,
      state: preState,
      chosenProduct: chosen,
      profile: profile,
      dutyCycle: dutyCycle,
    );
    final totalCashflowPerSec = math.max(0.01, craftingCashflowPerSec + b2b.cashflowPerSec);

    final buildSpeed =
        preState.globalBuildSpeedMultiplier * preState.prestigeSpeedMultiplier;
    final adjustedPartAssemblySec = partAssemblySeconds /
        math.max(0.1, buildSpeed * effectiveCraftingBatchRate * dutyCycle);

    // Tier 1 low-capital bootstrap overhead ($100 start compounds before reaching steady state)
    final bootstrapSec = (tier == 1 && startingCash < 500.0) ? 120.0 / dutyCycle : 0.0;

    final cashAccumulationSec = totalCashNeeded / totalCashflowPerSec;
    final durationSeconds = cashAccumulationSec + adjustedPartAssemblySec + bootstrapSec;
    final cumulativeSeconds = prevCumulativeSeconds + durationSeconds;

    // Accumulate Industry Mastery XP earned during this tier
    final chainXp = (durationSeconds / 60.0) *
        IndustryMasteryConstants.xpPerMinuteOfChainTime *
        dutyCycle;
    final contractsCompleted = (b2b.contractsPerSec * durationSeconds).round();
    final contractXp = contractsCompleted * IndustryMasteryConstants.contractCompletionXp;
    final newMasteryXp = prevMasteryXp + chainXp.round() + contractXp;
    final exitMasteryState = preState.copyWith(
      industryMasteryXp: {
        for (final b in IndustryBranch.values) b.name: newMasteryXp,
      },
    );
    final exitMasteryLevel =
        exitMasteryState.getIndustryMasteryLevel(IndustryBranch.consumerTech);

    // Bottleneck classification
    final String bottleneck;
    if (adjustedPartAssemblySec > cashAccumulationSec * 0.4) {
      bottleneck = 'Project/Milestone Parts';
    } else if (chosen.autoBuyProfitCeilingPerSec < chosen.craftProfitPerSec * 0.9 &&
        chosen.autoBuyProfitCeilingPerSec <= chosen.shippingProfitPerSec) {
      bottleneck = 'Auto-Buy Supply';
    } else if (chosen.shippingProfitPerSec < chosen.craftProfitPerSec * 0.9) {
      bottleneck = 'Fleet Logistics (T$targetFleetTier)';
    } else if (b2b.cashflowPerSec > craftingCashflowPerSec) {
      bottleneck = 'B2B Contract Cooldown';
    } else {
      bottleneck = 'Crafting Throughput';
    }

    // Exit valuation & current IPO projection
    final grossRevenueThisTier = totalCashNeeded * 1.25;
    final cumulativeRevenue = prevCumulativeRevenue + grossRevenueThisTier;
    final exitMachineCapital = targetMachines * AutoBuildConstants.machineCost;
    final exitNetWorth = exitMachineCapital + (mandatoryCash * 0.15);
    final phasesDoneAfterTier = phase?.phaseNumber ?? math.max(0, tier - 1);

    final avgUnitPrice = math.max(4.0, chosen.sellPrice);
    final estUnitsShipped = (cumulativeRevenue / avgUnitPrice).floor();
    final exitState = GameState(
      money: exitNetWorth,
      factoryTier: nextTierData?.tierNumber ?? tier,
      highestPhaseCompleted: phasesDoneAfterTier,
      autoBuildMachinesOwned: const {},
      autoBuildEnabled: const {},
      lastAutoBuildTick: const {},
      autoBuildProductCapacity: const {},
      shippingHistory: [
        ShippingHistory(
          id: 'sim_exit_t$tier',
          items: [ShippingItem(productId: chosen.productId, quantity: estUnitsShipped)],
          completedTime: DateTime.now(),
          totalRevenue: cumulativeRevenue,
        ),
      ],
    );

    return (
      estimate: ProfileTierEstimate(
        profile: profile,
        totalCashNeeded: totalCashNeeded,
        mandatoryCashNeeded: mandatoryCash,
        optionalCashSpent: optionalCash,
        throughputUpgradeCostSpent: throughputCost,
        partAssemblySeconds: adjustedPartAssemblySec,
        craftingCashflowPerSec: craftingCashflowPerSec,
        b2bCashflowPerSec: b2b.cashflowPerSec,
        totalCashflowPerSec: totalCashflowPerSec,
        durationSeconds: durationSeconds,
        cumulativeSeconds: cumulativeSeconds,
        bottleneck: bottleneck,
        chosenProductId: chosen.productId,
        totalMachinesOwned: targetMachines,
        throughputLevelReached: targetThroughputLevel,
        fleetTierUsed: targetFleetTier,
        masteryLevelReached: exitMasteryLevel,
        estimatedExitNetWorth: exitNetWorth,
        estimatedCumulativeRevenue: cumulativeRevenue,
        projectedCurrentIpoShares: exitState.pendingGoldenShares,
      ),
      rankedProducts: ranked,
      newMasteryXp: newMasteryXp,
    );
  }

  static ({double cashflowPerSec, double contractsPerSec}) _estimateB2bCashflowPerSec({
    required int tier,
    required GameState state,
    required ProductEconomyMetrics chosenProduct,
    required PlayerProfile profile,
    required double dutyCycle,
  }) {
    final slots = state.maxContractSlots;
    if (slots <= 0) return (cashflowPerSec: 0.0, contractsPerSec: 0.0);

    final refillSec = math.max(15.0, state.contractRefillDurationSeconds.toDouble());
    final bounty = B2BContractConstants.getBaseContractBounty(tier);
    final masteryBonus = state.getIndustryB2BBonus(IndustryBranch.consumerTech);
    final utilization = switch (profile) {
      PlayerProfile.minimum => 0.70,
      PlayerProfile.completionist => 0.55,
      PlayerProfile.maximum => 0.25,
    };

    final fulfillmentOverhead = math.max(30.0, chosenProduct.fullChainCraftTimeSeconds * 2.5);
    final cycleSeconds = refillSec + fulfillmentOverhead;
    final payout = (bounty + chosenProduct.sellPrice * 2.0) * (1.0 + masteryBonus);
    final contractsPerSec = (slots * utilization * dutyCycle) / cycleSeconds;

    return (
      cashflowPerSec: payout * contractsPerSec,
      contractsPerSec: contractsPerSec,
    );
  }

  static Map<String, int> _buildUpgradeSnapshot({
    required int tier,
    required PlayerProfile profile,
    required int extraMasteryMp,
  }) {
    if (profile == PlayerProfile.maximum) {
      return tier >= 2 ? const {'factory_expansion': 1, 'brand_equity': 1} : const {};
    }

    final int mpBudget;
    final phasesCompleted = math.max(0, tier - 2);
    if (profile == PlayerProfile.minimum) {
      mpBudget = 1 + (phasesCompleted * 3) + extraMasteryMp;
    } else {
      mpBudget = (tier * 3) + (phasesCompleted * 3) + extraMasteryMp;
    }

    const priorityOrder = [
      'brand_equity',
      'factory_expansion',
      'throughput_overdrive',
      'express_finishing',
      'b2b_dispatch_desk',
      'jit_assembly',
      'vertical_integration',
      'high_speed_stamping',
      'lean_scrap_recovery',
      'luxury_tenders',
      'oem_bulk_contracts',
      'compact_palletizing',
    ];

    final levels = <String, int>{};
    int remainingMp = mpBudget;

    bool progress = true;
    while (progress && remainingMp > 0) {
      progress = false;
      for (final id in priorityOrder) {
        final node = GameData.getUpgradeNode(id);
        if (node == null || node.requiredTier > tier) continue;
        final curLvl = levels[id] ?? 0;
        if (curLvl >= node.maxLevel) continue;
        final prereqsMet = node.prerequisiteIds.every((p) => (levels[p] ?? 0) > 0);
        if (!prereqsMet) continue;
        final cost = node.mpCostPerLevel[curLvl];
        if (cost <= remainingMp) {
          levels[id] = curLvl + 1;
          remainingMp -= cost;
          progress = true;
        }
      }
    }

    return levels;
  }

  static List<EconomyAnomaly> _scanGlobalAnomalies(
    List<TierAnalysisResult> tierResults,
  ) {
    final anomalies = <EconomyAnomaly>[];

    // 1. Check for negative or razor-thin product margins
    for (final product in GameData.products) {
      if (product.isProjectPart) continue;
      final bom = computeRecursiveBom(product.id);
      final net = product.sellPrice - bom.rawMaterialCost;
      if (net <= 0) {
        anomalies.add(
          EconomyAnomaly(
            severity: 'CRITICAL',
            category: 'Negative/Zero Margin',
            message:
                '${product.name} (${product.id}) sells for \$${product.sellPrice.toStringAsFixed(2)} '
                'but raw BOM costs \$${bom.rawMaterialCost.toStringAsFixed(2)}.',
          ),
        );
      } else if (product.sellPrice > 0 && (net / product.sellPrice) < 0.15) {
        anomalies.add(
          EconomyAnomaly(
            severity: 'WARNING',
            category: 'Low Margin (<15%)',
            message:
                '${product.name} (${product.id}) has only '
                '${((net / product.sellPrice) * 100).toStringAsFixed(1)}% margin '
                '(sell \$${product.sellPrice.toStringAsFixed(2)}, BOM \$${bom.rawMaterialCost.toStringAsFixed(2)}).',
          ),
        );
      }
    }

    // 2. Check B2B contract bounty progression across tiers
    double prevBounty = 0.0;
    for (int tier = 1; tier <= 5; tier++) {
      final bounty = B2BContractConstants.getBaseContractBounty(tier);
      if (tier > 1 && bounty < prevBounty) {
        anomalies.add(
          EconomyAnomaly(
            severity: 'CRITICAL',
            category: 'B2B Bounty Regression',
            message:
                'Tier $tier B2B base bounty (\$${bounty.toStringAsFixed(0)}) drops below '
                'Tier ${tier - 1} (\$${prevBounty.toStringAsFixed(0)}).',
          ),
        );
      }
      prevBounty = bounty;
    }

    // 3. Flag early IPO share inflation on Tier 3 exit (Phase 2 completion)
    final t3 = tierResults.where((r) => r.tierNumber == 3).firstOrNull;
    if (t3 != null && t3.minimum.projectedCurrentIpoShares >= 15) {
      anomalies.add(
        EconomyAnomaly(
          severity: 'WARNING',
          category: 'Early Prestige Inflation',
          message:
              'Completing Tier 3 (Phase 2) already projects ${t3.minimum.projectedCurrentIpoShares} '
              'Golden Shares (Min) / ${t3.completionist.projectedCurrentIpoShares} (Comp) under the current IPO formula.',
        ),
      );
    }

    return anomalies;
  }
}
