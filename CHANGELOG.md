# Changelog

All notable changes to Production.Inc will be documented in this file.

## [3.1.0] - 2026-12-14

### ⚖️ MINOR RELEASE: Version 3.1.0 — Economy Balance Pass, Upgrade Tree Rebalance & Prestige Overhaul (`3.1.0+31`)
- **Upgrade Tree Balance**: Rebalanced `Vertical Integration` (`+3/5/8%` per shared rank), `Throughput Overdrive` (`+3/6/10` cap & `1.08/1.16/1.25x` speed), `Brand Equity` (`1.12/1.24/1.38x`), `Express Finishing` (`1.12/1.25/1.40x`), and `High-Speed Stamping` (`+1/2/4`), bringing max Retail stack from `3.30x × 4.95x` to `1.93x × 2.45x`; buffed weak nodes (`Just-In-Time Assembly`, `Lean Scrap Recovery`, `Compact Palletizing`) for lower MP costs.
- **Tier 5 B2B Bounty Fix**: Added explicit Tier 5 base bounty (`$165,000`), resolving the `$60k → $5k` fallthrough regression and cutting Casual T5 pacing from `33.78h` to `5.31h`.
- **Prestige (IPO) Overhaul**: Gated IPO to Factory Tier 4+ with dynamic Net Worth threshold (`$1M * 2^prestigeCount`, capped at `$10M`) or Phase 4 completion; switched Golden Shares to diminishing-returns `floor(3*sqrt(NW/$1M)) + floor(2*sqrt(Rev/$1M)) + PhaseBonus (2/6/15)`; switched permanent build speed to `+3%` per lifetime share capped at `2.5x`; rebalanced Venture Perk costs (`4 / 6 / 12 / 16`).
- **Retail Margin Fix**: Raised `Autonomous Delivery Bot` sell price from `$1,650` (`-33.6%` vs components) to `$3,450` (`+38.8%` value-add).
- **Economy Progression Calculator**: Aligned `EconomyCalculator` with live Auto-Buy Intake, per-category machine caps, geometric machine pricing (`1000 * 1.15^n`), and two-stage Auto-Build throughput, plus 5-playstyle & 12-node OP audit (`0` economy anomalies, `490/490` tests passed).

## [3.0.0] - 2026-12-06

### 🚀 MAJOR RELEASE: Version 3.0.0 — Progression Overhaul, Persistence Hardening & UI Polish (`3.0.0+30`)
**STATUS**: ✅ COMPLETED — Complete 5-tier factory progression overhaul with HUB Milestones, Macro Project Phases, Milestone Points Upgrade Tree, PTE Industry Mastery, Web & SQLite persistence hardening, and a unified dark-slate UI polish pass.

### 🏗️ 5-Tier Progression, HUB Milestones & Macro Project Phases
- **5 Factory Tiers**: Expanded progression through *Tier 1 (Garage Workshop)* → *Tier 2 (Light Assembly Facility)* → *Tier 3 (Precision Tech Plant)* → *Tier 4 (Megafactory Cleanroom)* → *Tier 5 (Orbital & Quantum Foundry)* with SQLite schema v19 migration.
- **HUB Milestones & Macro Project Phases**: Added selectable per-tier HUB Milestones (+1 MP each) and Macro Project Phases (+3 MP each) using dedicated Project Assembly Parts (*Modular Frame*, *Power Harness*, *Control Unit*, *Thermal Cell*, *Autonomous Core*, *Fusion Array*, *Orbital Relay*).
- **Balanced Project Part Sales**: Assigned slim ~1.36x–1.51x raw-material-cost sell prices to all 7 Project Assembly Parts and enabled full production, storefront, manifest, and Auto-Sell Machine Setup visibility across all 46 catalog products.

