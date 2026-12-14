/// Deterministic Per-Tier Economy Progression Analysis Suite.
///
/// Pure Dart analytical calculator coupled directly to live [GameData],
/// [GameConstants], [GameState], [ProductUnlockService], and [prestige_helper].
/// Models Minimum (speedrun), Maximum (casual), and Completionist (100% per-tier)
/// progression across Factory Tiers 1–5 and Phase 4 Endgame, incorporating:
/// - Recursive Bill-of-Materials (cost, raw unit count, per-stage recipe tree)
/// - Implementation-faithful Auto-Buy intake (`floor(5 * (1 + (L-1)*0.25))` / 5s)
/// - Implementation-faithful Auto-Build enqueue (`3 + oemExtra` / 5s) & batch completion
/// - Implementation-faithful Auto-Sell dispatch & Fleet logistics ceilings
/// - Per-category machine caps (`effectiveMachineLimit`) & geometric pricing (`1000 * 1.15^n`)
/// - Industry Mastery XP, level bonuses (+8% B2B, -1.5% mat cost, extra MP)
/// - 5-Playstyle Upgrade Tree comparison & 12-Node OP/efficiency audit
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

  /// 100% per-tier before advancing: maxed affordable per-category machines,
  /// maxed throughput upgrades up to tier limit (all 6 lines), matching Fleet Tier,
  /// all 3 Hub Milestones, all tier-unlocked Tech Tree nodes (within earned MP),
  /// crafting every unlocked item, and the tier's Project Phase.
  completionist,
}

/// Upgrade Tree spending strategy for playstyle comparison.
enum UpgradePlaystyle {
  none,
  oemParts,
  coreFactory,
  retailBrand,
  verticalSynergy,
}

/// Configuration for a full-game economy analysis run.
class EconomyRunConfig {
  final String label;
  final int goldenShares;
  final Set<String> unlockedPrestigePerks;
  final UpgradePlaystyle playstyle;
  final double minActiveDutyCycle;
  final double maxActiveDutyCycle;
  final double completionistDutyCycle;

