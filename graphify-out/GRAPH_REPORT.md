 # Graph Report - Game1  (2026-10-15)

## Corpus Check
- 177 files · ~227,656 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 13 file(s) not represented in the graph (top: (none) 12, .config 1)

## Summary
- 3024 nodes · 3598 edges · 179 communities (142 shown, 37 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Production Engine & Economy
- Game Balance & Constants
- State Ledger & Persistence
- SQLite Migrations & Storage
- Domain Models & Enums
- Sprint 1.5 Automation Summary
- V.1.5 Hub
- Release & Signing Pipeline
- Automation UI & Machine Config
- Automation UI & Machine Config
- Database Probes & Audit
- Economy Balance Simulation Tes Hub
- Item Cards & Staging UI
- Settings & Diagnostics UI
- Game Data Hub
- Widget Consolidation History
- Common UI Components
- Database Architecture Specs
- Todo Industry Standards Hub
- Buy Materials Decomposition Su Hub
- Factory Tier Card Hub
- Sales Hub & Contracts
- Auto Build Batch Throughput Te Hub
- Testing Setup Hub
- Release Preparation And Cleanu Hub
- Readme Production Hub
- Database Architecture Specs
- Game Icon Hub
- Control Screen Split Implement Hub
- Unlock Persistence Hub
- Tier Content Widget Hub
- Build Products Screen Hub
- Control Screen Hub
- Industry Standards Report Hub
- Tier Expansion Success Hub
- Item Cards & Staging UI
- Bug Fix Auto Buy Unlock Hub
- Retail Machine Test Hub
- Google Play Beta Release Notes Hub
- Future Plans Hub
- Product Card Hub
- Widget Consolidation Success Hub
- Bug Fix Unlock Display Hub
- Game Dialog Hub
- Product Unlock Service Hub
- Shipping Manifest Drawer Hub
- Phase12 Verification Results Hub
- Version Management Hub
- Production Status Widget Hub
- Widget Structure Hub
- Production Status Panel Hub
- Readme Hub
- Lazy Tab Loader Hub
- System Check Results Hub
- Icon Design Roadmap Hub
- Main Hub
- Icon Design Roadmap Hub
- Tier Expansion Panel Hub
- Phase5 Prestige Ipo Test Hub
- Lazy Indexed Stack Hub
- Main Game Screen Hub
- Checklist Hub
- Shipping Manifest Tray Hub
- Performance Optimization Test Hub
- Message Display Hub
- Production Engine & Economy
- Auto Sell Log Entry Hub
- Buy Materials Screen Hub
- SQLite Migrations & Storage
- Refactoring Summary Hub
- Bug Analysis Unlock Issue Hub
- Prestige Card Hub
- Changelog Hub
- Changelog Hub
- Machine Builder Hub
- Order Card Hub
- Bug Fix Duplicate Id And Save  Hub
- Machine Buyer Hub
- Deconstruction Bay Card Hub
- Phase4 Rnd Lab Test Hub
- Ui Settings Provider Hub
- Context Hub
- Bug Report Auto Build Material Hub
- Responsive Utils Hub
- Auto Sell Preview Hub
- Main Menu Screen Hub
- Shipping Screen Hub
- Ui Scale Wrapper Hub
- Automation UI & Machine Config
- Financial Status Display Hub
- Quick Fix Summary Hub
- Build Speed Minimum Floor Hub
- Build Products Screen Hub
- Manifest Hub
- Api Documentation Hub
- Development Guide Hub
- Development Guide Hub
- Bug Fix Auto Build Material Le Hub
- Quantity Selector Button Hub
- Api Documentation Hub
- Development Guide Hub
- Development Guide Hub
- Development Guide Hub
- Documentation Index Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Grouped Production Item Hub
- Phase12 Selling Automation Tes Hub
- Responsive Viewport Matrix Tes Hub
- Api Documentation Hub
- Api Documentation Hub
- Development Guide Hub
- Readme Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Changelog Hub
- Api Documentation Hub
- Api Documentation Hub
- Development Guide Hub
- Development Guide Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Changelog Hub
- Api Documentation Hub
- Api Documentation Hub
- Development Guide Hub
- Readme Hub
- Readme Hub
- Refactoring Summary Hub
- Bug Fix Auto Build Material Le Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Todo Sep 23 Hub
- Settings & Diagnostics UI
- Industry Standards Report Hub
- Industry Standards Report Hub
- Tier Expansion Success Hub
- Readme Hub
- Game Icon Test Hub
- Phase13 Lazy Load And Rnd Gate Hub
- Changelog Hub
- Industry Standards Report Hub
- Tier Expansion Success Hub
- Test Db Init Hub
- Machine Buyer Test Hub
- Test Utils Hub
- Changelog Hub
- Changelog Hub
- Gemini Hub
- Domain Models & Enums
- Domain Models & Enums

## God Nodes (most connected - your core abstractions)
1. `ProductionGameService` - 38 edges
2. `[2.0.0] - 2026-09-27` - 15 edges
3. `V1.5.0 - QUICK SUMMARY FOR BETA RELEASE` - 15 edges
4. `Changelog` - 14 edges
5. `🎨 Production.INC — Icon Asset Design Roadmap & Batch Production Guide (`ICON_DESIGN_ROADMAP.md`)` - 13 edges
6. `Control Screen Nested Sections - Implementation Summary` - 13 edges
7. `Production.INC - Version 1.5.0 Beta Release Summary` - 13 edges
8. `🎨 Production.INC — Icon Asset Design Roadmap & Batch Production Guide (`ICON_DESIGN_ROADMAP.md`)` - 13 edges
9. `Buy Materials Screen Decomposition - Complete Success! 🎉` - 12 edges
10. `Industry Standards Compliance Report - Production.INC Flutter Game` - 12 edges

## Surprising Connections (you probably didn't know these)
- `build` --references--> `ProductionGameService`  [EXTRACTED]
  lib/screens/buy_materials_screen.dart → lib/services/production_game_service.dart
- `_startTimer` --references--> `ProductionGameService`  [EXTRACTED]
  lib/screens/buy_materials_screen.dart → lib/services/production_game_service.dart
- `build` --references--> `ProductionGameService`  [EXTRACTED]
  lib/screens/control_screen.dart → lib/services/production_game_service.dart
- `_buildUiScaleSection` --references--> `UiSettingsProvider`  [EXTRACTED]
  lib/screens/settings_screen.dart → lib/providers/ui_settings_provider.dart
- `_AutoBuyStatusWidgetState` --references--> `ProductionGameService`  [EXTRACTED]
  lib/screens/buy_materials_screen.dart → lib/services/production_game_service.dart

## Import Cycles
- None detected.

## Communities (179 total, 37 thin omitted)

### Community 0 - "Production Engine & Economy"
Cohesion: 0.01
Nodes (226): activeShipping, activeTasks, _addCompletedProductionsToInventory, addMaterialToInventory, addMoney, addProductToInventory, _addRevenueWithOverflowProtection, addToManifest (+218 more)

### Community 1 - "Game Balance & Constants"
Cohesion: 0.01
Nodes (140): activeSaveIntervalSeconds, angelSeedCapitalAmount, AppColors, AutoBuildConstants, AutoBuyConstants, B2BContractConstants, backgroundSaveIntervalSeconds, basicPartsMaxProfitMargin (+132 more)

### Community 2 - "State Ledger & Persistence"
Cohesion: 0.02
Nodes (82): activeProductions, activeShippingOrders, autoBuildEnabled, autoBuildMachinesOwned, autoBuildPriorityOrder, autoBuildProductCapacity, autoBuildThroughputLevel, autoBuyEnabled (+74 more)

### Community 3 - "SQLite Migrations & Storage"
Cohesion: 0.02
Nodes (81): _backupDatabaseName, _buildGameStateMap, _createDatabaseBackup, _createTables, _database, _databaseVersion, _dirtyTables, dispose (+73 more)

### Community 4 - "Domain Models & Enums"
Cohesion: 0.02
Nodes (82): allowedProductLevels, autoBuyCapacityLimit, baseShippingTimeSeconds, branch, buyPrice, calculateShippingTime, calculateTotalShippingTime, canFulfill (+74 more)

### Community 5 - "Sprint 1.5 Automation Summary"
Cohesion: 0.05
Nodes (43): 1️⃣ Auto-Buy Machines (Oct 8-9), 2️⃣ Auto-Build Machines (Oct 9-10), 3️⃣ Control Screen Redesign (Oct 11), 🏁 BOTTOM LINE, 📊 BY THE NUMBERS, 🎊 CELEBRATION POINTS, Core Value, 🎯 CRITICAL TESTING AREAS (+35 more)

### Community 6 - "V.1.5 Hub"
Cohesion: 0.05
Nodes (42): 1. Auto-Buy Machine System ⭐, 2. Auto-Build Machine System ⭐⭐, 3. Control Screen Redesign 🎨, Better Visual Feedback, Bug #1: Auto-Build Material Leak 🔴 CRITICAL, Bug #2: Unlock Display Issue 🟡 HIGH, Bug #3: Auto-Buy/Build Not Triggering Unlocks 🟡 HIGH, Bug #4: Duplicate ID Generation 🟡 MEDIUM (+34 more)

### Community 7 - "Release & Signing Pipeline"
Cohesion: 0.05
Nodes (41): Alternative: App Bundle (Recommended), App Signing, Beta Testing Configuration, Build Configuration, Build Information, Build Process, 📱 BUILD & SIGNING, ✅ CODE & BUILD (+33 more)

### Community 8 - "Automation UI & Machine Config"
Cohesion: 0.05
Nodes (35): ProductLevel, _batchSize, build, _buildBulkButton, _buildDispatchRulesSection, _buildLiveQueueCard, _buildMinimumReserveSubSection, _buildProductRow (+27 more)

### Community 9 - "Automation UI & Machine Config"
Cohesion: 0.05
Nodes (39): accentColor, autoBuild, autoBuy, autoSell, build, canBuy, canDecreaseCapacity, canIncreaseCapacity (+31 more)

### Community 10 - "Database Probes & Audit"
Cohesion: 0.05
Nodes (37): activeCount, activeOrderIds, activeOrders, allHistoryItems, allOrderItems, _analyzeTransactionFlow, autoBuyOwned, autoSellOwned (+29 more)

### Community 11 - "Economy Balance Simulation Tes Hub"
Cohesion: 0.05
Nodes (38): _activeTargetContractId, archetype, b2bContractsCompleted, _checkIntegrityProbes, _contractAdvancesArchetype, detectedBugs, finalCash, finalNetWorth (+30 more)

### Community 12 - "Item Cards & Staging UI"
Cohesion: 0.05
Nodes (35): build, _buildActionButtons, _buildBuildMaterialsSection, _buildBuildQuantityButtons, _buildBuyButtons, _buildHeader, _buildManifestControls, _buildManifestShortcutButton (+27 more)

### Community 13 - "Settings & Diagnostics UI"
Cohesion: 0.05
Nodes (36): _addDevGoldenShares, _addDevMoney, _addDevRP, _boostDevReputation, build, _buildAppSettingsSection, _buildBatteryOptimizationSection, _buildDevControl (+28 more)

### Community 14 - "Game Data Hub"
Cohesion: 0.05
Nodes (34): corporateClients, factoryTiers, fleetTiers, GameData, getBasicPartsProducts, getComplexProducts, getCorporateClient, getFactoryTier (+26 more)

### Community 15 - "Widget Consolidation History"
Cohesion: 0.06
Nodes (35): **After:**, **After:**, **After:**, **🏗️ Architecture Improvements**, **Before:**, **Before:**, **Before:**, **Code Reduction:** (+27 more)

### Community 16 - "Common UI Components"
Cohesion: 0.06
Nodes (30): AnimatedExpandIcon, _AnimatedExpandIconState, _animationController, backgroundColor, borderColor, build, child, color (+22 more)

### Community 17 - "Database Architecture Specs"
Cohesion: 0.06
Nodes (32): active_productions, active_shipping_orders, Automatic Backup, Backup and Recovery, build_quantity_preferences, buy_quantity_preferences, Core Tables, Data Integrity (+24 more)

### Community 18 - "Todo Industry Standards Hub"
Cohesion: 0.06
Nodes (32): API Deprecation, Breaking Changes & Test Failures (Oct 8, 2025), Build Optimization, CI/CD Pipeline, Code Quality, Completion Checklist:, 🚨 CRITICAL PRIORITY (Fix Immediately), Definition of Done: (+24 more)

### Community 19 - "Buy Materials Decomposition Su Hub"
Cohesion: 0.06
Nodes (32): 1. **ScreenHeader** (`lib/widgets/screen_header.dart`) ⭐⭐⭐, 2. **MoneyDisplay** (`lib/widgets/money_display.dart`) ⭐⭐, 3. **BuyMaterialCard** (`lib/widgets/buy_material_card.dart`) ⭐⭐, 4. **QuantitySelectorButton** (`lib/widgets/quantity_selector_button.dart`) ⭐⭐⭐, After Decomposition, Architecture Benefits, Before Decomposition, Buy Materials Screen Decomposition - Complete Success! 🎉 (+24 more)

### Community 20 - "Factory Tier Card Hub"
Cohesion: 0.08
Nodes (24): CorporateContract, build, _buildClientChip, ClientReputationBar, gameService, build, contract, CorporateContractCard (+16 more)

### Community 21 - "Sales Hub & Contracts"
Cohesion: 0.06
Nodes (25): _areAllTiersExpanded, _b2bSubTabController, build, _buildAutoShipToggles, _buildB2BContractsTab, _buildCompletedDispatchCard, _buildContractCard, _buildContractList (+17 more)

### Community 22 - "Auto Build Batch Throughput Te Hub"
Cohesion: 0.13
Nodes (11): main, main, main, main, main, main, main, main (+3 more)

### Community 23 - "Testing Setup Hub"
Cohesion: 0.07
Nodes (28): 1. Comprehensive Widget Test (RESOLVED), 1. Database Setup, 2. Database Factory Initialization (RESOLVED), 2. Resource Cleanup, 3. Test Data, 3. Unlock System Test (RESOLVED), 4. Async Operations, All Tests (+20 more)

### Community 24 - "Release Preparation And Cleanu Hub"
Cohesion: 0.07
Nodes (29): 100% Offline Architecture Invariant (External OS-Delegated Intent Hand-off):, 1.1 Secret Redeem Code System (`888888`) & Dev Tools Transfer to Settings, 1.2 Lazy-Loading Architecture for Settings Screen (Memory & Battery Optimization), 1.3 Debug Constants & Logging Sanitization, 1.4 Main Menu Community Integration: External Discord Redirect (100% Offline Preservation), 2.1 Launcher Icon Generation (Android & Web), 2.2 In-Game Icon Assets Integration (Roadmap Batches 1–8), 3.1 Android Build & Release Configuration (+21 more)

### Community 25 - "Readme Production Hub"
Cohesion: 0.07
Nodes (27): Adding New Products, 🚀 Advanced Features, 🏭 Advanced Production Features, Available Build Scripts, Build for Release, Current Features (v1.4.19), 🔧 Development & Build, Development Setup (+19 more)

### Community 26 - "Database Architecture Specs"
Cohesion: 0.07
Nodes (26): 1. Enhanced Migration System, 2. Automatic Schema Verification, 3. Manual Fix Tools, 4. Developer UI Controls, 5. Auto-Build Status Display Enhancement, Automatic Fix on Open, Console Log Examples, Database Schema Fix - Auto-Buy Column Missing Issue (+18 more)

### Community 27 - "Game Icon Hub"
Cohesion: 0.08
Nodes (23): assetPath, build, _buildFallbackEmoji, fallbackEmoji, fit, _fleetAssetMap, forBadge, forFleet (+15 more)

### Community 28 - "Control Screen Split Implement Hub"
Cohesion: 0.08
Nodes (25): 1. `lib/screens/control_screen.dart`, 2. `lib/screens/main_game_screen.dart`, Bottom Navigation Structure (5 tabs), Code Quality, Conclusion, Control Screen Nested Sections - Implementation Summary, Date, Features (+17 more)

### Community 29 - "Unlock Persistence Hub"
Cohesion: 0.08
Nodes (25): 1. Unlock Detection, 2. Automatic Unlock Checking, 3. Persistence Flow, 4. Database Schema, 5. Key Components, After Restart, Benefits, Example: Battery and Solar Cells (+17 more)

### Community 30 - "Tier Content Widget Hub"
Cohesion: 0.08
Nodes (19): build, emojiSize, fontSize, items, OrderItemsList, verticalPadding, actions, build (+11 more)

### Community 31 - "Build Products Screen Hub"
Cohesion: 0.08
Nodes (21): _areAllTiersExpanded, build, _buildAutoBuildStatusWithControls, _buildFilterChip, _buildIndustryBranchFilterBar, _buildModalAddProductChip, _buildModalPriorityItem, _buildPinnedProductChip (+13 more)

### Community 32 - "Control Screen Hub"
Cohesion: 0.08
Nodes (15): build, _buildMachineControlsSection, _buildMachinesSection, _buildPrestigeSection, _buildRnDLabSection, _buildRnDSubTabButton, _buildSectionButton, _buildSettingsAccessSection (+7 more)

### Community 33 - "Industry Standards Report Hub"
Cohesion: 0.08
Nodes (25): 4. **Production Logging Issues** - HIGH, 5. **Dependency Management** - HIGH, 6. **CI/CD Pipeline Missing** - HIGH, Analysis Results:, Architecture Assessment:, 🔍 Code Quality Details, ✅ **Code Quality Fundamentals (7/10)**, ✅ **Comprehensive Documentation (9/10)** (+17 more)

### Community 34 - "Tier Expansion Success Hub"
Cohesion: 0.08
Nodes (25): After, Before, Code Quality, Code Quality Improvements, Conclusion, Easy Extensions, Enhanced Design, File Structure (+17 more)

### Community 35 - "Item Cards & Staging UI"
Cohesion: 0.08
Nodes (23): **After Consolidation:**, **🏗️ Architecture Improvements**, **Before Consolidation:**, **Code Reduction:**, **📊 Consolidation Benefits**, 🎯 **CONSOLIDATION COMPLETED SUCCESSFULLY**, **Error Checking:**, **Feature Parity:** (+15 more)

### Community 36 - "Bug Fix Auto Buy Unlock Hub"
Cohesion: 0.08
Nodes (23): 1. Auto-Buy Fix (Line ~868), 2. Auto-Build Fix (Line ~1176), After Fix, Before Fix, Bug Fix: Auto-Buy/Auto-Build Machines Not Triggering Unlocks, Changelog Entry, Changes Made, Code Flow Comparison (+15 more)

### Community 37 - "Retail Machine Test Hub"
Cohesion: 0.13
Nodes (8): main, main, main, main, main, gameService, main, main

### Community 38 - "Google Play Beta Release Notes Hub"
Cohesion: 0.09
Nodes (22): 🤖 AUTOMATION SYSTEM - THE BIGGEST UPDATE YET!, 🐛 Bug Fixes, Bug Reports Should Include:, Core Automation Features, Critical Fixes, Edge Cases, Expected Behavior, 🎯 Feedback We Need (+14 more)

### Community 39 - "Future Plans Hub"
Cohesion: 0.09
Nodes (23): 📦 Delivered Features & Architecture, 📦 Delivered Features & Architecture, 📦 Delivered Features & Architecture, 📦 Delivered Features & Architecture, 📦 Delivered Features & Architecture, 🎯 Objective & Outcome, 🎯 Objective & Outcome, 🎯 Objective & Outcome (+15 more)

### Community 40 - "Product Card Hub"
Cohesion: 0.09
Nodes (21): actionButton, availableMaterials, build, buildableQuantity, _buildHeader, _buildLockedCard, _buildMaterialsSection, _buildQuantitySelector (+13 more)

### Community 41 - "Widget Consolidation Success Hub"
Cohesion: 0.09
Nodes (21): 1. **FinancialStatusDisplay** - Combined 2 widgets into 1 🔥, 2. **OrderCard** - Combined 2 widgets into 1 🚀, 3. **File Cleanup** - Removed empty/unused files ✨, Applied to Screens, **Architecture Benefits:**, **Buy Materials Screen:**, **Code Reduction:**, **Compilation Status:** (+13 more)

### Community 42 - "Bug Fix Unlock Display Hub"
Cohesion: 0.09
Nodes (21): Bug Fix Summary: Newly Unlocked Items Not Showing in Build Section, Conclusion, Files Changed, How to Verify the Fix, Impact Analysis, Issue Description, Manual Testing Steps, Multiple State Changes (+13 more)

### Community 43 - "Game Dialog Hub"
Cohesion: 0.10
Nodes (20): Product, build, _buildActions, _buildContent, _buildStatRow, _buildTitle, cancelText, confirmation (+12 more)

### Community 44 - "Product Unlock Service Hub"
Cohesion: 0.10
Nodes (16): _checkBasicPartsUnlockConditions, _checkComplexPartsUnlockConditions, _checkIntermediatePartsUnlockConditions, _checkRetailProductsUnlockConditions, clearCache, _generateGameStateHash, getAllUnlockedProducts, getTierProgressString (+8 more)

### Community 45 - "Shipping Manifest Drawer Hub"
Cohesion: 0.11
Nodes (12): AutoSellStatusCard, build, onOpenSetup, build, _buildPayloadBadge, FleetUpgradeCard, gameService, build (+4 more)

### Community 46 - "Phase12 Verification Results Hub"
Cohesion: 0.10
Nodes (20): 1. 200-Tick Concurrency Stress Test, 1. 🔄 Cross-System Pipeline Harmonization Matrix, 2. ⚡ Adversarial Concurrency & Stress Testing, 2. Extreme Resource Starvation Edge Case, 3. Megafactory Tier 4 Scale Stress Test, 3. 📱 Responsive UI Layout & Zero-Overflow Audit, 4. 🗂️ Full Repository Test Suite Modernization, 4. SQLite Cold-Boot Database Reload (v13 Migration) (+12 more)

### Community 47 - "Version Management Hub"
Cohesion: 0.10
Nodes (19): 1. `pubspec.yaml`, 2. `android/app/build.gradle.kts`, Automation Opportunities, Common Issues and Solutions, Current Version: `1.4.14+14`, Files That Must Stay Synchronized, Future Improvements:, Issue: Build Number Conflicts (+11 more)

### Community 48 - "Production Status Widget Hub"
Cohesion: 0.11
Nodes (17): build, _buildCollapsedView, _buildExpandedView, _buildGroupedProductionItem, _buildHeader, currentProgress, earliestStartTime, GroupedProduction (+9 more)

### Community 49 - "Widget Structure Hub"
Cohesion: 0.11
Nodes (18): After Refactoring, Before Refactoring, Benefits of This Structure, BuildProductsScreen Responsibilities, Child Widget Responsibilities, Current Implementation, Data Flow, Future Implementation (with TierExpansionPanel) (+10 more)

### Community 50 - "Production Status Panel Hub"
Cohesion: 0.11
Nodes (17): activeCount, build, createState, currentProgress, earliestStartTime, gameService, GroupedProduction, _groupProductionTasks (+9 more)

### Community 51 - "Readme Hub"
Cohesion: 0.11
Nodes (18): 🏭 1. Factory Tiers & Expansion Licensing, 🌐 2. Three Industry Branches & Dynamic Catalog, 🤖 3. Full-Spectrum Automation Engine, 🚚 4. Commercial Logistics & Shipping Manifest, 🧪 5. R&D Laboratory & Technology Tree, 🌟 6. Prestige / Initial Public Offering (IPO), Building for Release, 🎮 Core Game Systems (Version 2.0) (+10 more)

### Community 52 - "Lazy Tab Loader Hub"
Cohesion: 0.12
Nodes (14): build, builder, _checkActivation, controller, createState, didChangeDependencies, didUpdateWidget, dispose (+6 more)

### Community 53 - "System Check Results Hub"
Cohesion: 0.11
Nodes (17): 1. Database Integrity Check Script, 2. Bug Analysis Documentation, 3. Fix Documentation, Additional Tools Created, Conclusion, Files Modified, Fixed Code, ✅ Found Critical Bug in Auto-Build System (+9 more)

### Community 54 - "Icon Design Roadmap Hub"
Cohesion: 0.11
Nodes (18): 1. Canvas & Export Specs, 1. `pubspec.yaml` Asset Registration & `flutter_svg`, 2. Backward-Compatible `GameIcon` Widget, 2. Suggested Directory Structure, 3. Industry Branch Color Coding Guide, 📦 Batch 1: Core Foundation — Raw Materials & Starter Parts (Priority: ★★★★★), ⚙️ Batch 2: Factory Machinery & Logistics Fleet (Priority: ★★★★★), 📺 Batch 3: Tier 2 Intermediates & Early Retail (Priority: ★★★★☆) (+10 more)

### Community 55 - "Main Hub"
Cohesion: 0.12
Nodes (10): build, createState, didChangeAppLifecycleState, dispose, _gameService, initState, main, ProductionIncApp (+2 more)

### Community 56 - "Icon Design Roadmap Hub"
Cohesion: 0.11
Nodes (18): 1. Canvas & Export Specs, 1. `pubspec.yaml` Asset Registration & `flutter_svg`, 2. Backward-Compatible `GameIcon` Widget, 2. Suggested Directory Structure, 3. Industry Branch Color Coding Guide, 📦 Batch 1: Core Foundation — Raw Materials & Starter Parts (Priority: ★★★★★), ⚙️ Batch 2: Factory Machinery & Logistics Fleet (Priority: ★★★★★), 📺 Batch 3: Tier 2 Intermediates & Early Retail (Priority: ★★★★☆) (+10 more)

### Community 57 - "Tier Expansion Panel Hub"
Cohesion: 0.11
Nodes (16): backgroundColor, badge, build, child, contentBuilder, createState, didUpdateWidget, _expanded (+8 more)

### Community 58 - "Phase5 Prestige Ipo Test Hub"
Cohesion: 0.11
Nodes (16): autoBuildMachinesOwned, autoBuyMachinesOwned, createTestState, factoryTier, fleetTier, goldenShares, lifetimeGoldenShares, lifetimeRevenue (+8 more)

### Community 59 - "Lazy Indexed Stack Hub"
Cohesion: 0.12
Nodes (13): _activated, alignment, build, builders, createState, didUpdateWidget, index, initState (+5 more)

### Community 60 - "Main Game Screen Hub"
Cohesion: 0.12
Nodes (10): build, createState, _currentIndex, dispose, initialIndex, initState, MainGameScreen, _MainGameScreenState (+2 more)

### Community 61 - "Checklist Hub"
Cohesion: 0.12
Nodes (17): 1.1 Android Signing & Production Build Packaging, 1.2 Store Listing Visual Assets & Media, 1.3 Store Listing Copywriting, 1.4 Git Branch Merge & Final Release Tag, 1. 📱 Google Play Target SDK & Android Platform Baseline, 2. 📦 Flutter Dependencies & Security Advisory Audit, 3. 🛡️ Google Play Policy & Data Safety Quarterly Sanity Check, 4. 📊 Android Vitals & Quality Review (Play Console) (+9 more)

### Community 62 - "Shipping Manifest Tray Hub"
Cohesion: 0.14
Nodes (6): build, ShippingManifestTray, main, testDbName, main, main

### Community 63 - "Performance Optimization Test Hub"
Cohesion: 0.12
Nodes (6): main, main, main, testDbName, main, main

### Community 64 - "Message Display Hub"
Cohesion: 0.12
Nodes (16): build, _buildEmptyMessage, _buildWelcomeCard, empty, extraText, icon, iconColor, iconSize (+8 more)

### Community 65 - "Production Engine & Economy"
Cohesion: 0.12
Nodes (15): addContractForTest, addDummyShippingOrderForTest, calculateContractShippingTimeForTest, fastForwardScheduledContractRefills, fastForwardSimulation, generateManufacturingContractForTest, generateNewContractForTest, generateRetailContractForTest (+7 more)

### Community 66 - "Auto Sell Log Entry Hub"
Cohesion: 0.12
Nodes (12): actionType, AutoSellLogEntry, clientOrBatchName, copyWith, fromJson, id, items, timestamp (+4 more)

### Community 67 - "Buy Materials Screen Hub"
Cohesion: 0.13
Nodes (10): _AutoBuyStatusWidget, _AutoBuyStatusWidgetState, build, _buildStatusItem, BuyMaterialsScreen, _countdownTimer, createState, dispose (+2 more)

### Community 68 - "SQLite Migrations & Storage"
Cohesion: 0.15
Nodes (5): main, main, main, testDbName, main

### Community 69 - "Refactoring Summary Hub"
Cohesion: 0.12
Nodes (15): 1. **Improved Maintainability**, 2. **Reusability**, 3. **Better Testing**, 4. **Improved Code Organization**, Benefits, Build Products Screen Refactoring Summary, File Structure, **GroupedProduction** class (+7 more)

### Community 70 - "Bug Analysis Unlock Issue Hub"
Cohesion: 0.12
Nodes (15): Bug Analysis: Newly Unlocked Items Not Showing in Build Section, Final Analysis: The ProductUnlockService Cache Issue, Hypothesis 1: Cache Invalidation Issue, Hypothesis 2: State Update Timing, Hypothesis 3: Build Screen Filter Logic Issue, Issue Description, Key Data Structures, Let Me Check The Actual Bug (+7 more)

### Community 71 - "Prestige Card Hub"
Cohesion: 0.12
Nodes (15): build, _buildAssetTile, _buildIpoLaunchpadCard, _buildMetricStat, _buildPerkCard, _buildPrestigeHeaderBanner, _buildPrototypeShowcase, _buildVenturePerksSection (+7 more)

### Community 72 - "Changelog Hub"
Cohesion: 0.13
Nodes (14): [1.4.0] - 2025-06-29, [1.4.1] - 2025-06-30, [1.4.2] - 2025-07-01, [1.4.3] - 2025-07-02, [1.4.4] - 2025-07-03, [1.4.5] - 2025-07-04, 🔧 Advanced Components - Phase 2, 🔧 Build Products Screen Fixes (+6 more)

### Community 73 - "Changelog Hub"
Cohesion: 0.13
Nodes (15): [2.0.0] - 2026-09-27, 🚀 MAJOR RELEASE: Version 2.0 (v2.0 Major Update), 🚚 Phase 10: Logistics Fleet Overhaul, 🛒 Phase 11: Commercial Dispatch Manifest (Bulk Cart), 🛡️ Phase 12: Comprehensive System Quality & Integration Verification, 🏭 Phase 1: Factory Tiers & Expansion Licensing, 🚚 Phase 2: B2B Corporate Contracts & Dynamic Logistics, 🔬 Phase 3: New Industry Branches & Complex Recipes (+7 more)

### Community 74 - "Machine Builder Hub"
Cohesion: 0.13
Nodes (12): anyProductBuilt, AutoBuildTickResult, buildsPerMachinePerTick, itemsBuilt, materialsConsumed, performAutoBuildTick, pooledBuildsRemaining, safeBuildsPerMachine (+4 more)

### Community 75 - "Order Card Hub"
Cohesion: 0.13
Nodes (11): build, completedTime, _formatDateTime, items, OrderCard, orderId, OrderStatus, progress (+3 more)

### Community 76 - "Bug Fix Duplicate Id And Save  Hub"
Cohesion: 0.13
Nodes (14): 1. Database Constraint Error, 1. Fixed Duplicate ID Generation, 2. Machine Purchase Save Issue, 2. Made Machine Purchases Await Save Completion, Bug Fix: Duplicate ID Error and Machine Purchase Save Integrity, Files Modified, Impact, Observed Logs (+6 more)

### Community 77 - "Machine Buyer Hub"
Cohesion: 0.14
Nodes (13): AutoBuyTickResult, itemsPurchased, maxPasses, moneyRemaining, moneySpent, passCount, performAutoBuyTick, pooledBuys (+5 more)

### Community 78 - "Deconstruction Bay Card Hub"
Cohesion: 0.15
Nodes (13): build, _buildDeconstructionRow, _buildEmptyInventoryCard, _buildFilterChip, _buildQtyButton, createState, DeconstructionBayCard, _DeconstructionBayCardState (+5 more)

### Community 79 - "Phase4 Rnd Lab Test Hub"
Cohesion: 0.13
Nodes (11): main, createTestState, factoryTier, fleetTier, main, maintenanceWear, money, overclockActive (+3 more)

### Community 80 - "Ui Settings Provider Hub"
Cohesion: 0.15
Nodes (9): defaultScale, _isLoaded, _loadFromPrefs, maxScale, minScale, _prefKey, resetUiScale, setUiScale (+1 more)

### Community 82 - "Context Hub"
Cohesion: 0.15
Nodes (12): 🎮 1. Project Overview, 🏗️ 2. Architecture & File Structure, ⚙️ 3. Core Tech Stack & Dependencies, ⚠️ 4. Critical Engineering Rules & Gotchas, 🎨 5. UI/UX & Design Guidelines, 🧪 6. Testing & Validation Workflow, Production.INC — Agent & Developer Context Guide (`context.md`), 🚨 Rule 1: Database Migrations & Schema Changes (HIGH RISK) (+4 more)

### Community 83 - "Bug Report Auto Build Material Hub"
Cohesion: 0.15
Nodes (13): Conclusion, CRITICAL BUG FOUND: Auto-Build Material Leak, Example Scenario, FOUND IT! Lines 1089-1095, Problem Description, Recommended Fix, Root Cause, The Bug (+5 more)

### Community 84 - "Responsive Utils Hub"
Cohesion: 0.15
Nodes (12): defaultGridSpacing, desktopBreakpoint, getGridColumnCount, getHeaderPadding, getScreenPadding, isCompact, isDesktop, isTablet (+4 more)

### Community 85 - "Auto Sell Preview Hub"
Cohesion: 0.17
Nodes (10): actionType, AutoSellActionType, AutoSellNextAction, clientOrBatchName, estimatedRevenue, estimatedTransitSeconds, isReady, stagedItems (+2 more)

### Community 86 - "Main Menu Screen Hub"
Cohesion: 0.17
Nodes (7): build, _buildMenuButton, discordInviteUrl, launchDiscordIntent, MainMenuScreen, _showAboutDialog, _showInstructionsDialog

### Community 87 - "Shipping Screen Hub"
Cohesion: 0.21
Nodes (8): build, _buildFleetDispatchTab, createState, _displayLimit, ShippingHistoryView, _ShippingHistoryViewState, ShippingScreen, ProductionGameService

### Community 88 - "Ui Scale Wrapper Hub"
Cohesion: 0.17
Nodes (7): AutoSellSetupSheet, build, show, build, child, scale, UiScaleWrapper

### Community 89 - "Automation UI & Machine Config"
Cohesion: 0.17
Nodes (11): GameCard, GameProgressIndicator, QuantitySelector, GameDialog, ItemCard, AutoBuildMachineCard, AutoBuyMachineCard, AutoSellMachineCard (+3 more)

### Community 90 - "Financial Status Display Hub"
Cohesion: 0.17
Nodes (10): backgroundColor, build, _buildMoneyOnlyDisplay, _buildPortfolioDisplay, _calculatePortfolioValue, FinancialDisplayMode, FinancialStatusDisplay, gameService (+2 more)

### Community 91 - "Quick Fix Summary Hub"
Cohesion: 0.18
Nodes (10): Bug Fix Summary, Changed File, Documentation, Impact, Issue, Root Cause, Solution, Testing (+2 more)

### Community 92 - "Build Speed Minimum Floor Hub"
Cohesion: 0.18
Nodes (10): Build Speed Multiplier - Minimum Time Floor, Examples, Files Modified, Impact, Problem, Solution, Summary, Testing (+2 more)

### Community 93 - "Build Products Screen Hub"
Cohesion: 0.24
Nodes (8): BuildProductsScreen, _BuildProductsScreenState, SellProductsScreen, _SellProductsScreenState, ProductionStatusPanel, _ProductionStatusPanelState, TierExpansionPanel, _TierExpansionPanelState

### Community 94 - "Manifest Hub"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 95 - "Api Documentation Hub"
Cohesion: 0.20
Nodes (10): Database Architecture, Game Persistence Service, `_loadActiveProductions(Database db) → List<ProductionTask>`, `_loadActiveShippingOrders(Database db) → List<ShippingOrder>`, `_loadMaterials(Database db) → Map<String, int>`, `_loadProducts(Database db) → Map<String, int>`, `_loadQuantityPreferences(Database db) → ({build, buy, sell})`, `_loadShippingHistory(Database db) → List<ShippingHistory>` (+2 more)

### Community 96 - "Development Guide Hub"
Cohesion: 0.20
Nodes (10): Build Script Example, Deployment Scripts, Post-Release, Pre-Release, Release Build, Release Checklist, Release Process, Version Format (+2 more)

### Community 97 - "Development Guide Hub"
Cohesion: 0.20
Nodes (10): Common Debug Scenarios, Dart DevTools, Database Performance, Debug Tools, Debugging and Profiling, Flutter Inspector, Performance Profiling, Production Queue Issues (+2 more)

### Community 98 - "Bug Fix Auto Build Material Le Hub"
Cohesion: 0.20
Nodes (10): Example Scenario, Files Changed, Impact, Issue Summary, Prevention, Problem Description, Related Issues, Root Cause (+2 more)

### Community 99 - "Quantity Selector Button Hub"
Cohesion: 0.20
Nodes (8): build, canAfford, cost, isSelected, label, onPressed, quantity, QuantitySelectorButton

### Community 100 - "Api Documentation Hub"
Cohesion: 0.22
Nodes (9): Core Models (`game_models.dart`), Game Data Models, Game State (`game_state.dart`), GameState, Material, Product, ProductionTask, ProductLevel Enum (+1 more)

### Community 101 - "Development Guide Hub"
Cohesion: 0.22
Nodes (9): Avoid Unnecessary Saves, Caching Strategies, Database Performance, Implement Proper Keys, Performance Best Practices, Use Builder Widgets for Scope Isolation, Use Const Constructors, Use Transactions for Multiple Operations (+1 more)

### Community 102 - "Development Guide Hub"
Cohesion: 0.22
Nodes (9): Class Documentation, Class Structure, Coding Standards, Dart Style Guide, Documentation Standards, File Organization, Linting & Coding Standards Compliance, Method Documentation (+1 more)

### Community 103 - "Development Guide Hub"
Cohesion: 0.22
Nodes (9): Integration Tests (`integration_test/`), Test Examples, Test Structure, Testing Best Practices, Testing Guidelines, Unit Test Example, Unit Tests (`test/`), Widget Test Example (+1 more)

### Community 104 - "Documentation Index Hub"
Cohesion: 0.22
Nodes (9): ⚡ Active Living Documentation, 🚀 Active Project Root Files, 🗄️ Chronological Sprint Archives (`docs/sprints/`), 🧭 Navigation & Maintenance Guide, 📚 Production.Inc — Master Documentation Index, [Sprint 1: Legacy Foundation & Early Development (v1.0 – v1.4)](sprints/01_legacy_v1.0-v1.4/README.md), [Sprint 2: Architecture Decomposition & Industry Standards (v1.4)](sprints/02_standards_refactoring_v1.4/README.md), [Sprint 3: Automation System, Control Screen & Quality Hardening (v1.5)](sprints/03_automation_v1.5/README.md) (+1 more)

### Community 105 - "Todo Sep 23 Hub"
Cohesion: 0.22
Nodes (9): 1. 📦 Android Build Configuration & App Bundle Packaging, 2. 🛡️ Google Play Policy, Privacy & Regulatory Compliance, 3. 🎨 Store Listing Assets & Visual Deliverables, 4. ⚡ Performance, Offline & Crash Safety Audit, 5. 🚀 Staged Rollout & Release Pipeline, 🎯 Objective & Overview, 📋 Phase 13 Core Verification Pillars & Specifications, 🚀 Phase 13: General Final Version 2.0 (v2.0) Publication & Google Play Store Release (📋 Planned) (+1 more)

### Community 106 - "Todo Sep 23 Hub"
Cohesion: 0.22
Nodes (9): 1. 🏷️ Contract Type System: Retail vs Manufacturing, 2. 📦 Lock & Ship Fulfillment Model (No Partial Deliveries), 3. 🔄 New Contract Status: `shipping`, 4. 📊 Multi-Product Manufacturing Orders, 5. 📈 Contract Slot Scaling by Factory Tier, 6. 🚚 Shipping Timer Calculation, 7. 🤖 Per-Type Auto-Ship Toggles, 8. 🖥️ UI Relocation: B2B Tab → Sell Products Screen (+1 more)

### Community 107 - "Todo Sep 23 Hub"
Cohesion: 0.22
Nodes (9): 1. 🏷️ Selling Products Screen: Logistics Fleet Capacity Visibility, 2. 📋 B2B Bulk Requisitions: Auto-Sorting & Lazy-Loaded Archive, 3. ⚙️ Machine Controls: Capacity Uncapping & UI Design Unification, 4. ⚡ Memory Optimization & Garbage Collection Pass (✅ Approved), 5. 🔔 Cross-Screen Logistics Notification Badges (✅ Approved), 🎯 Objective & Overview, 📋 Phase 6 Implementation Checklist, 🛠️ Phase 6: Usability, Ergonomics & Critical System Fixes (✅ Completed) (+1 more)

### Community 108 - "Grouped Production Item Hub"
Cohesion: 0.22
Nodes (6): build, gameService, _getGroupedRemainingTime, _getTierColor, groupedProduction, GroupedProductionItem

### Community 111 - "Api Documentation Hub"
Cohesion: 0.25
Nodes (8): AppColors, EconomicConstants, LimitsConstants, SaveConstants, Structure Overview, TimerConstants, UIConstants & TypographyConstants, UnlockThresholds

### Community 112 - "Api Documentation Hub"
Cohesion: 0.25
Nodes (8): Refactored Save System (v1.4.19), `_saveActiveProductions(DatabaseExecutor txn, GameState state)`, `_saveCoreGameState(DatabaseExecutor txn, GameState state)`, `_saveMaterials(DatabaseExecutor txn, GameState state)`, `_saveProducts(DatabaseExecutor txn, GameState state)`, `_saveQuantityPreferences(DatabaseExecutor txn, GameState state)`, `_saveShippingData(DatabaseExecutor txn, GameState state)`, `_saveUnlockedProducts(DatabaseExecutor txn, GameState state)`

### Community 113 - "Development Guide Hub"
Cohesion: 0.25
Nodes (8): Common Issues, Database Errors, Debug Configuration, Enable Debug Logging, Performance Issues, Test Environment Setup, Troubleshooting, Unlock System Issues

### Community 114 - "Readme Hub"
Cohesion: 0.25
Nodes (8): 📁 Archived Documents & Specifications, ⚙️ Automation Specifications & Design Notes, 🐛 Bug Fixes & Postmortems (`bug_fixes/`), 🛠️ Feature Implementations, 🏆 Key Achievements, 🎯 Overview, 🚀 Release & Milestone Summaries, Sprint 3: Automation System, Control Screen & Quality Hardening (v1.5)

### Community 115 - "Todo Sep 23 Hub"
Cohesion: 0.25
Nodes (8): 1. 🔄 Cross-System Pipeline Harmonization Matrix, 2. 🧪 Adversarial Stress Testing & Boundary Conditions, 3. 📱 UI/UX, Responsive Constraints & Zero-Overflow Audit, 4. 🗂️ Full Repository Test Suite Modernization & Zero-Warning Pass, 🎯 Objective & Overview, 🛡️ Phase 12: Comprehensive System Quality & Cross-Pipeline Integration Verification (✅ Completed), 📋 Phase 12 Core Verification Pillars & Test Matrix, 📋 Phase 12 Implementation Checklist

### Community 116 - "Todo Sep 23 Hub"
Cohesion: 0.25
Nodes (8): 1. 🏪 Early Tier 1 Timid Baseline (Hands-Free Early Game), 2. 📈 Auto-Sell Batch Fulfillment Throughput Upgrades, 3. 🚚 Zero-Fleet-Slot Storefront Pipeline (Fleet Protection), 4. 🛡️ Inventory Reserve Protections, 🎯 Objective & Overview, 🏪 Phase 9B: Auto-Sell Dispatchers: Storefront Automation (✅ Completed), 📋 Phase 9B Core Features & Specifications, 📋 Phase 9B Implementation Checklist

### Community 117 - "Changelog Hub"
Cohesion: 0.29
Nodes (7): [1.4.8] - 2025-07-06 ✅ RELEASED, 🚨 Critical Fixes, 🛡️ Enhanced Data Protection, 🚀 Major Performance Improvements, 📱 Mobile Optimizations, 📊 Performance Metrics, 🔧 Technical Improvements

### Community 118 - "Api Documentation Hub"
Cohesion: 0.29
Nodes (6): Best Practices, Constants and Configuration, Performance Considerations, Production.Inc API Documentation, Table of Contents, v1.4.19 Optimizations

### Community 119 - "Api Documentation Hub"
Cohesion: 0.29
Nodes (7): AnimatedExpandIcon (`common_widgets.dart`), GameCard (`common_widgets.dart`), GameProgressIndicator (`common_widgets.dart`), ProductCard (`product_card.dart`), ProductionStatusWidget (`production_status_widget.dart`), QuantitySelector (`common_widgets.dart`), Shared Widget Components

### Community 120 - "Development Guide Hub"
Cohesion: 0.29
Nodes (6): Adding Materials, Adding New Content, Adding Products, Adding UI Components, Development Guide, Table of Contents

### Community 121 - "Development Guide Hub"
Cohesion: 0.29
Nodes (7): Architecture Overview, Component Architecture, Data Flow, Design Patterns, Example: Building a Product, Provider Pattern, Repository Pattern

### Community 122 - "Todo Sep 23 Hub"
Cohesion: 0.29
Nodes (7): 1. 🛒 Staged Shipping Manifest State Engine, 2. 🎨 Docked Manifest Tray & Review Drawer UI, 3. ⏱️ Consolidated Multi-Item Transit Calculation, 🎯 Objective & Overview, 🛒 Phase 11: Commercial Dispatch Manifest: Multi-Product Bulk Selling UI (✅ Completed), 📋 Phase 11 Core Features & Specifications, 📋 Phase 11 Implementation Checklist

### Community 123 - "Todo Sep 23 Hub"
Cohesion: 0.29
Nodes (7): 1. 🏭 Tier-Gated Machine Ownership Limits, 2. 📈 Compounding Dynamic Price Scaling (1.20x Curve), 3. ♻️ Machine Decommission & Salvage System (50% Refund), 🎯 Objective & Overview, 📋 Phase 7 Core Features & Specifications, 📋 Phase 7 Implementation Checklist, ⚙️ Phase 7: Machine Economy & Dynamic Pricing: Tier Limits & Salvage (📋 Planned)

### Community 124 - "Changelog Hub"
Cohesion: 0.33
Nodes (6): [1.4.19] - 2025-07-11, 🔧 Code Quality & Maintainability, 🚀 MAJOR RELEASE: Final Optimization & Code Cleanup, ⚡ Performance Optimization, 📊 Technical Achievements, 🎨 UI/UX Polish

### Community 125 - "Api Documentation Hub"
Cohesion: 0.33
Nodes (6): `buyMaterial(String materialId, int quantity)`, Core Responsibilities, Key Methods, Production Game Service, `startProduction(String productId, int quantity)`, `updateProductions()`

### Community 126 - "Api Documentation Hub"
Cohesion: 0.33
Nodes (6): Caching System (New in v1.4.19), `isProductUnlocked(String productId, GameState gameState)`, Key Methods, Product Unlock Service, Tier-Specific Unlock Logic, Unlock Philosophy

### Community 127 - "Development Guide Hub"
Cohesion: 0.33
Nodes (6): Android Studio Plugins, Development Setup, Environment Setup, IDE Configuration, Prerequisites, VS Code Extensions

### Community 128 - "Readme Hub"
Cohesion: 0.33
Nodes (5): 📁 Archived Files & Specifications, 💡 Game Concept & Design, 🎯 Overview, Sprint 1: Legacy Foundation & Early Development (v1.0 – v1.4), 📜 Version History & Logs

### Community 129 - "Readme Hub"
Cohesion: 0.33
Nodes (6): 📁 Archived Documents & Reports, 📊 Audits & Strategy, 🏆 Key Achievements, 🎯 Overview, 🧩 Refactoring & Consolidation Reports, Sprint 2: Architecture Decomposition & Industry Standards (v1.4)

### Community 130 - "Refactoring Summary Hub"
Cohesion: 0.33
Nodes (6): 1. **ProductionStatusPanel** (`lib/widgets/production_status_panel.dart`), 2. **GroupedProductionItem** (`lib/widgets/grouped_production_item.dart`), 3. **WelcomeMessageCard** (`lib/widgets/welcome_message_card.dart`), 4. **BuildProductCard** (`lib/widgets/build_product_card.dart`), 5. **ProductDetailsDialog** (`lib/widgets/product_details_dialog.dart`), Extracted Widgets

### Community 132 - "Todo Sep 23 Hub"
Cohesion: 0.33
Nodes (6): 1. 🔨 Auto-Build Batch Throughput (Items Built Per Tick), 2. 🛒 Auto-Buy Intake Multiplier (Bulk Material Procurement Logistics), 🎯 Objective & Overview, 📋 Phase 8 Core Features & Specifications, ⚡ Phase 8: High-Throughput Automation: Batch Crafting & Bulk Procurement (✅ Completed), 📋 Phase 8 Implementation Checklist

### Community 133 - "Todo Sep 23 Hub"
Cohesion: 0.33
Nodes (6): 1. 📦 Carrier Fleet Payload & Variety Matrix, 2. 📋 Fleet UI & Payload Enforcement, 🎯 Objective & Overview, 📋 Phase 10 Core Features & Specifications, 📋 Phase 10 Implementation Checklist, 🚚 Phase 10: Logistics Fleet Overhaul: Payload Capacities & Variety Caps (✅ Completed)

### Community 134 - "Todo Sep 23 Hub"
Cohesion: 0.33
Nodes (6): 🎯 Objective & Overview, 📦 Phase 9A: B2B Contract Overhaul: Retail & Manufacturing Types (✅ Completed), 📋 Phase 9A Implementation Checklist, Production.INC v2.0 Major Update — Active Task Backlog & Release Roadmap (`TODO_SEP_23.md`), 🗺️ Version 2.0 Active Finalization Roadmap, 🏆 Version 2.0 (v2.0 Major Update) — Sprint Wrap-Up Certification

### Community 135 - "Settings & Diagnostics UI"
Cohesion: 0.40
Nodes (4): UiSettingsProvider, _buildUiScaleSection, SettingsScreen, _SettingsScreenState

### Community 136 - "Industry Standards Report Hub"
Cohesion: 0.40
Nodes (5): 10. **Performance Monitoring** - MEDIUM, 7. **Linting Configuration** - MEDIUM, 8. **Security Enhancements** - MEDIUM, 9. **Build Configuration** - MEDIUM, 📈 Medium Priority Improvements

### Community 137 - "Industry Standards Report Hub"
Cohesion: 0.40
Nodes (5): **Phase 1: Critical Fixes (Week 1)**, **Phase 2: Infrastructure (Week 2)**, **Phase 3: Quality Improvements (Week 3)**, **Phase 4: Production Readiness (Week 4)**, 🎯 Recommended Action Plan

### Community 138 - "Tier Expansion Success Hub"
Cohesion: 0.40
Nodes (5): 1. Single Responsibility Principle ✅, 2. Reusability ✅, 3. Maintainability ✅, 4. Testability ✅, Architecture Benefits

### Community 139 - "Readme Hub"
Cohesion: 0.40
Nodes (5): 🎯 Overview, Sprint 4: Version 2.0 (v2.0 Major Update) — Phases 1 through 12, 🗄️ Sprint Deliverables & Architecture Documents, 📊 Verification Scorecard, 🏆 Version 2.0 Architecture Roadmap (Phases 1–12)

### Community 142 - "Changelog Hub"
Cohesion: 0.50
Nodes (4): [1.4.18] - 2025-07-10, 📊 Performance Monitoring, 🎯 Planned Enhancements, 🔄 Planning Phase

### Community 143 - "Industry Standards Report Hub"
Cohesion: 0.50
Nodes (4): 1. **Version Inconsistency** - ✅ RESOLVED, 2. **Test Infrastructure Failures** - CRITICAL, 3. **Deprecated API Usage** - HIGH, 🚨 Critical Issues (Must Fix Immediately)

### Community 144 - "Tier Expansion Success Hub"
Cohesion: 0.50
Nodes (4): Files Created/Modified, Final Results, Massive Code Reduction, New Widget Files

### Community 147 - "Test Utils Hub"
Cohesion: 0.50
Nodes (3): cleanupTestEnvironment, createTestGameService, initializeTestEnvironment

### Community 148 - "Changelog Hub"
Cohesion: 0.67
Nodes (3): [1.4.6] - 2025-07-05, 🎮 Navigation Improvements, 📊 UI Enhancement & User Experience

### Community 149 - "Changelog Hub"
Cohesion: 0.67
Nodes (3): [1.4.7] - 2025-07-06, 🛠️ Technical Enhancements, 🎨 UI & Visual Improvements

## Knowledge Gaps
- **1380 isolated node(s):** `TimerConstants`, `SaveConstants`, `LimitsConstants`, `EconomicConstants`, `UnlockThresholds` (+1375 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 2371 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **37 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ProductionGameService` connect `Shipping Screen Hub` to `Production Engine & Economy`, `Settings & Diagnostics UI`, `Automation UI & Machine Config`, `Automation UI & Machine Config`, `Economy Balance Simulation Tes Hub`, `Item Cards & Staging UI`, `Settings & Diagnostics UI`, `Factory Tier Card Hub`, `Sales Hub & Contracts`, `Tier Content Widget Hub`, `Build Products Screen Hub`, `Control Screen Hub`, `Retail Machine Test Hub`, `Game Dialog Hub`, `Shipping Manifest Drawer Hub`, `Production Status Panel Hub`, `Main Hub`, `Shipping Manifest Tray Hub`, `Performance Optimization Test Hub`, `Buy Materials Screen Hub`, `Prestige Card Hub`, `Deconstruction Bay Card Hub`, `Financial Status Display Hub`, `Grouped Production Item Hub`?**
  _High betweenness centrality (0.034) - this node is a cross-community bridge._
- **What connects `TimerConstants`, `SaveConstants`, `LimitsConstants` to the rest of the system?**
  _1380 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Production Engine & Economy` be split into smaller, more focused modules?**
  _Cohesion score 0.008438818565400843 - nodes in this community are weakly interconnected._
- **Why does `Production.INC v2.0 Major Update — Active Task Backlog & Release Roadmap (`TODO_SEP_23.md`)` connect `Todo Sep 23 Hub` to `Todo Sep 23 Hub`, `Todo Sep 23 Hub`, `Todo Sep 23 Hub`, `Todo Sep 23 Hub`, `Checklist Hub`, `Todo Sep 23 Hub`, `Todo Sep 23 Hub`, `Todo Sep 23 Hub`, `Todo Sep 23 Hub`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **Should `Game Balance & Constants` be split into smaller, more focused modules?**
  _Cohesion score 0.013986013986013986 - nodes in this community are weakly interconnected._
- **Should `State Ledger & Persistence` be split into smaller, more focused modules?**
  _Cohesion score 0.023529411764705882 - nodes in this community are weakly interconnected._
- **Should `SQLite Migrations & Storage` be split into smaller, more focused modules?**
  _Cohesion score 0.024096385542168676 - nodes in this community are weakly interconnected._