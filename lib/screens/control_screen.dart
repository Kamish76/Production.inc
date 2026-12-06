import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/production_game_service.dart';
import '../utils/responsive_utils.dart';
import '../widgets/screen_header.dart';
import '../widgets/factory_tier_card.dart';
import '../widgets/game_dialog.dart';
import '../widgets/tech_tree_card.dart';
import '../widgets/prestige_card.dart';
import '../widgets/machine_card.dart';
import '../widgets/lazy_indexed_stack.dart';

class ControlScreen extends StatefulWidget {
  final ValueNotifier<int>? sectionNotifier;

  const ControlScreen({super.key, this.sectionNotifier});

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  // Toggle between 0 (Machines), 1 (Tiers), 2 (Upgrades), and 3 (Prestige)
  int _selectedSection = 0;

  @override
  void initState() {
    super.initState();
    if (widget.sectionNotifier != null) {
      _selectedSection = widget.sectionNotifier!.value;
      widget.sectionNotifier!.addListener(_onExternalSectionChanged);
    }
  }

  void _onExternalSectionChanged() {
    final next = widget.sectionNotifier?.value;
    if (next != null && next != _selectedSection && mounted) {
      setState(() => _selectedSection = next);
    }
  }

  @override
  void dispose() {
    widget.sectionNotifier?.removeListener(_onExternalSectionChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameService = Provider.of<ProductionGameService>(context);
    final canIPO = gameService.state.canInitiateIPO;

    return Material(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Screen title with persistent cash pill + settings gear
              ScreenHeader(
                icon: Icons.tune,
                title: 'Control Center',
                iconColor: Colors.cyan[400]!,
                showCashPill: true,
                showSettingsButton: true,
              ),
              // Section switcher
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.cyan.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildSectionButton(
                          icon: Icons.precision_manufacturing,
                          label: 'Machines',
                          isSelected: _selectedSection == 0,
                          onTap: () => setState(() => _selectedSection = 0),
                        ),
                      ),
                      Expanded(
                        child: _buildSectionButton(
                          icon: Icons.layers,
                          label: 'Tiers',
                          isSelected: _selectedSection == 1,
                          onTap: () => setState(() => _selectedSection = 1),
                        ),
                      ),
                      Expanded(
                        child: _buildSectionButton(
                          icon: Icons.account_tree_rounded,
                          label: 'Upgrades',
                          isSelected: _selectedSection == 2,
                          showBadge: gameService.state.milestonePoints > 0,
                          onTap: () => setState(() => _selectedSection = 2),
                        ),
                      ),
                      Expanded(
                        child: _buildSectionButton(
                          icon: Icons.auto_awesome,
                          label: 'Prestige',
                          isSelected: _selectedSection == 3,
                          activeColor: const Color(0xFFFFB300),
                          showBadge: canIPO,
                          onTap: () => setState(() => _selectedSection = 3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Content area (Lazy loaded)
              Expanded(
                child: LazyIndexedStack(
                  index: _selectedSection,
                  builders: [
                    (ctx) => _buildMachinesSection(ctx, gameService),
                    (ctx) => _buildTiersSection(ctx, gameService),
                    (ctx) => _buildUpgradesSection(ctx, gameService),
                    (ctx) => _buildPrestigeSection(ctx, gameService),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build section button for switcher
  Widget _buildSectionButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? activeColor,
    bool showBadge = false,
    bool showBetaBadge = false,
  }) {
    final effectiveColor = activeColor ?? Colors.cyan;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? effectiveColor.withValues(alpha: 0.3)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? (activeColor ?? Colors.cyan[300]) : Colors.grey[400],
                size: 15,
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[400],
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              if (showBadge) ...[
                const SizedBox(width: 2),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD54F),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
              if (showBetaBadge) ...[
                const SizedBox(width: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(
                    color: Colors.purpleAccent.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: Colors.purpleAccent.withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                  child: const Text(
                    'BETA',
                    style: TextStyle(
                      color: Colors.purpleAccent,
                      fontSize: 7.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Build Machines Section
  Widget _buildMachinesSection(
    BuildContext context,
    ProductionGameService gameService,
  ) {
    return SingleChildScrollView(
      key: const ValueKey('machines'),
      padding: const EdgeInsets.all(20),
      child: _buildMachineControlsSection(context, gameService),
    );
  }

  /// Build Tiers Section
  Widget _buildTiersSection(
    BuildContext context,
    ProductionGameService gameService,
  ) {
    return SingleChildScrollView(
      key: const ValueKey('tiers'),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Factory Tiers & Expansion Licensing System (Phase 1)
          FactoryTierCard(gameService: gameService),
        ],
      ),
    );
  }

  /// Build Milestone Upgrade Tree Section
  Widget _buildUpgradesSection(
    BuildContext context,
    ProductionGameService gameService,
  ) {
    final state = gameService.state;
    final canRespec = state.totalSpentMilestonePoints > 0;
    return SingleChildScrollView(
      key: const ValueKey('upgrade_tree'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E1A47), Color(0xFF16213E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.4)),
                  ),
                  child: const Icon(Icons.account_tree_rounded, color: Colors.purpleAccent, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Milestone Upgrade Tree',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Earn MP from HUB Milestones, Project Phases & Industry Mastery.',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.purpleAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.6)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.stars_rounded, color: Colors.purpleAccent, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            '${state.milestonePoints} MP',
                            style: const TextStyle(
                              color: Colors.purpleAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canRespec) ...[
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => GameDialog.confirmation(
                              title: 'Respec Upgrades?',
                              content:
                                  'Reset all unlocked upgrades and refund ${state.totalSpentMilestonePoints} MP to spend again?',
                              icon: Icons.refresh,
                              iconColor: Colors.amber,
                              confirmText: 'Respec',
                              onConfirm: () => gameService.respecUpgrades(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh, size: 15, color: Colors.amber),
                        label: Text(
                          'Respec (${state.totalSpentMilestonePoints} MP)',
                          style: const TextStyle(color: Colors.amber, fontSize: 12),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: const Size(44, 36),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TechTreeCard(gameService: gameService),
        ],
      ),
    );
  }

  /// Build Prestige Section (Phase 5)
  Widget _buildPrestigeSection(
    BuildContext context,
    ProductionGameService gameService,
  ) {
    return SingleChildScrollView(
      key: const ValueKey('prestige_section'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrestigeCard(gameService: gameService),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Machine Controls Section
  Widget _buildMachineControlsSection(
    BuildContext context,
    ProductionGameService gameService,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.cyanAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.precision_manufacturing,
                  color: Colors.cyan[400],
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Machine Controls',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Autonomous procurement and assembly fleet',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // 1. Core Automation Fleet (1-col on phone, 2-col on tablet+)
        _buildResponsiveCardGroup(
          context,
          cards: [
            MachineCard.autoBuy(
              context: context,
              gameService: gameService,
            ),
            AutoSellMachineCard(
              gameService: gameService,
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Section Sub-header for Auto-Build Assembly Tiers
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Icon(Icons.construction, size: 16, color: Colors.blue[300]),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'AUTO-BUILD ASSEMBLY TIERS',
                  style: TextStyle(
                    color: Colors.blue[300],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. Auto-Build Assembly Tier Cards (1-col on phone, 2-col on tablet+)
        _buildResponsiveCardGroup(
          context,
          cards: [
            MachineCard.autoBuild(
              context: context,
              gameService: gameService,
              tier: 'basicParts',
              tierName: 'Basic Parts',
              accentColor: Colors.cyanAccent,
              icon: Icons.precision_manufacturing,
              subtitle: 'Automates basic components (Boxes, Gears, Coils)',
            ),
            MachineCard.autoBuild(
              context: context,
              gameService: gameService,
              tier: 'intermediate',
              tierName: 'Intermediate',
              accentColor: Colors.amberAccent,
              icon: Icons.handyman,
              subtitle: 'Automates sub-assemblies (Frames, Engines, Circuits)',
            ),
            MachineCard.autoBuild(
              context: context,
              gameService: gameService,
              tier: 'complex',
              tierName: 'Complex',
              accentColor: Colors.purpleAccent,
              icon: Icons.memory,
              subtitle: 'Automates advanced sub-assemblies (Camera Modules, Quantum Cores)',
            ),
            MachineCard.autoBuild(
              context: context,
              gameService: gameService,
              tier: 'retail',
              tierName: 'Retail',
              accentColor: Colors.tealAccent,
              icon: Icons.storefront,
              subtitle: 'Automates finished end products (Speakers, Cameras, Powerwalls)',
            ),
          ],
        ),
      ],
    );
  }

  /// Lays out machine cards in a single column on phones and a 2-column grid on tablets.
  Widget _buildResponsiveCardGroup(
    BuildContext context, {
    required List<Widget> cards,
  }) {
    if (ResponsiveUtils.isCompact(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < cards.length; i++) ...[
            cards[i],
            if (i < cards.length - 1) const SizedBox(height: 14),
          ],
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 14;
        final double itemWidth = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards
              .map((card) => SizedBox(width: itemWidth, child: card))
              .toList(),
        );
      },
    );
  }
}