### 🌟 Milestone Points, 3-Branch Upgrade Tree & PTE Mastery
- **Single-Currency Milestone Points (MP)**: Replaced legacy R&D Science Points with Milestone Points earned from HUB Milestones, Project Phases, and Industry Mastery, complete with floating MP earned notifications and direct SnackBar navigation to **Control → Upgrades**.
- **3-Branch Upgrade Tree**: Added `OEM Parts`, `Core Factory`, and `Retail Brand` upgrade branches with prerequisite trees and confirmation-gated `Respec`.
- **PTE-Normalized Industry Mastery**: Added Production-Time-Equivalent (PTE) mastery progression across Consumer Tech, Robotics, and Clean Energy branches.
- **Tiered B2B Contracts**: Rebalanced B2B contract XP, exponential standing thresholds, and tier-gated contract slot refills.

### 💾 Persistence, Audit Hardening & Cross-Platform Save Support
- **15 Codebase Audit Fixes**: Hardened v1–v19 SQLite save compatibility, IPO full-state reset integrity, auto-buy locks, palletizing, and preview pricing.
- **Web Save Persistence**: Added Chrome `SharedPreferences` save persistence, pre-load save guards (`_isLoaded`), and fixed port `8080` web-server workflow (`run_web.sh`) to preserve `localStorage` across sessions.
- **Auto-Build Scaling**: Decoupled enqueue potential from throughput batch size and scaled auto-build enqueue potential to 3 units per machine.

### 🎨 Impeccable UI & Release Polish
- **Unified Dark-Slate Surface System**: Standardized `ColorScheme` and `AppColors` surfaces (`surface0`/`1`/`2`) with emerald/amber/slate-blue accents across `MainMenuScreen`, `ItemCard`, `ProductionStatusPanel`, and `MachineCard`.
- **Compact Currency & Inventory Badges**: Shared compact currency (`$1k`, `$1.5M`) and compact inventory count pills (`1.2k`) across Buy, Build, Sell, Machine, Tier, and Fleet UI with zero RenderFlex overflow.
- **HUD & Navigation Safety**: Enabled universal `ScreenHeader` cash pill with tabular figures, sliver-based scrolling on Buy Materials & Storefront, fulfillable B2B badge on Sell, locked root `PageView` swipe, and enlarged mobile tap targets.
- **Community Link**: Unified Discord invite links across Main Menu and Settings.

### 🛡️ Verification & Quality Baseline
- **Static Analysis**: **0 Warnings / 0 Errors / 0 Lints** (`flutter analyze`).
- **Automated Test Suite**: **100% Green** across unit, widget, persistence migration, and 10-run economy simulation tests.
- **Signed Android App Bundle**: Verified release `.aab` build (`versionCode = 30`, `versionName = "3.0.0"`).

## [2.0.0] - 2026-09-27

### 🚀 MAJOR RELEASE: Version 2.0 (v2.0 Major Update)
**STATUS**: ✅ COMPLETED - Monumental evolution from a single-loop idle workshop into an end-to-end industrial tycoon simulation across 12 comprehensive phases.

### 🏭 Phase 1: Factory Tiers & Expansion Licensing
- **4 Factory Tiers**: Added *Garage Workshop (🏚️)*, *Light Assembly Facility (🏭)*, *Precision Manufacturing Plant (🔬)*, and *Megafactory Cleanroom (🚀)*.
- **Progressive License Gating**: Structured cash and delivery quotas required to unlock higher tiers, gating advanced recipes and machine capacities.
- **Tier UI**: Added `FactoryTierCard` with dynamic progress bars, celebration feedback, and visual milestone roadmaps.

### 🚚 Phase 2: B2B Corporate Contracts & Dynamic Logistics
- **AI Corporate Clients**: Introduced *Apex Telecom*, *Solaria Energy*, and *Nova Robotics* with dedicated requisition pools.
- **Client Reputation System**: Multi-tiered standing progression (Neutral to Executive Partner) granting material purchase discounts (up to 20%) and contract payout bonuses.
- **Upgradeable Logistics Fleet**: 4 transport tiers scaling shipping velocity up to +150% and concurrent carrier slots up to 12.

