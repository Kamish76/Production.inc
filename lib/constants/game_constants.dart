/// Game Constants - Centralized configuration values
///
/// This file contains all magic numbers, thresholds, and configuration
/// values used throughout the Production.Inc game. Centralizing these
/// values makes the codebase more maintainable and allows for easy
/// balance adjustments.
///
/// Created as part of v1.4.19 code quality improvements.
library;

import 'package:flutter/material.dart';

// ==================================================
// PRODUCTION & TIMING CONSTANTS
// ==================================================

/// Timer update frequencies (in milliseconds)
class TimerConstants {
  /// Fast update interval when operations are finishing soon
  static const int fastUpdateMs = 500;

  /// Normal update interval for active operations
  static const int normalUpdateMs = 1000;

  /// Slow update interval when fewer operations are active
  static const int slowUpdateMs = 2000;

  /// Idle update interval when no operations are active
  static const int idleUpdateMs = 5000;
}

/// Save frequency constants (in seconds)
class SaveConstants {
  /// Save frequency when app is active and operations are running
  static const int activeSaveIntervalSeconds = 60;

  /// Save frequency when app is in background
  static const int backgroundSaveIntervalSeconds = 300; // 5 minutes

  /// Force save frequency (legacy - used in old save system)
  static const int legacyActiveSaveSeconds = 30;

  /// Force save frequency for background (legacy)
  static const int legacyBackgroundSaveSeconds = 120; // 2 minutes
}

// ==================================================
// GAME BALANCE CONSTANTS
// ==================================================

/// Inventory and money limits to prevent overflow
class LimitsConstants {
  /// Maximum quantity of any product/material a player can own
  static const int maxProducts = 1000000;

  /// Maximum money a player can have
  static const double maxMoney = 999999999.0;

  /// Maximum shipping history entries to keep (for performance)
  static const int maxShippingHistoryEntries = 100;
}

/// Economic balance constants
class EconomicConstants {
  /// Profit per second for retail products (total chain time calculation)
  static const double retailProfitPerSecond = 0.5;

  /// Minimum profit margin for basic parts
  static const double basicPartsMinProfitMargin = 0.25; // 25%

  /// Maximum profit margin for basic parts
  static const double basicPartsMaxProfitMargin = 0.60; // 60%

  /// Minimum profit for basic parts (overrides percentage when higher)
  static const double basicPartsMinProfit = 3.0;

  /// Target profit margin for intermediate parts
  static const double intermediatePartsTargetMargin = 0.40; // 40%

  /// Target profit margin for complex parts
  static const double complexPartsTargetMargin = 0.35; // 35%
}

// ==================================================
// UNLOCK SYSTEM CONSTANTS
// ==================================================

/// Material thresholds for unlocking basic parts
/// These values determine when basic parts become visible to players
class UnlockThresholds {
  // Basic parts material requirements
  static const int boxCardboardThreshold = 3;
  static const int wiresBasicMetalsThreshold = 2;
  static const int wiresPlasticThreshold = 1;
  static const int circuitsBasicMetalsThreshold = 3;
  static const int circuitsPlasticThreshold = 2;
  static const int plasticEnclosurePlasticThreshold = 4;
  static const int metalEnclosureBasicMetalsThreshold = 2;
  static const int metalEnclosurePlasticThreshold = 1;
  static const int lensGlassThreshold = 1;
  static const int lensAdvancedMetalsThreshold = 2;
  static const int batteryAdvancedMetalsThreshold = 2;
  static const int batteryPlasticThreshold = 1;
  static const int solarCellsAdvancedMetalsThreshold = 2;
  static const int solarCellsGlassThreshold = 2;
  static const int gearsBasicMetalsThreshold = 1;
  static const int soundDriverAdvancedMetalsThreshold = 2;
  static const int soundDriverBasicMetalsThreshold = 1;

  // Phase 3 Basic Parts unlock thresholds
  static const int siliconWaferGlassThreshold = 2;
  static const int siliconWaferAdvancedMetalsThreshold = 1;
  static const int copperCoilsBasicMetalsThreshold = 2;
}

// ==================================================
// UI CONSTANTS
// ==================================================

/// User interface spacing and sizing constants
class UIConstants {
  /// Standard padding for cards and containers
  static const double standardPadding = 8.0;

  /// Large padding for screen edges
  static const double largePadding = 16.0;

  /// Small padding for tight spaces
  static const double smallPadding = 4.0;

  /// Standard spacing between UI elements
  static const double standardSpacing = 12.0;

  /// Minimum touch target size (accessibility)
  static const double minTouchTarget = 48.0;

  /// Card elevation for material design
  static const double cardElevation = 2.0;

  /// Animation duration for smooth transitions (milliseconds)
  static const int standardAnimationMs = 300;