  const EconomyRunConfig({
    this.label = 'Run 1 (Fresh Start)',
    this.goldenShares = 0,
    this.unlockedPrestigePerks = const {},
    this.playstyle = UpgradePlaystyle.verticalSynergy,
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

/// Per-tier machine capacity, upgrade ceiling, and throughput snapshot.
class TierMachineCapacitySummary {
  final int tierNumber;
  final String stageLabel;
  final int baseMachineCap;
  final int upgradedMachineCap;
  final int baseThroughputCap;
  final int upgradedThroughputCap;
  final int autoBuyMachines;
  final int autoBuyIntakeLevel;
  final int autoBuyMatsPerTick;
  final int maxUpgradedAutoBuyMatsPerTick;
  final int autoBuildMachinesPerCat;
  final int autoBuildThroughputLevel;
  final int autoBuildBasicEnqueuePerTick;
  final int autoBuildHighEnqueuePerTick;
  final int autoSellMachines;
  final int autoSellThroughputLevel;
  final int autoSellUnitsPerTick;

  const TierMachineCapacitySummary({
    required this.tierNumber,
    required this.stageLabel,
    required this.baseMachineCap,
    required this.upgradedMachineCap,
    required this.baseThroughputCap,
    required this.upgradedThroughputCap,
    required this.autoBuyMachines,
    required this.autoBuyIntakeLevel,
    required this.autoBuyMatsPerTick,
    required this.maxUpgradedAutoBuyMatsPerTick,
    required this.autoBuildMachinesPerCat,
    required this.autoBuildThroughputLevel,
    required this.autoBuildBasicEnqueuePerTick,
    required this.autoBuildHighEnqueuePerTick,
    required this.autoSellMachines,
    required this.autoSellThroughputLevel,
    required this.autoSellUnitsPerTick,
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
  final int autoBuyMachinesOwned;
  final int autoBuildMachinesPerCat;
  final int autoSellMachinesOwned;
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
    required this.autoBuyMachinesOwned,
    required this.autoBuildMachinesPerCat,
    required this.autoSellMachinesOwned,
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
  final TierMachineCapacitySummary machineSummary;
  final ProfileTierEstimate minimum;
  final ProfileTierEstimate maximum;
  final ProfileTierEstimate completionist;

  const TierAnalysisResult({
    required this.tierNumber,
    required this.tierName,
    required this.stageLabel,
    required this.unlockedSellableCount,
    required this.topProducts,
    required this.machineSummary,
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

/// Comparison result for one Upgrade Tree playstyle build across Tiers 1–5.
class UpgradePlaystyleResult {
  final UpgradePlaystyle playstyle;
  final String label;
  final EconomyAnalysisReport report;
  final double minCumulativeSeconds;
  final double compCumulativeSeconds;
  final double speedupVsBaseline;
  final double t3MinCashflowPerSec;
  final double t4MinCashflowPerSec;
  final double t5MinCashflowPerSec;
  final int finalMachineCap;
  final int finalThroughputCap;
  final double finalRetailSellMult;
  final double finalGlobalSpeedMult;
  final double finalRetailSpeedMult;
  final double finalOemB2bMult;
  final double finalRetailB2bMult;
  final Map<String, int> finalUpgradeLevels;

  const UpgradePlaystyleResult({
    required this.playstyle,
    required this.label,
    required this.report,
    required this.minCumulativeSeconds,
    required this.compCumulativeSeconds,
    required this.speedupVsBaseline,
    required this.t3MinCashflowPerSec,
    required this.t4MinCashflowPerSec,
    required this.t5MinCashflowPerSec,
    required this.finalMachineCap,
    required this.finalThroughputCap,
    required this.finalRetailSellMult,
    required this.finalGlobalSpeedMult,
    required this.finalRetailSpeedMult,
    required this.finalOemB2bMult,
    required this.finalRetailB2bMult,
    required this.finalUpgradeLevels,
  });
}

/// Isolated marginal power & OP efficiency audit for a single [UpgradeNode].
class UpgradeNodeImpact {
  final String nodeId;
  final String nodeName;
  final UpgradeBranch branch;
  final int maxLevel;
  final int totalMpCost;
  final int requiredTier;
  final double oemCraftMultiplier;
  final double retailCraftMultiplier;
  final double b2bCashflowMultiplier;
  final double combinedCashflowGainPercent;
  final double gainPercentPerMp;
  final String specialDelta;
  final String rating; // OP, STRONG, BALANCED, WEAK

  const UpgradeNodeImpact({
    required this.nodeId,
    required this.nodeName,
    required this.branch,
    required this.maxLevel,
    required this.totalMpCost,
    required this.requiredTier,
    required this.oemCraftMultiplier,
    required this.retailCraftMultiplier,
    required this.b2bCashflowMultiplier,
    required this.combinedCashflowGainPercent,
    required this.gainPercentPerMp,
    required this.specialDelta,
    required this.rating,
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

    // 2. Per-Tier Machine Capacity & Implementation Throughput Table
    buf.writeln('### 2. Per-Tier Machine Caps & Implementation Throughput (Min Profile / Max Upgraded Ceiling)');
    buf.writeln(
      '| Stage | Cap/Cat (Base→Upg) | Thr Cap (Base→Upg) | Auto-Buy (Mach × Lv → Mats/5s) | Max Upg Auto-Buy | Auto-Build/Cat (Mach × Lv → Enq/5s) | Auto-Sell (Units/5s) |',
    );
    buf.writeln('| :--- | :---: | :---: | :--- | :---: | :--- | :---: |');
    for (final t in tiers) {
      final ms = t.machineSummary;
      buf.writeln(
        '| ${ms.stageLabel} '
        '| ${ms.baseMachineCap}→${ms.upgradedMachineCap} '
        '| ${ms.baseThroughputCap}→${ms.upgradedThroughputCap} '
        '| ${ms.autoBuyMachines} × Lv${ms.autoBuyIntakeLevel} → **${ms.autoBuyMatsPerTick}/5s** '
        '| ${ms.maxUpgradedAutoBuyMatsPerTick}/5s '
        '| ${ms.autoBuildMachinesPerCat} × Lv${ms.autoBuildThroughputLevel} → ${ms.autoBuildBasicEnqueuePerTick} (Basic) / ${ms.autoBuildHighEnqueuePerTick} (High) '
        '| ${ms.autoSellUnitsPerTick}/5s |',
      );
    }
    buf.writeln();

    // 3. Cashflow, Throughput Sinks, Mastery & Exit Valuation Table
    buf.writeln('### 3. Cash Sinks, Cashflow, Mastery & Prestige Exit Snapshot');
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

    // 4. Top Products Per Tier
    buf.writeln('### 4. Top 3 Products per Tier (Effective \$/sec under Min Profile)');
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

    // 5. Detected Economy Anomalies
    buf.writeln('### 5. Detected Economy Anomalies (${anomalies.length})');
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
  /// Exact cumulative cost to upgrade a single throughput/intake line from
  /// [fromLevel] to [toLevel] using `1000 * 1.15^(level - 1)`.
  static double throughputUpgradeTotalCost(int fromLevel, int toLevel) {
    if (toLevel <= fromLevel) return 0.0;
    double total = 0.0;
    for (int lvl = fromLevel; lvl < toLevel; lvl++) {
      total += 1000.0 * math.pow(1.15, lvl - 1).toDouble();
    }
    return total;
  }

  /// Exact cumulative cost to purchase machines in a single category from
  /// [fromCount] to [toCount] using `ProductionGameService.getMachinePrice`:
  /// `1000 * 1.15^n`.
  static double machinePurchaseTotalCost(int fromCount, int toCount) {
    if (toCount <= fromCount) return 0.0;
    double total = 0.0;
    for (int n = fromCount; n < toCount; n++) {
      total += 1000.0 * math.pow(1.15, n).toDouble();
    }
    return total;
  }

  /// Highest machine count affordable in a single category within [budget],
  /// starting from [fromCount] and bounded by [cap].
  static int maxAffordableMachines(double budget, int fromCount, int cap) {
    int count = fromCount;
    double spent = 0.0;
    while (count < cap) {
      final nextPrice = 1000.0 * math.pow(1.15, count).toDouble();
      if (spent + nextPrice > budget) break;
      spent += nextPrice;
      count++;
    }
    return count;
  }

  /// Highest throughput/intake level affordable in a single line within [budget],
  /// starting from [fromLevel] and bounded by [cap].
  static int maxAffordableThroughputLevel(double budget, int fromLevel, int cap) {
    int lvl = fromLevel;
    double spent = 0.0;
    while (lvl < cap) {
      final nextCost = 1000.0 * math.pow(1.15, lvl - 1).toDouble();
      if (spent + nextCost > budget) break;
      spent += nextCost;
      lvl++;
    }
    return lvl;
  }

  /// Exact live Auto-Buy buys per machine per 5s tick:
  /// `floor(5 * (1.0 + (intakeLevel - 1) * 0.25))`
  /// (matches `ProductionGameService.getAutoBuyBuysPerMachinePerTick`).
  static int autoBuyBuysPerMachinePerTick(int intakeLevel) {
    final mult = 1.0 + (math.max(1, intakeLevel) - 1) * 0.25;
    return (AutoBuyConstants.buysPerMachinePerTick * mult).floor();
  }

  /// Exact live Auto-Buy total materials bought per 5s tick across [machines].
  static int autoBuyTotalThroughputPerTick(int machines, int intakeLevel) {
    return math.max(0, machines) * autoBuyBuysPerMachinePerTick(intakeLevel);
  }

  /// Exact live Auto-Buy raw material supply rate (materials/second).
  static double autoBuyMaterialsPerSec(int machines, int intakeLevel) {
    return autoBuyTotalThroughputPerTick(machines, intakeLevel) /
        AutoBuyConstants.tickIntervalSeconds;
  }

  /// Exact live Auto-Build enqueue potential per 5s tick for a product level.
  static int autoBuildEnqueuePerTick({
    required int machines,
    required ProductLevel level,
    required int oemExtraBuildsPerTick,
  }) {
    final extra = (level == ProductLevel.basicParts ||
            level == ProductLevel.intermediate)
        ? oemExtraBuildsPerTick
        : 0;
    return math.max(0, machines) *
        (AutoBuildConstants.buildsPerMachinePerTick + extra);
  }

  /// Exact live Auto-Sell dispatch rate (units/second).
  static double autoSellUnitsPerSec({
    required int machines,
    required int throughputLevel,
    required int fleetMaxPayload,
    bool batchDispatch = false,
  }) {
    final raw = math.max(0, machines) * math.max(1, throughputLevel);
    final perTick = batchDispatch ? math.min(raw, fleetMaxPayload) : raw;
    return perTick / 5.0;
  }

  /// Recursively computes leaf raw material cost, total leaf material unit count,
  /// full sequential chain craft time, and per-stage product counts for [productId].
  static ({
    double rawMaterialCost,
    int rawMaterialUnits,
    double chainCraftTime,
    Map<String, int> stageProductCounts,
  }) computeRecursiveBom(
    String productId, {
    Set<String>? visited,
  }) {
    final seen = visited ?? <String>{};
    if (seen.contains(productId)) {
      return (
        rawMaterialCost: 0.0,
        rawMaterialUnits: 0,
        chainCraftTime: 0.0,
        stageProductCounts: const {},
      );
    }

    final product = GameData.getProduct(productId);
    if (product == null) {
      final mat = GameData.getMaterial(productId);
      return (
        rawMaterialCost: mat?.buyPrice ?? 0.0,
        rawMaterialUnits: mat != null ? 1 : 0,
        chainCraftTime: 0.0,
        stageProductCounts: const {},
      );
    }

    final nextSeen = {...seen, productId};
    double matCost = 0.0;
    int matUnits = 0;
    double craftTime = product.productionTimeSeconds;
    final stages = <String, int>{productId: 1};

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
        for (final s in sub.stageProductCounts.entries) {
          stages[s.key] = (stages[s.key] ?? 0) + (s.value * qty);
        }
      }
    }

    return (
      rawMaterialCost: matCost,
      rawMaterialUnits: matUnits,
      chainCraftTime: craftTime,
      stageProductCounts: stages,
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

  /// Computes steady-state craft units/sec for [product] using the exact live
  /// Auto-Build pipeline (per-level enqueue pool + per-product batch queue).
  static double computeSteadyStateCraftUnitsPerSec({
    required Product product,
    required GameState state,
    required Map<String, int> stageProductCounts,
    required double fullChainCraftTime,
    required int autoBuildMachinesPerCat,
    required int autoBuildThroughputLevel,
  }) {
    // Manual crafting (no Auto-Build machines owned): 1 sequential chain line
    if (autoBuildMachinesPerCat <= 0) {
      double speedMult =
          state.globalBuildSpeedMultiplier * state.prestigeSpeedMultiplier;
      if (product.levelId == ProductLevel.retail) {
        speedMult *= state.retailSpeedMultiplier;
      }
      final adjChain = math.max(0.1, fullChainCraftTime / math.max(0.1, speedMult));
      return 1.0 / adjChain;
    }

    // Group required stage units by ProductLevel to check each level's enqueue pool
    final unitsPerLevel = <ProductLevel, int>{};
    double minFinalUnitsPerSec = double.infinity;

    for (final entry in stageProductCounts.entries) {
      final stageProd = GameData.getProduct(entry.key);
      if (stageProd == null || entry.value <= 0) continue;

      unitsPerLevel[stageProd.levelId] =
          (unitsPerLevel[stageProd.levelId] ?? 0) + entry.value;

      // Per-product independent batch completion queue
      double speedMult =
          state.globalBuildSpeedMultiplier * state.prestigeSpeedMultiplier;
      if (stageProd.levelId == ProductLevel.retail) {
        speedMult *= state.retailSpeedMultiplier;
      }
      final adjustedTime = (stageProd.productionTimeSeconds / math.max(0.1, speedMult))
          .clamp(0.1, 86400.0);
      final stageBatchUnitsPerSec =
          math.max(1, autoBuildThroughputLevel) / adjustedTime;
      final finalRateFromBatch = stageBatchUnitsPerSec / entry.value;
      if (finalRateFromBatch < minFinalUnitsPerSec) {
        minFinalUnitsPerSec = finalRateFromBatch;
      }
    }

    // Per-level Auto-Build enqueue pool ceiling (every 5s tick)
    for (final entry in unitsPerLevel.entries) {
      final enqueuePerTick = autoBuildEnqueuePerTick(
        machines: autoBuildMachinesPerCat,
        level: entry.key,
        oemExtraBuildsPerTick: state.oemExtraBuildsPerTick,
      );
      final enqueuePerSec = enqueuePerTick / AutoBuildConstants.tickIntervalSeconds;
      final finalRateFromEnqueue = enqueuePerSec / entry.value;
      if (finalRateFromEnqueue < minFinalUnitsPerSec) {
        minFinalUnitsPerSec = finalRateFromEnqueue;
      }
    }

    return minFinalUnitsPerSec.isFinite ? minFinalUnitsPerSec : 0.0;
  }

  /// Evaluates a single product's effective profit/sec under [state], incorporating
  /// implementation-faithful Auto-Build, Auto-Buy Intake, Fleet shipping (with
  /// Compact Palletizing), and Auto-Sell ceilings.
  static ProductEconomyMetrics analyzeProduct(
    Product product, {
    required GameState state,
    int autoBuildMachinesPerCat = 0,
    int autoBuildThroughputLevel = 1,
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

    final craftUnitsPerSec = computeSteadyStateCraftUnitsPerSec(
      product: product,
      state: state,
      stageProductCounts: bom.stageProductCounts,
      fullChainCraftTime: bom.chainCraftTime,
      autoBuildMachinesPerCat: autoBuildMachinesPerCat,
      autoBuildThroughputLevel: autoBuildThroughputLevel,
    );
    final craftProfitPerSec = math.max(0.0, netProfit) * craftUnitsPerSec;

    // Auto-Buy (with Intake Level) + manual raw material supply ceiling
    final totalMaterialSupplyPerSec =
        autoBuyMaterialUnitsPerSec + manualBuyMaterialUnitsPerSec;
    final supplyUnitsPerSec = bom.rawMaterialUnits > 0
        ? totalMaterialSupplyPerSec / bom.rawMaterialUnits
        : craftUnitsPerSec;
    final autoBuyProfitCeilingPerSec = math.max(0.0, netProfit) * supplyUnitsPerSec;

    // Fleet shipping throughput ceiling (applying Compact Palletizing for Basic/Intermediate
    // and Express Finishing shipping speed for Retail)
    final fleet = GameData.getFleetTier(state.fleetTier);
    final isOemPart = product.levelId == ProductLevel.basicParts ||
        product.levelId == ProductLevel.intermediate;
    final payloadCompression = isOemPart ? state.oemPayloadCompressionFactor : 1.0;
    final effectiveBatchSize =
        (fleet.maxUnitsPerType / math.max(0.25, payloadCompression)).floor();
    final shipSpeedMult = state.logisticsSpeedMultiplier *
        (product.levelId == ProductLevel.retail ? state.retailSpeedMultiplier : 1.0);
    final transitTime = calculateConsolidatedTransitTime(
      items: {product.id: effectiveBatchSize},
      effectiveSpeedMultiplier: shipSpeedMult,
    );
    final shipUnitsPerSec = transitTime > 0
        ? (effectiveBatchSize * state.maxSimultaneousShipments) / transitTime
        : craftUnitsPerSec;
    final shipProfitPerSec = math.max(0.0, netProfit) * shipUnitsPerSec;

    // Auto-Sell storefront dispatch ceiling (walk-in mode: machines * throughputLevel / 5s)
    final autoSellUnits = autoSellUnitsPerSec(
      machines: autoSellMachines,
      throughputLevel: autoSellThroughputLevel,
      fleetMaxPayload: fleet.maxPayloadUnits,
      batchDispatch: false,
    );
    final autoSellProfitCeilingPerSec = math.max(0.0, netProfit) * autoSellUnits;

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

    final cumSeconds = <PlayerProfile, double>{
      for (final p in PlayerProfile.values) p: 0.0,
    };
    final cumRevenue = <PlayerProfile, double>{
      for (final p in PlayerProfile.values) p: 0.0,
    };
    final prevAutoBuyMach = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 0,
    };
    final prevAutoBuildMach = <PlayerProfile, int>{
      for (final p in PlayerProfile.values) p: 0,
    };
    final prevAutoSellMach = <PlayerProfile, int>{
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

    const stageLabels = {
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
        TierMachineCapacitySummary machineSummary,
        int newMasteryXp,
      })>{};

      for (final profile in PlayerProfile.values) {
        final out = _evaluateProfileForTier(
          tier: tier,
          stageLabel: stageLabels[tier]!,
          tierData: tierData,
          nextTierData: nextTierData,
          phase: phaseForTier,
          unlockedSellable: unlockedSellable,
          profile: profile,
          config: config,
          prevCumulativeSeconds: cumSeconds[profile]!,
          prevCumulativeRevenue: cumRevenue[profile]!,
          prevAutoBuyMachines: prevAutoBuyMach[profile]!,
          prevAutoBuildMachinesPerCat: prevAutoBuildMach[profile]!,
          prevAutoSellMachines: prevAutoSellMach[profile]!,
          prevThroughputLevel: prevThroughput[profile]!,
          prevFleetTier: prevFleet[profile]!,
          prevMasteryXp: cumMasteryXp[profile]!,
        );
        cumSeconds[profile] = out.estimate.cumulativeSeconds;
        cumRevenue[profile] = out.estimate.estimatedCumulativeRevenue;
        prevAutoBuyMach[profile] = out.estimate.autoBuyMachinesOwned;
        prevAutoBuildMach[profile] = out.estimate.autoBuildMachinesPerCat;
        prevAutoSellMach[profile] = out.estimate.autoSellMachinesOwned;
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
          machineSummary: minOut.machineSummary,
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

  /// Compares all 5 Upgrade Tree playstyles under identical MP budgets across Tiers 1–5.
  static List<UpgradePlaystyleResult> analyzeUpgradePlaystyles({
    int goldenShares = 0,
    Set<String> unlockedPrestigePerks = const {},
  }) {
    const labels = {
      UpgradePlaystyle.none: 'No Upgrades (Baseline)',
      UpgradePlaystyle.oemParts: 'OEM Parts Focus',
      UpgradePlaystyle.coreFactory: 'Core Factory Focus',
      UpgradePlaystyle.retailBrand: 'Retail Brand Focus',
      UpgradePlaystyle.verticalSynergy: 'All-Rounder (Vertical Synergy)',
    };

    final reports = <UpgradePlaystyle, EconomyAnalysisReport>{};
    for (final style in UpgradePlaystyle.values) {
      reports[style] = analyze(
        EconomyRunConfig(
          label: labels[style]!,
          goldenShares: goldenShares,
          unlockedPrestigePerks: unlockedPrestigePerks,
          playstyle: style,
        ),
      );
    }

    final baselineSec = reports[UpgradePlaystyle.none]!.tiers.last.minimum.cumulativeSeconds;
    final out = <UpgradePlaystyleResult>[];

    for (final style in UpgradePlaystyle.values) {
      final rep = reports[style]!;
      final finalUpgrades = _buildUpgradeSnapshot(
        tier: 5,
        profile: PlayerProfile.minimum,
        extraMasteryMp: 2,
        playstyle: style,
      );
      final finalState = GameState(
        factoryTier: 5,
        fleetTier: 4,
        highestPhaseCompleted: 4,
        upgradeLevels: finalUpgrades,
        goldenShares: goldenShares,
        lifetimeGoldenShares: goldenShares,
        unlockedPrestigePerks: unlockedPrestigePerks,
        autoBuildMachinesOwned: const {},
        autoBuildEnabled: const {},
        lastAutoBuildTick: const {},
        autoBuildProductCapacity: const {},
      );
      final minSec = rep.tiers.last.minimum.cumulativeSeconds;
      final compSec = rep.tiers.last.completionist.cumulativeSeconds;

      out.add(
        UpgradePlaystyleResult(
          playstyle: style,
          label: labels[style]!,
          report: rep,
          minCumulativeSeconds: minSec,
          compCumulativeSeconds: compSec,
          speedupVsBaseline: minSec > 0 ? baselineSec / minSec : 1.0,
          t3MinCashflowPerSec: rep.tiers[2].minimum.totalCashflowPerSec,
          t4MinCashflowPerSec: rep.tiers[3].minimum.totalCashflowPerSec,
          t5MinCashflowPerSec: rep.tiers[4].minimum.totalCashflowPerSec,
          finalMachineCap: finalState.effectiveMachineLimit,
          finalThroughputCap: finalState.effectiveThroughputLimit,
          finalRetailSellMult: finalState.retailSellMultiplier,
          finalGlobalSpeedMult: finalState.globalBuildSpeedMultiplier,
          finalRetailSpeedMult: finalState.retailSpeedMultiplier,
          finalOemB2bMult: finalState.oemManufacturingMultiplier,
          finalRetailB2bMult: finalState.retailBountyMultiplier,
          finalUpgradeLevels: finalUpgrades,
        ),
      );
    }

    return out;
  }

  /// Audits the isolated marginal power and efficiency (% gain per MP) of all 12
  /// [GameData.upgradeNodes] on a standardized [referenceTier] (default Tier 4) factory.
  static List<UpgradeNodeImpact> analyzeUpgradeNodeImpacts({
    int referenceTier = 4,
  }) {
    final unlocked = getUnlockedSellableProducts(referenceTier);
    final oemProducts = unlocked
        .where((p) =>
            p.levelId == ProductLevel.basicParts ||
            p.levelId == ProductLevel.intermediate)
        .toList();
    final retailProducts =
        unlocked.where((p) => p.levelId == ProductLevel.retail).toList();

    ({
      double bestOemRate,
      double bestRetailRate,
      double b2bRate,
      double combinedRate,
    }) evalState(GameState s) {
      final mach = math.min(s.effectiveMachineLimit, 25);
      final thr = s.effectiveThroughputLimit;
      final autoBuyPerSec = autoBuyMaterialsPerSec(mach, thr);

      double bestOem = 0.0;
      for (final p in oemProducts) {
        final m = analyzeProduct(
          p,
          state: s,
          autoBuildMachinesPerCat: mach,
          autoBuildThroughputLevel: thr,
          autoBuyMaterialUnitsPerSec: autoBuyPerSec,
          manualBuyMaterialUnitsPerSec: 60.0,
          autoSellMachines: math.min(mach, 10),
          autoSellThroughputLevel: thr,
        );
        if (m.effectiveProfitPerSec > bestOem) bestOem = m.effectiveProfitPerSec;
      }

      ProductEconomyMetrics? bestRetailMetrics;
      for (final p in retailProducts) {
        final m = analyzeProduct(
          p,
          state: s,
          autoBuildMachinesPerCat: mach,
          autoBuildThroughputLevel: thr,
          autoBuyMaterialUnitsPerSec: autoBuyPerSec,
          manualBuyMaterialUnitsPerSec: 60.0,
          autoSellMachines: math.min(mach, 10),
          autoSellThroughputLevel: thr,
        );
        if (bestRetailMetrics == null ||
            m.effectiveProfitPerSec > bestRetailMetrics.effectiveProfitPerSec) {
          bestRetailMetrics = m;
        }
      }
      final bestRetail = bestRetailMetrics?.effectiveProfitPerSec ?? 0.0;
      final b2b = bestRetailMetrics != null
          ? _estimateB2bCashflowPerSec(
              tier: referenceTier,
              state: s,
              chosenProduct: bestRetailMetrics,
              profile: PlayerProfile.minimum,
              dutyCycle: 1.0,
            ).cashflowPerSec
          : 0.0;
      return (
        bestOemRate: bestOem,
        bestRetailRate: bestRetail,
        b2bRate: b2b,
        combinedRate: math.max(bestOem, bestRetail) + b2b,
      );
    }

    final baseState = GameState(
      factoryTier: referenceTier,
      fleetTier: referenceTier.clamp(1, 4),
      highestPhaseCompleted: math.max(0, referenceTier - 2),
      autoBuildMachinesOwned: const {},
      autoBuildEnabled: const {},
      lastAutoBuildTick: const {},
      autoBuildProductCapacity: const {},
    );
    final baseMetrics = evalState(baseState);

    final impacts = <UpgradeNodeImpact>[];
    for (final node in GameData.upgradeNodes) {
      final totalMp = node.mpCostPerLevel.fold<int>(0, (a, b) => a + b);

      // For vertical_integration, evaluate assuming 5 shared OEM/Retail ranks (its max cap)
      final Map<String, int> testLevels;
      final ({
        double bestOemRate,
        double bestRetailRate,
        double b2bRate,
        double combinedRate,
      }) compareBase;

      if (node.id == 'vertical_integration') {
        final sharedBaseLevels = <String, int>{
          'high_speed_stamping': 3,
          'lean_scrap_recovery': 2,
          'brand_equity': 3,
          'jit_assembly': 2,
        };
        compareBase = evalState(baseState.copyWith(upgradeLevels: sharedBaseLevels));
        testLevels = {...sharedBaseLevels, 'vertical_integration': node.maxLevel};
      } else {
        compareBase = baseMetrics;
        testLevels = {node.id: node.maxLevel};
      }

      final testState = baseState.copyWith(upgradeLevels: testLevels);
      final testMetrics = evalState(testState);

      final oemMult = compareBase.bestOemRate > 0
          ? testMetrics.bestOemRate / compareBase.bestOemRate
          : 1.0;
      final retailMult = compareBase.bestRetailRate > 0
          ? testMetrics.bestRetailRate / compareBase.bestRetailRate
          : 1.0;
      final b2bMult = compareBase.b2bRate > 0
          ? testMetrics.b2bRate / compareBase.b2bRate
          : 1.0;
      final combinedGainPct = compareBase.combinedRate > 0
          ? ((testMetrics.combinedRate / compareBase.combinedRate) - 1.0) * 100.0
          : 0.0;
      final gainPerMp = totalMp > 0 ? combinedGainPct / totalMp : 0.0;

      final special = switch (node.id) {
        'factory_expansion' => '+20 mach/cat, +120 AutoBuy cap',
        'throughput_overdrive' => '+10 thr cap & 1.25x global spd',
        'b2b_dispatch_desk' => '+2 B2B slots, -40% refill CD',
        'vertical_integration' => '+40% global spd & +40% retail price (5 shared)',
        'high_speed_stamping' => '+4 Basic/Int enqueue/tick (2.33x enq)',
        'lean_scrap_recovery' => '40% OEM mat refund',
        'oem_bulk_contracts' => '+100% Mfg B2B payout',
        'compact_palletizing' => '2.5x OEM fleet batch size',
        'brand_equity' => '+38% Retail sell price',
        'jit_assembly' => '50% Retail ingredient save',
        'express_finishing' => '+40% Retail build & ship spd',
        'luxury_tenders' => '+55% Retail B2B payout',
        _ => '',
      };

      final String rating;
      if (combinedGainPct >= 80.0 || gainPerMp >= 25.0) {
        rating = 'OP';
      } else if (combinedGainPct >= 30.0 ||
          gainPerMp >= 12.0 ||
          node.id == 'factory_expansion' ||
          node.id == 'oem_bulk_contracts') {
        rating = 'STRONG';
      } else if (combinedGainPct >= 10.0 || oemMult >= 1.10) {
        rating = 'BALANCED';
      } else {
        rating = 'WEAK';
      }

      impacts.add(
        UpgradeNodeImpact(
          nodeId: node.id,
          nodeName: node.name,
          branch: node.branch,
          maxLevel: node.maxLevel,
          totalMpCost: totalMp,
          requiredTier: node.requiredTier,
          oemCraftMultiplier: oemMult,
          retailCraftMultiplier: retailMult,
          b2bCashflowMultiplier: b2bMult,
          combinedCashflowGainPercent: combinedGainPct,
          gainPercentPerMp: gainPerMp,
          specialDelta: special,
          rating: rating,
        ),
      );
    }

    impacts.sort(
      (a, b) => b.combinedCashflowGainPercent.compareTo(a.combinedCashflowGainPercent),
    );
    return impacts;
  }

  /// Formats the Upgrade Tree Playstyle & 12-Node OP Audit as Markdown.
  static String formatUpgradeAnalysisMarkdown({
    required List<UpgradePlaystyleResult> playstyles,
    required List<UpgradeNodeImpact> nodeImpacts,
  }) {
    final buf = StringBuffer();
    buf.writeln('## Upgrade Tree Playstyle & Balance Audit');
    buf.writeln();

    // 1. Playstyle comparison table
    buf.writeln('### 1. Playstyle Comparison (Same MP Budget, Tiers 1–5)');
    buf.writeln(
      '| Playstyle | Min Run | Comp Run | Speedup vs Base | T3 / T4 / T5 Min \$/s | Final Caps (Mach/Thr) | Retail Price × Spd |',
    );
    buf.writeln('| :--- | :---: | :---: | :---: | :--- | :---: | :---: |');
    for (final p in playstyles) {
      buf.writeln(
        '| ${p.label} '
        '| ${EconomyAnalysisReport._fmtDuration(p.minCumulativeSeconds)} '
        '| ${EconomyAnalysisReport._fmtDuration(p.compCumulativeSeconds)} '
        '| **${p.speedupVsBaseline.toStringAsFixed(2)}x** '
        '| \$${p.t3MinCashflowPerSec.toStringAsFixed(0)} / \$${p.t4MinCashflowPerSec.toStringAsFixed(0)} / \$${p.t5MinCashflowPerSec.toStringAsFixed(0)} '
        '| ${p.finalMachineCap} / ${p.finalThroughputCap} '
        '| ${p.finalRetailSellMult.toStringAsFixed(2)}x × ${(p.finalGlobalSpeedMult * p.finalRetailSpeedMult).toStringAsFixed(2)}x |',
      );
    }
    buf.writeln();

    // 2. Per-node marginal impact & OP detector
    buf.writeln('### 2. Per-Node Marginal Impact & OP Detector (Tier 4 Reference, Lv 0 → Max)');
    buf.writeln(
      '| Rating | Node (Branch) | MP | OEM \$/s | Retail \$/s | B2B \$/s | Combined Gain | Gain / MP | Key Mechanics |',
    );
    buf.writeln('| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |');
    for (final n in nodeImpacts) {
      final branchShort = switch (n.branch) {
        UpgradeBranch.oemParts => 'OEM',
        UpgradeBranch.coreFactory => 'Core',
        UpgradeBranch.retailBrand => 'Retail',
      };
      buf.writeln(
        '| **${n.rating}** | ${n.nodeName} ($branchShort) | ${n.totalMpCost} '
        '| ${n.oemCraftMultiplier.toStringAsFixed(2)}x '
        '| ${n.retailCraftMultiplier.toStringAsFixed(2)}x '
        '| ${n.b2bCashflowMultiplier.toStringAsFixed(2)}x '
        '| +${n.combinedCashflowGainPercent.toStringAsFixed(1)}% '
        '| +${n.gainPercentPerMp.toStringAsFixed(1)}%/MP '
        '| ${n.specialDelta} |',
      );
    }
    buf.writeln();

    // 3. Multiplicative Synergy Stack Callout (computed dynamically from live GameData)
    final beMax = GameData.getUpgradeNode('brand_equity')?.effectValues.last ?? 1.0;
    final viMax = 1.0 + 5 * (GameData.getUpgradeNode('vertical_integration')?.effectValues.last ?? 0.0);
    final toMax = GameData.getUpgradeNode('throughput_overdrive')?.effectValues.last ?? 1.0;
    final efMax = GameData.getUpgradeNode('express_finishing')?.effectValues.last ?? 1.0;
    buf.writeln('### 3. Multiplicative Synergy Stack Ceilings');
    buf.writeln(
      '- **Retail Sell Price Stack:** `brand_equity` (${beMax.toStringAsFixed(2)}x) × `vertical_integration` (${viMax.toStringAsFixed(2)}x @ 5 shared) = **${(beMax * viMax).toStringAsFixed(2)}x sell price**.',
    );
    buf.writeln(
      '- **Retail Build Speed Stack:** `throughput_overdrive` (${toMax.toStringAsFixed(2)}x) × `vertical_integration` (${viMax.toStringAsFixed(2)}x) × `express_finishing` (${efMax.toStringAsFixed(2)}x) = **${(toMax * viMax * efMax).toStringAsFixed(2)}x craft speed** (before Prestige speed multiplier).',
    );

    return buf.toString();
  }

  static ({
    ProfileTierEstimate estimate,
    List<ProductEconomyMetrics> rankedProducts,
    TierMachineCapacitySummary machineSummary,
    int newMasteryXp,
  }) _evaluateProfileForTier({
    required int tier,
    required String stageLabel,
    required FactoryTier tierData,
    required FactoryTier? nextTierData,
    required ProjectPhase? phase,
    required List<Product> unlockedSellable,
    required PlayerProfile profile,
    required EconomyRunConfig config,
    required double prevCumulativeSeconds,
    required double prevCumulativeRevenue,
    required int prevAutoBuyMachines,
    required int prevAutoBuildMachinesPerCat,
    required int prevAutoSellMachines,
    required int prevThroughputLevel,
    required int prevFleetTier,
    required int prevMasteryXp,
  }) {
    final dutyCycle = switch (profile) {
      PlayerProfile.minimum => config.minActiveDutyCycle,
      PlayerProfile.maximum => config.maxActiveDutyCycle,
      PlayerProfile.completionist => config.completionistDutyCycle,
    };

    final targetFleetTier = switch (profile) {
      PlayerProfile.minimum => tier.clamp(1, 4),
      PlayerProfile.maximum => math.max(1, (tier - 1).clamp(1, 4)),
      PlayerProfile.completionist => tier.clamp(1, 4),
    };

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

    final upgrades = _buildUpgradeSnapshot(
      tier: tier,
      profile: profile,
      extraMasteryMp: masteryMpBonus,
      playstyle: config.playstyle,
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

    // Per-category machine & throughput caps from Factory Tier + Tech Tree
    final effectiveMachineCap = preState.effectiveMachineLimit;
    final effectiveThroughputCap = preState.effectiveThroughputLimit;

    // Realistic per-category capital budget for geometric machine purchasing (1000 * 1.15^n)
    final perCatMachineBudget = switch (profile) {
      PlayerProfile.minimum => switch (tier) {
          1 => 0.0,
          2 => 20000.0,
          3 => 160000.0,
          4 => 1200000.0,
          _ => 3500000.0,
        },
      PlayerProfile.maximum => switch (tier) {
          1 => 0.0,
          2 => 0.0,
          3 => 15000.0,
          4 => 60000.0,
          _ => 250000.0,
        },
      PlayerProfile.completionist => switch (tier) {
          1 => 4000.0,
          2 => 60000.0,
          3 => 350000.0,
          4 => 2000000.0,
          _ => 6000000.0,
        },
    };

    final targetAutoBuyMachines = maxAffordableMachines(
      perCatMachineBudget,
      prevAutoBuyMachines,
      effectiveMachineCap,
    );
    final targetAutoBuildPerCat = maxAffordableMachines(
      perCatMachineBudget,
      prevAutoBuildMachinesPerCat,
      effectiveMachineCap,
    );
    final targetAutoSellMachines = tier == 1
        ? 0
        : maxAffordableMachines(
            perCatMachineBudget * 0.4,
            prevAutoSellMachines,
            effectiveMachineCap,
          );

    // Target throughput / Auto-Buy intake level (bounded by tier cap + affordability)
    final perLineThroughputBudget = switch (profile) {
      PlayerProfile.minimum => switch (tier) {
          1 => 0.0,
          2 => 10000.0,
          3 => 120000.0,
          4 => 1000000.0,
          _ => 4000000.0,
        },
      PlayerProfile.maximum => switch (tier) {
          1 => 0.0,
          2 => 0.0,
          3 => 5000.0,
          4 => 25000.0,
          _ => 120000.0,
        },
      PlayerProfile.completionist => double.infinity,
    };

    final targetThroughputLevel = maxAffordableThroughputLevel(
      perLineThroughputBudget,
      prevThroughputLevel,
      effectiveThroughputCap,
    );

    // Ramped average machines & throughput during the tier
    final avgAutoBuyMachines = ((prevAutoBuyMachines + targetAutoBuyMachines) / 2.0).round();
    final avgAutoBuildPerCat =
        ((prevAutoBuildMachinesPerCat + targetAutoBuildPerCat) / 2.0).round();
    final avgAutoSellMachines =
        ((prevAutoSellMachines + targetAutoSellMachines) / 2.0).round();
    final avgThroughput = ((prevThroughputLevel + targetThroughputLevel) / 2.0).round();

    // Implementation-faithful Auto-Buy material supply (with Intake Level!)
    final autoBuySupplyPerSec = autoBuyMaterialsPerSec(avgAutoBuyMachines, avgThroughput);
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
            autoBuildMachinesPerCat: avgAutoBuildPerCat,
            autoBuildThroughputLevel: avgThroughput,
            autoBuyMaterialUnitsPerSec: autoBuySupplyPerSec,
            manualBuyMaterialUnitsPerSec: manualBuySupplyPerSec,
            autoSellMachines: avgAutoSellMachines,
            autoSellThroughputLevel: avgThroughput,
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
        autoBuildMachinesPerCat: avgAutoBuildPerCat,
        autoBuildThroughputLevel: avgThroughput,
        autoBuyMaterialUnitsPerSec: autoBuySupplyPerSec,
        manualBuyMaterialUnitsPerSec: manualBuySupplyPerSec,
        autoSellMachines: avgAutoSellMachines,
        autoSellThroughputLevel: avgThroughput,
      );
    } else if (profile == PlayerProfile.maximum && ranked.length >= 3) {
      final idx = ((ranked.length - 1) * 0.65).floor();
      chosen = ranked[idx];
    } else {
      chosen = ranked.first;
    }

    // Active product-level categories purchased in this tier
    final activeBuildCategories = switch (tier) {
      1 => 1,
      2 => 3,
      _ => 4,
    };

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

    // 2. Optional / profile cash spent (Fleet, Per-Category Geometric Machines, Throughput, Milestones)
    double optionalCash = 0.0;
    for (int f = prevFleetTier + 1; f <= targetFleetTier; f++) {
      optionalCash += GameData.getFleetTier(f).upgradeCost;
    }

    // Geometric machine purchase costs per category
    final autoBuyMachCost = machinePurchaseTotalCost(prevAutoBuyMachines, targetAutoBuyMachines);
    final autoSellMachCost = machinePurchaseTotalCost(prevAutoSellMachines, targetAutoSellMachines);
    final buildCatsBought = profile == PlayerProfile.completionist
        ? activeBuildCategories
        : math.min(activeBuildCategories, 2);
    final autoBuildMachCost =
        machinePurchaseTotalCost(prevAutoBuildMachinesPerCat, targetAutoBuildPerCat) *
            buildCatsBought;
    optionalCash += autoBuyMachCost + autoSellMachCost + autoBuildMachCost;

    // Throughput / Intake upgrade costs (1000 * 1.15^(L-1))
    final int throughputLinesUpgraded = switch (profile) {
      PlayerProfile.minimum => tier == 1 ? 0 : 2,
      PlayerProfile.maximum => tier <= 2 ? 0 : 2,
      PlayerProfile.completionist => tier == 1 ? 2 : 6,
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

    // 3. Cashflow calculation (Active sales + Idle Auto-Sell + B2B)
    final activeSalesCashflow = chosen.effectiveProfitPerSec * dutyCycle;
    final idleFraction = (1.0 - dutyCycle).clamp(0.0, 1.0);
    final idleAutoSellCashflow = avgAutoSellMachines > 0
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
    final effectiveBatchFactor =
        avgAutoBuildPerCat > 0 ? math.max(1.0, avgThroughput.toDouble()) : 1.0;
    final adjustedPartAssemblySec = partAssemblySeconds /
        math.max(0.1, buildSpeed * effectiveBatchFactor * dutyCycle);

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
    final totalMachinesOwned = targetAutoBuyMachines +
        targetAutoSellMachines +
        (targetAutoBuildPerCat * buildCatsBought);
    final grossRevenueThisTier = totalCashNeeded * 1.25;
    final cumulativeRevenue = prevCumulativeRevenue + grossRevenueThisTier;
    final exitMachineCapital = totalMachinesOwned * AutoBuildConstants.machineCost;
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

    final machineSummary = TierMachineCapacitySummary(
      tierNumber: tier,
      stageLabel: stageLabel,
      baseMachineCap: tierData.machineLimit,
      upgradedMachineCap: effectiveMachineCap,
      baseThroughputCap: tierData.throughputLimit,
      upgradedThroughputCap: effectiveThroughputCap,
      autoBuyMachines: targetAutoBuyMachines,
      autoBuyIntakeLevel: targetThroughputLevel,
      autoBuyMatsPerTick:
          autoBuyTotalThroughputPerTick(targetAutoBuyMachines, targetThroughputLevel),
      maxUpgradedAutoBuyMatsPerTick:
          autoBuyTotalThroughputPerTick(effectiveMachineCap, effectiveThroughputCap),
      autoBuildMachinesPerCat: targetAutoBuildPerCat,
      autoBuildThroughputLevel: targetThroughputLevel,
      autoBuildBasicEnqueuePerTick: autoBuildEnqueuePerTick(
        machines: targetAutoBuildPerCat,
        level: ProductLevel.basicParts,
        oemExtraBuildsPerTick: preState.oemExtraBuildsPerTick,
      ),
      autoBuildHighEnqueuePerTick: autoBuildEnqueuePerTick(
        machines: targetAutoBuildPerCat,
        level: ProductLevel.retail,
        oemExtraBuildsPerTick: 0,
      ),
      autoSellMachines: targetAutoSellMachines,
      autoSellThroughputLevel: targetThroughputLevel,
      autoSellUnitsPerTick: targetAutoSellMachines * targetThroughputLevel,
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
        totalMachinesOwned: totalMachinesOwned,
        autoBuyMachinesOwned: targetAutoBuyMachines,
        autoBuildMachinesPerCat: targetAutoBuildPerCat,
        autoSellMachinesOwned: targetAutoSellMachines,
        throughputLevelReached: targetThroughputLevel,
        fleetTierUsed: targetFleetTier,
        masteryLevelReached: exitMasteryLevel,
        estimatedExitNetWorth: exitNetWorth,
        estimatedCumulativeRevenue: cumulativeRevenue,
        projectedCurrentIpoShares: exitState.pendingGoldenShares,
      ),
      rankedProducts: ranked,
      machineSummary: machineSummary,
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
    // Apply OEM Manufacturing vs Retail Luxury B2B upgrade multipliers (50/50 contract mix)
    final upgradeB2bMult =
        (state.oemManufacturingMultiplier + state.retailBountyMultiplier) / 2.0;

    final utilization = switch (profile) {
      PlayerProfile.minimum => 0.70,
      PlayerProfile.completionist => 0.55,
      PlayerProfile.maximum => 0.25,
    };

    final fulfillmentOverhead = math.max(30.0, chosenProduct.fullChainCraftTimeSeconds * 2.5);
    final cycleSeconds = refillSec + fulfillmentOverhead;
    final payout =
        (bounty + chosenProduct.sellPrice * 2.0) * (1.0 + masteryBonus) * upgradeB2bMult;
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
    required UpgradePlaystyle playstyle,
  }) {
    if (playstyle == UpgradePlaystyle.none) {
      return const {};
    }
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

    final List<String> priorityOrder = switch (playstyle) {
      UpgradePlaystyle.none => const [],
      UpgradePlaystyle.oemParts => const [
          'high_speed_stamping',
          'lean_scrap_recovery',
          'oem_bulk_contracts',
          'compact_palletizing',
          'factory_expansion',
          'throughput_overdrive',
          'b2b_dispatch_desk',
          'brand_equity',
          'vertical_integration',
          'jit_assembly',
          'express_finishing',
          'luxury_tenders',
        ],
      UpgradePlaystyle.coreFactory => const [
          'factory_expansion',
          'throughput_overdrive',
          'b2b_dispatch_desk',
          'brand_equity',
          'high_speed_stamping',
          'vertical_integration',
          'express_finishing',
          'lean_scrap_recovery',
          'jit_assembly',
          'oem_bulk_contracts',
          'luxury_tenders',
          'compact_palletizing',
        ],
      UpgradePlaystyle.retailBrand => const [
          'brand_equity',
          'express_finishing',
          'jit_assembly',
          'luxury_tenders',
          'factory_expansion',
          'throughput_overdrive',
          'b2b_dispatch_desk',
          'high_speed_stamping',
          'vertical_integration',
          'lean_scrap_recovery',
          'oem_bulk_contracts',
          'compact_palletizing',
        ],
      UpgradePlaystyle.verticalSynergy => const [
          'brand_equity',
          'factory_expansion',
          'throughput_overdrive',
          'high_speed_stamping',
          'vertical_integration',
          'express_finishing',
          'lean_scrap_recovery',
          'b2b_dispatch_desk',
          'jit_assembly',
          'luxury_tenders',
          'oem_bulk_contracts',
          'compact_palletizing',
        ],
    };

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