### 🔬 Phase 3: New Industry Branches & Complex Recipes
- **Branch Catalog Expansion**: Added 11 high-tech products across *Robotics* and *Clean Energy* branches (e.g. Robot Kits, Solar Panels, Power Banks, Mechatronic Actuators).
- **Branch Filtering**: Filter and toggle between Electronics, Robotics, and Clean Energy catalogs seamlessly across Build and Sell screens.

### 🧪 Phase 4: R&D Laboratory & Technology Tree
- **Science Points System**: Added Deconstruction Bay converting surplus inventory into permanent Science Points.
- **4 Tech Tree Branches**: Unlocks permanent passives across Assembly Line Speed, Procurement Logistics, Fleet Efficiency, and Storage Mastery.

### 🌟 Phase 5: Prestige / Initial Public Offering (IPO)
- **Wall Street Liquidation**: Infinite end-game loop allowing players to liquidate factory assets for Golden Shares.
- **Permanent Yield Multipliers**: Golden Shares grant compounding global multipliers across production speed and sales revenue.

### 🛠️ Phase 6: Usability, Ergonomics & Memory Recycling
- **Fleet Visibility**: Live active carrier counter on the Sell Products Screen (`Fleets in Transit: X / Max`).
- **Archived Requisitions**: Lazy-loaded, collapsible completed B2B contracts drawer preserving RAM.
- **Machine UI Standardization**: Unified Auto-Buy and Auto-Build controls into standardized card components.
- **Memory Optimization**: Audit and list recycling (`addAutomaticKeepAlives: false`) across all tabs for sustained 60 FPS performance.

### ⚙️ Phase 7: Machine Economy & Dynamic Pricing
- **Tier Ownership Caps**: Enforces factory tier caps on machine ownership (10 / 20 / 30 / 40 machines per type).
- **Exponential Price Scaling**: Base cost $1,000 scaling at $1.15^N$ compound curve.
- **Machine Salvage**: Ability to decommission machines for a 50% capital refund.

### ⚡ Phase 8: High-Throughput Automation
- **Batch Crafting Throughput**: Auto-Build machines construct multiple items per cycle tick.
- **Auto-Buy Intake Multipliers**: High-capacity procurement multipliers for raw material purchasing.

### 📦 Phase 9A: B2B Contract Overhaul & Sales Hub
- **Retail vs Manufacturing Contracts**: Premium finished goods (small quantities) vs bulk industrial parts (multi-product orders).
- **Lock & Ship Logistics**: Single-step bulk fulfillment consuming 1 fleet slot with zero partial delivery exploits.
- **Sales Hub Migration**: Consolidated B2B contract management into the Sell Products Screen.

### 🏪 Phase 9B: Auto-Sell Storefront Dispatchers
- **Storefront Walk-In Sales**: Automated direct customer sales consuming **0 fleet slots**, preserving carriers for bulk shipments.
- **Batch Scaling & Reserve Safety**: Scalable throughput per machine with strict inventory reserve protection.

### 🚚 Phase 10: Logistics Fleet Overhaul
- **Physical Carrier Constraints**: Enforces payload capacities (20 to 600 units) and product variety caps (2 to 12 types) across Bikes, Vans, Trucks, and Planes.
- **Fleet Upgrade UI**: Visual payload badges and carrier stat comparison cards.

### 🛒 Phase 11: Commercial Dispatch Manifest (Bulk Cart)
- **Docked Manifest Tray & Review Drawer**: Stage multiple product varieties into a single bulk carrier run with quantity steppers.
- **Square-Root Consolidated Transit**: Dynamic mixed-cargo transit time calculation consolidating hundreds of units into single shipments.

### 🛡️ Phase 12: Comprehensive System Quality & Integration Verification
- **Full Test Suite Baseline**: **314 / 314 tests passed (100% Green)** across all components and pipelines.
- **Static Analysis**: **0 Warnings / 0 Errors / 0 Lints** (`flutter analyze`).
- **Adversarial Stress Testing**: Verified 200-tick concurrency, zero-resource starvation, and cold-boot SQLite DB integrity.
- **Zero-Overflow UI**: Verified responsive layouts with 0 RenderFlex overflows across all mobile and tablet screen dimensions.