  /// Icon rotation animation duration (milliseconds)
  static const int iconAnimationMs = 200;
}

/// Typography constants
class TypographyConstants {
  /// Product name font size in cards
  static const double productNameSize = 14.0;

  /// Production time font size
  static const double productionTimeSize = 12.0;

  /// Status indicator font size
  static const double statusIndicatorSize = 12.0;

  /// Material label font size
  static const double materialLabelSize = 12.0;

  /// Material chip font size
  static const double materialChipSize = 10.0;

  /// Button text font size
  static const double buttonTextSize = 11.0;

  /// Small button text font size
  static const double smallButtonTextSize = 9.0;
}

/// Grid layout constants
class LayoutConstants {
  /// Standard minimum width allocated to an item card
  static const double minItemCardWidth = 160.0;

  /// Default columns for phone layouts
  static const int phoneColumns = 2;

  /// Default columns for tablet layouts
  static const int tabletColumns = 3;

  /// Default columns for desktop layouts
  static const int desktopColumns = 4;

  /// Breakpoint where phones switch to 3 columns (foldables/mini-tablets)
  static const double narrowScreenBreakpoint = 580.0;

  /// Breakpoint for tablet layout
  static const double tabletBreakpoint = 600.0;

  /// Breakpoint for desktop layout
  static const double desktopBreakpoint = 1024.0;
}

// ==================================================
// DEBUG & LOGGING CONSTANTS
// ==================================================

/// Debug output configuration
class DebugConstants {
  /// Whether to show verbose production logging
  static const bool verboseProductionLogging = false;

  /// Whether to show unlock system debug logs
  static const bool unlockSystemLogging = false;

  /// Whether to show performance timing logs
  static const bool performanceLogging = false;

  /// Whether to show save/load operation logs
  static const bool persistenceLogging = false;
}

// ==================================================
// VALIDATION CONSTANTS
// ==================================================

/// Input validation limits
class ValidationConstants {
  /// Minimum reasonable production time (seconds)
  static const double minProductionTime = 0.1;

  /// Maximum reasonable production time (seconds)
  static const double maxProductionTime = 3600.0; // 1 hour

  /// Minimum reasonable sell price
  static const double minSellPrice = 0.01;

  /// Maximum reasonable sell price
  static const double maxSellPrice = 999999.0;

  /// Minimum quantity for purchases/sales
  static const int minQuantity = 1;

  /// Maximum quantity for single operation
  static const int maxSingleOperationQuantity = 1000;
}

// ==================================================
// AUTO-BUY MACHINE CONSTANTS (v1.5.0 - in development)
// ==================================================

/// Auto-Buy Machine configuration and behavior constants
class AutoBuyConstants {
  /// Cost to purchase one auto-buy machine
  static const double machineCost = 1000.0;
  
  /// Number of items one machine buys per tick
  static const int buysPerMachinePerTick = 5;
  
  /// Default resource capacity (player-configurable in increments of 10)
  static const int defaultResourceCapacity = 10;
  
  /// Capacity increment step (capacity can only be changed in multiples of this)
  static const int capacityIncrement = 10;
  
  /// Interval between auto-buy ticks (seconds) - DEV MODE: reduced to 5s for testing
  static const int tickIntervalSeconds = 5;
  
  /// Resource order for auto-buy processing (priority order)
  /// Earlier resources in the list are filled first
  static const List<String> resourceOrder = [
    'cardboard', // Cardboard ($1) - cheapest first
    'plastic', // Plastic ($2)
    'basic_metals', // Basic Metals ($3)
    'glass', // Glass ($5)
    'advanced_metals', // Advanced Metals ($8)
    'lithium', // Lithium ($14) - Tier 3
    'carbon_composite', // Carbon Composite ($24) - Tier 4
  ];
}

// ==================================================
// AUTO-BUILD MACHINE CONSTANTS (v1.5.0 Phase 2 - in development)
// ==================================================

/// Auto-Build Machine configuration and behavior constants
class AutoBuildConstants {
  /// Cost to purchase one auto-build machine (per tier)
  static const double machineCost = 1000.0;
  
  /// Number of products one machine enqueues per tick (Enqueue Potential per machine)
  static const int buildsPerMachinePerTick = 3;
  
  /// Default product capacity (player-configurable in increments of 10)
  static const int defaultProductCapacity = 10;
  
  /// Capacity increment step (capacity can only be changed in multiples of this)
  static const int capacityIncrement = 10;
  
  /// Interval between auto-build ticks (seconds) - DEV MODE: 5s for testing
  static const int tickIntervalSeconds = 5;
  
  /// Build time reduction multiplier per machine (1.1x speed per machine)
  /// Stacks multiplicatively: finalTime = baseTime / (speedMultiplier ^ machineCount)
  /// Note: Production time is capped at a minimum of 1 second
  static const double buildSpeedMultiplierPerMachine = 1.1;
  
