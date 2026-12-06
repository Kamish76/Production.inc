/// Stateless pure helpers for Prestige (IPO) reset and consolidated shipping math.
library;

import 'dart:math' as math;
import '../constants/game_constants.dart';
import '../models/game_data.dart';
import '../models/game_state.dart';
import 'product_unlock_service.dart';

/// Builds the reset [GameState] for an IPO / Prestige run, preserving persistent
/// prestige stats, perks, reputation, mastery, redeemed codes, and UI quantity prefs.
({GameState state, int awardedShares, double startingCash})
    buildPostIpoGameState(GameState current) {
  final awardedShares = current.pendingGoldenShares;
  final newGoldenShares = current.goldenShares + awardedShares;
  final newLifetimeShares = current.lifetimeGoldenShares + awardedShares;
  final newPrestigeCount = current.prestigeCount + 1;
  final newLifetimeUnits =
      current.lifetimeUnitsShipped + current.currentRunUnitsShipped;
  final newLifetimeRev = current.lifetimeRevenue + current.currentRunRevenue;
  final startingCash =
      current.hasPrestigePerk(PrestigeConstants.perkAngelSeedCapital)
          ? PrestigeConstants.angelSeedCapitalAmount
          : 100.0;

  var resetState = GameState(
    money: startingCash,
    materials: const {},
    products: const {},
    activeProductions: const [],
    activeShippingOrders: const [],
    shippingHistory: const [],
    machines: const {},
    buildQuantityPreferences: current.buildQuantityPreferences,
    buyQuantityPreferences: current.buyQuantityPreferences,
    sellQuantityPreferences: current.sellQuantityPreferences,
    unlockedProducts: const {},
    productUnlockStatus: const {},
    autoBuyMachinesOwned: 0,
    autoBuyEnabled: false,
    lastAutoBuyTick: null,
    autoBuyResourceCapacity: 10,
    autoBuildMachinesOwned: const {},
    autoBuildEnabled: const {},
    lastAutoBuildTick: const {},
    autoBuildProductCapacity: const {},
    factoryTier: 1,
    fleetTier: 1,
    clientReputation: current.clientReputation,
    corporateContracts: const [],
    milestonePoints: 0,
    totalMilestonePointsEarned: 0,
    completedMilestones: const {},
    highestPhaseCompleted: 0,
    upgradeLevels: const {},
    industryMasteryXp: current.industryMasteryXp,
    claimedMasteryMpLevels: current.claimedMasteryMpLevels,
    prestigeCount: newPrestigeCount,
    goldenShares: newGoldenShares,
    lifetimeGoldenShares: newLifetimeShares,
    lifetimeRevenue: newLifetimeRev,
    lifetimeUnitsShipped: newLifetimeUnits,
    unlockedPrestigePerks: Set<String>.from(current.unlockedPrestigePerks),
    redeemedCodes: current.redeemedCodes,
  );

  ProductUnlockService.clearCache();
  final initialUnlocked = ProductUnlockService.getAllUnlockedProducts(resetState);
  resetState = resetState.copyWith(unlockedProducts: initialUnlocked);

  return (
    state: resetState,
    awardedShares: awardedShares,
    startingCash: startingCash,
  );
}

/// Calculates consolidated transit time in seconds for a multi-item shipment.
/// Formula: max(baseTime) * sqrt(1 + 0.04 * (totalUnits - 1)) / effectiveSpeedMultiplier
double calculateConsolidatedTransitTime({
  required Map<String, int> items,
  required double effectiveSpeedMultiplier,
}) {
  if (items.isEmpty) return 0.0;

  double maxBaseTime = 0.0;
  int totalUnits = 0;

  for (final entry in items.entries) {
    final product = GameData.getProduct(entry.key);
    if (product != null && product.baseShippingTimeSeconds > maxBaseTime) {
      maxBaseTime = product.baseShippingTimeSeconds;
    }
    totalUnits += entry.value;
  }

  if (totalUnits <= 0) return 0.0;

  final baseTransitTime =
      maxBaseTime * math.sqrt(1.0 + 0.04 * (totalUnits - 1));
  return (baseTransitTime / effectiveSpeedMultiplier).clamp(1.0, 86400.0);
}