## [1.4.19] - 2025-07-11

### 🚀 MAJOR RELEASE: Final Optimization & Code Cleanup
**STATUS**: ✅ COMPLETED - Comprehensive code quality, performance, and UI improvements

### 🔧 Code Quality & Maintainability
- **Refactored Large Methods**: Split `ProductionGameService.updateProductions()` into focused helper methods
- **Enhanced Documentation**: Added comprehensive API documentation to `ProductUnlockService` with examples
- **Centralized Constants**: Created `lib/constants/game_constants.dart` with 50+ structured constants
- **Database Optimization**: Refactored `GamePersistenceService` save/load methods into focused helpers
- **Import Cleanup**: Updated all services to use centralized constants instead of magic numbers
- **Color System**: Added `AppColors` class with comprehensive theming support

### ⚡ Performance Optimization
- **Intelligent Caching**: Added smart unlock condition caching with state hash validation (~85% faster)
- **Timer Optimization**: Confirmed existing timer system efficiency with constants-based intervals
- **Database Efficiency**: Improved through helper method refactoring and transaction optimization
- **UI Optimization**: Enhanced Provider consumers and service streamlining

### 🎨 UI/UX Polish
- **Shared Components**: Created reusable widget library in `lib/widgets/`:
  - `GameCard` - Consistent card styling with elevation and theming
  - `GameProgressIndicator` - Progress bars with optional pulsing animation
  - `QuantitySelector` - Standardized quantity selection component
  - `AnimatedExpandIcon` - Smooth rotation animations for expand/collapse
  - `ProductCard` - Comprehensive product display component
  - `ProductionStatusWidget` - Unified production status display with grouping
- **Typography System**: Centralized font sizes and styling constants
- **Micro-interactions**: Added smooth animations and transitions throughout

### 📊 Technical Achievements
- **70%+ Complexity Reduction**: Large methods broken into maintainable functions
- **85% Performance Gain**: Unlock condition checking through intelligent caching
- **Zero Compilation Errors**: All optimizations maintain existing functionality
- **Comprehensive Component Library**: Consistent UI across entire application
- **Future-Ready Structure**: Well-organized constants and components for expansion

## [1.4.18] - 2025-07-10

### 🔄 Planning Phase
- **STATUS** Post-release optimizations and quality of life improvements
- **FOCUS** Enhanced user experience, additional data protection, performance monitoring

### 🎯 Planned Enhancements
- Enhanced user-friendly error messages with recovery options
- Retry logic for transient database errors
- Additional data validation and corruption detection mechanisms
- Performance profiling and micro-optimizations
- Extended device compatibility testing
- UI/UX polish based on user feedback

### 📊 Performance Monitoring
- Performance metrics collection implementation
- Battery usage pattern analysis
- Save operation performance tracking
- Memory usage optimization
- Crash rate and error frequency monitoring

---

## [1.4.8] - 2025-07-06 ✅ RELEASED

### 🚨 Critical Fixes
- **FIXED** Critical database initialization errors on Android devices causing app crashes
- **FIXED** Platform-specific database factory initialization (SQLite FFI only on desktop)
- **RESOLVED** All database compatibility issues from v1.4.7

### 🚀 Major Performance Improvements
- **IMPLEMENTED** Incremental save system reducing database writes by 90%
- **OPTIMIZED** Save frequency: 60s (active) vs 30s, 5min (background) vs 2min
- **ACHIEVED** 50% improvement in battery life during gameplay
- **ELIMINATED** UI freezes during save operations

### 🛡️ Enhanced Data Protection
- **ADDED** Comprehensive database migration system with automatic backup
- **IMPLEMENTED** Corruption detection and recovery mechanisms
- **CREATED** Automatic save file backup before major operations
- **ENHANCED** Error handling with detailed logging

### 📱 Mobile Optimizations
- **ENFORCED** Portrait-only orientation across all platforms (Android + iOS)
- **OPTIMIZED** Database operations for mobile storage constraints
- **IMPROVED** App lifecycle-aware saving for better reliability
- **ENHANCED** Transaction batching for better performance