  /// Product order for auto-build processing per tier (ordered by production time, simplest first)
  /// Earlier products in each tier list are built first
  static const Map<String, List<String>> productOrderByTier = {
    'basicParts': [
      'box', // Box - 3 seconds (simplest)
      'gears', // Gears - 2 seconds
      'copper_coils', // Copper Coils - 4 seconds
      'wires', // Wires - 5 seconds
      'enclosure_plastic', // Plastic Enclosure - 6 seconds
      'metal_enclosure', // Metal Enclosure - 7 seconds
      'circuits', // Circuits - 8 seconds
      'lens', // Lens - 10 seconds
      'silicon_wafer', // Silicon Wafer - 12 seconds
      'battery', // Battery - 12 seconds
      'sound_driver', // Sound Driver - 15 seconds
      'solar_cells', // Solar Cells - 15 seconds
    ],
    'intermediate': [
      'gear_mechanism', // 15 seconds
      'servo_motor', // 18 seconds
      'display_screen', // 20 seconds
      'chassis_alloy', // 20 seconds
      'microcontroller', // 22 seconds
      'inverter_unit', // 24 seconds
      'processor', // 25 seconds
      'storage_cell', // 28 seconds
      'image_sensor', // 30 seconds
    ],
    'complex': [
      'camera_module', // 50 seconds
      'actuator_assembly', // 32 seconds
      'smart_grid_module', // 34 seconds
      'sensor_suite', // 36 seconds
      'power_core', // 40 seconds
      'neural_chip', // 48 seconds
      'carbon_chassis', // 44 seconds
      'quantum_core', // 32 seconds (Tier 5)
      // Non-retail Project Assembly Parts (built in priority order when unlocked)
      'modular_frame',
      'power_harness',
      'control_unit',
      'thermal_cell',
      'autonomous_core',
      'fusion_array',
      'orbital_relay',
    ],
    'retail': [
      'speaker', // 25 seconds
      'wall_clock', // 31 seconds
      'power_bank', // 35 seconds
      'solar_panel', // 45 seconds
      'toy_robot', // 54 seconds
      'orbital_satellite', // 55 seconds (Tier 5)
      'camera', // 60 seconds
      'cleaning_drone', // 65 seconds
      'home_powerwall', // 80 seconds
      'smartphone', // 90 seconds
      'robotic_arm', // 110 seconds
      'autonomous_delivery_bot', // 125 seconds (Tier 4 Robotics flagship)
      'wind_turbine_generator', // 140 seconds
    ],
  };
}

// ==================================================
// COLOR CONSTANTS
// ==================================================

/// Application color scheme constants
class AppColors {
  // Primary gradient colors
  static const Color gradientStart = Color(0xFF1A1A2E);
  static const Color gradientEnd = Color(0xFF16213E);

  // Accent colors
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color primaryBlueLight = Color(0xFF64B5F6);
  static const Color primaryBlueDark = Color(0xFF1976D2);

  // Status colors
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);
  static const Color infoBlue = Color(0xFF2196F3);

  // Text colors
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0BEC5);
  static const Color textHint = Color(0xFF78909C);

  // Background colors (dark-slate industrial surface ladder)
  static const Color surface0 = Color(0xFF0F1420);
  static const Color surface1 = Color(0xFF171F30);
  static const Color surface2 = Color(0xFF1F2A40);
  static const Color borderSubtle = Color(0xFF2B3954);
  static const Color cardBackground = surface1;
  static const Color surfaceBackground = surface2;

  // Restrained industrial functional accents
  static const Color accentEmerald = Color(0xFF22C55E);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentSlateBlue = Color(0xFF38BDF8);

  // Border colors
  static const Color borderLight = Color(0xFF546E7A);
  static const Color borderAccent = Color(0xFF42A5F5);

  // Production status colors
  static const Color productionActive = Color(0xFFFF9800);
  static const Color productionComplete = Color(0xFF4CAF50);
  static const Color productionQueued = Color(0xFF9E9E9E);
}

// ==================================================
// INDUSTRY MASTERY CONSTANTS (Normalized PTE XP)
// ==================================================

/// Configuration for normalized Industry Mastery XP across all 3 branches
class IndustryMasteryConstants {
  /// XP earned per 60 seconds of equivalent production chain time
  static const double xpPerMinuteOfChainTime = 12.0;

  /// Fixed Mastery XP bonus awarded on completing a B2B contract for a client's branch
  static const int contractCompletionXp = 50;

  /// Cumulative XP thresholds for Industry Mastery Levels 1..10
  static const List<int> levelThresholds = [
    100,    // Lv 1
    300,    // Lv 2 (+1 MP)
    650,    // Lv 3
    1150,   // Lv 4
    1850,   // Lv 5 (+1 MP)
    2800,   // Lv 6
    4000,   // Lv 7
    5600,   // Lv 8 (+1 MP)
    7600,   // Lv 9
    10000,  // Lv 10 (+1 MP)
  ];