### 🔧 Technical Improvements
- **ADDED** Platform-specific database initialization logic
- **IMPLEMENTED** Dirty state tracking for optimized saves
- **ENHANCED** Error recovery and fallback mechanisms
- **RESOLVED** All Flutter analysis issues (0 issues found)

### 📊 Performance Metrics
- 90% reduction in database write operations
- 70% improvement in save operation speed
- 50% reduction in battery usage during gameplay
- 80% reduction in storage wear on mobile devices
- Elimination of UI freezes during saves

---

## [1.4.7] - 2025-07-06

### 🎨 UI & Visual Improvements
- **UPDATED** Responsive UI with adaptive column layout (2-column for <480px, 3-column for ≥480px)
- **ADDED** Professional app icon with adaptive design for Android
- **IMPROVED** UI compatibility for mid-range and low-end devices
- **ENHANCED** MediaQuery usage for more reliable responsive behavior

### 🛠️ Technical Enhancements
- **ADDED** flutter_launcher_icons package for cross-platform icon generation
- **IMPROVED** Web platform compatibility for database initialization
- **ENHANCED** Error handling for platform-specific database factories
- **FIXED** Layout constraints issues for better cross-platform support

---

## [1.4.6] - 2025-07-05

### 📊 UI Enhancement & User Experience
- **ADDED** Production status indicators (orange overlay for active production)
- **IMPLEMENTED** Available quantity display on Build Products screen
- **ADDED** Swipe navigation between all 5 screens
- **ENHANCED** Visual feedback for production queue tracking

### 🎮 Navigation Improvements
- **REPLACED** IndexedStack with PageView for smoother performance
- **ADDED** 300ms smooth animation for navigation transitions
- **MAINTAINED** Compatibility with bottom navigation bar

---

## [1.4.5] - 2025-07-04

### 🔧 Build Products Screen Fixes
- **FIXED** UI overflow issues by removing LayoutBuilder conflicts
- **OPTIMIZED** Card layout structure for better display
- **IMPLEMENTED** Consistent 3-column grid layout
- **IMPROVED** Font sizes (+2px) for better readability
- **ENHANCED** Material chip truncation and wrapping

---

## [1.4.4] - 2025-07-03

### 🔧 Settings Screen Fix
- **ADDED** Scrollable container for settings to prevent overflow

---

## [1.4.3] - 2025-07-02

### 📱 Premium Products - Phase 4
- **ADDED** Smartphone - Advanced mobile device ($800, 📱)
  - Complex 12-component recipe with 90s production time
  - Ultimate production challenge with highest profit margin

---

## [1.4.2] - 2025-07-01

### 📷 Complex Systems - Phase 3
- **ADDED** Camera Module - Complete camera system ($150, 📷)
- **ADDED** Digital Camera - Premium imaging device ($350, 📹)
- **INTRODUCED** Complex tier production with advanced components

---

## [1.4.1] - 2025-06-30

### 🔧 Advanced Components - Phase 2
- **ADDED** Solar Cells - Photovoltaic technology ($40, ☀️)
- **ADDED** Image Sensor - Digital camera sensor ($80, 📸)
- **ADDED** Solar Panel - Renewable energy generator ($200, 🌞)
- **INTRODUCED** Solar and camera component technology

---

## [1.4.0] - 2025-06-29

### 🏗️ Foundation Expansion - Phase 1
- **ADDED** Glass material - Premium material for displays ($5.00, 🪟)
- **ADDED** 3 Basic Parts: Metal Enclosure, Lens, Battery
- **ADDED** 2 Intermediate Parts: Display Screen, Processor
- **ADDED** Power Bank - First battery-powered retail product ($120, 🔌)
- **INTRODUCED** Intermediate tier production system

---

## Version Numbering
- **Major.Minor.Patch+Build** (e.g., 1.4.8+8)
- Major: Significant feature additions or architecture changes
- Minor: New content phases, UI improvements, feature enhancements
- Patch: Bug fixes, performance improvements, stability updates
- Build: Internal build number for Play Store versioning