  /// Mastery levels that grant +1 Milestone Point upon reaching
  static const List<int> mpAwardLevels = [2, 5, 8, 10];

  /// B2B contract cash bonus per Industry Mastery level (+8% per level, max +80%)
  static const double b2bBonusPerLevel = 0.08;

  /// Raw material discount per Industry Mastery level (+1.5% per level, max +15%)
  static const double materialDiscountPerLevel = 0.015;
}

// ==================================================
// B2B CORPORATE CONTRACTS & STANDING (PHASE 2 & 9A)
// ==================================================

/// Configuration for B2B corporate contracts, standing levels, and reputation rewards
class B2BContractConstants {
  /// Base reputation XP awarded for completing a Retail contract (was 75)
  static const int retailContractRepReward = 10;

  /// Base reputation XP awarded per product line in a Manufacturing contract (was 30)
  static const int manufacturingContractRepRewardPerLine = 3;

  /// Base corporate contract completion bounty scaling with factory tier to provide early capitalization
  static double getBaseContractBounty(int factoryTier) {
    switch (factoryTier) {
      case 1:
        return 800.0;
      case 2:
        return 8500.0;
      case 3:
        return 22000.0;
      case 4:
        return 60000.0;
      case 5:
        return 165000.0;
      default:
        return 165000.0 + (factoryTier - 5) * 50000.0;
    }
  }

  /// Retail contract price multiplier
  static const double retailMultiplier = 2.5;

  /// Manufacturing contract price multiplier
  static const double manufacturingMultiplier = 1.5;

  /// Reputation XP thresholds required for each corporate standing level
  static const int level1Threshold = 100;  // Partner (~10 contracts)
  static const int level2Threshold = 500;  // Preferred Vendor (~50 contracts)
  static const int level3Threshold = 2000; // Strategic Alliance (~200 contracts)
  static const int level4Threshold = 5000; // Executive Partner (~500 contracts)

  /// Shortened refill cooldown when player manually dismisses an available contract
  static const int dismissRefillSeconds = 30;

  /// Base B2B contract slots per Factory Tier (T1=0, T2=1, T3=3, T4=5, T5=6)
  static int getBaseSlotsForTier(int factoryTier) {
    switch (factoryTier) {
      case 1:
        return 0;
      case 2:
        return 1;
      case 3:
        return 3;
      case 4:
        return 5;
      case 5:
      default:
        return factoryTier >= 5 ? 6 : 0;
    }
  }

  /// Base contract refill cooldown in seconds per Factory Tier
  static int getBaseRefillSecondsForTier(int factoryTier) {
    switch (factoryTier) {
      case 1:
        return 0;
      case 2:
        return 180;
      case 3:
        return 120;
      case 4:
        return 60;
      case 5:
      default:
        return factoryTier >= 5 ? 30 : 0;
    }
  }
}

// ==================================================
// PRESTIGE & INITIAL PUBLIC OFFERING (PHASE 5)
// ==================================================

/// Configuration for Prestige / IPO progression and perks
class PrestigeConstants {
  /// Base Net Worth threshold required to take Production.INC public
  static const double ipoNetWorthThreshold = 1000000.0;

  /// Maximum dynamic Net Worth threshold for repeat IPOs (prevents Phase 4 soft-lock)
  static const double ipoMaxNetWorthThreshold = 10000000.0;

  /// Minimum Factory Tier required to initiate an IPO
  static const int ipoMinFactoryTier = 4;

  /// Dollars of Net Worth per Golden Share scaling unit ($1M)
  static const double goldenShareNetWorthUnit = 1000000.0;

  /// Dollars of Run Revenue per Golden Share scaling unit ($1M)
  static const double goldenShareRevenueUnit = 1000000.0;

  /// Global production speed multiplier boost per lifetime Golden Share (+3% per share)
  static const double speedBoostPerGoldenShare = 0.03;

  /// Maximum permanent production speed multiplier from Golden Shares (2.5x at 50 shares)
  static const double maxPrestigeSpeedMultiplier = 2.5;

  /// Startup cash granted when Angel Seed Capital perk is active
  static const double angelSeedCapitalAmount = 2500.0;

  /// Shipping speed multiplier applied when Quantum Warp Dispatch perk is active
  static const double quantumWarpSpeedBonus = 1.25;

  // Perk IDs
  static const String perkInstantMachines = 'instant_machines';
  static const String perkPrototypeBlueprints = 'prototype_blueprints';
  static const String perkAngelSeedCapital = 'angel_seed_capital';
  static const String perkQuantumWarpDispatch = 'quantum_warp_dispatch';
}

