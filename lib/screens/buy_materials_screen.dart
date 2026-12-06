import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../services/production_game_service.dart';
import '../services/product_unlock_service.dart';
import '../utils/responsive_utils.dart';
import '../widgets/screen_header.dart';
import '../widgets/item_card.dart';

class BuyMaterialsScreen extends StatelessWidget {
  const BuyMaterialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionGameService>(
      builder: (context, gameService, child) {
        final unlockedMaterials = gameService.allMaterials
            .where((m) => ProductUnlockService.isMaterialUnlocked(m.id, gameService.state))
            .toList();
        return Container(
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
                // Screen title with universal cash pill and settings gear
                const ScreenHeader(
                  icon: Icons.shopping_cart,
                  title: 'Buy Materials',
                  iconColor: Color(0xFF22C55E),
                  showCashPill: true,
                  showSettingsButton: true,
                ),

                // Scrollable auto-buy status + materials list/grid
                Expanded(
                  child: ResponsiveUtils.isCompact(context)
                      ? CustomScrollView(
                          slivers: [
                            if (gameService.state.autoBuyMachinesOwned > 0)
                              const SliverToBoxAdapter(
                                child: _AutoBuyStatusWidget(),
                              ),
                            SliverPadding(
                              padding: const EdgeInsets.all(8),
                              sliver: SliverList.builder(
                                itemCount: unlockedMaterials.length,
                                itemBuilder: (context, index) {
                                  final material = unlockedMaterials[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: ItemCard(
                                      item: material,
                                      gameService: gameService,
                                      mode: ItemCardMode.buy,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            const double gap = 12;
                            final double maxGridWidth =
                                constraints.maxWidth.clamp(0, 960).toDouble();
                            final double cardWidth = (maxGridWidth - 32 - gap) / 2;
                            return CustomScrollView(
                              slivers: [
                                if (gameService.state.autoBuyMachinesOwned > 0)
                                  const SliverToBoxAdapter(
                                    child: _AutoBuyStatusWidget(),
                                  ),
                                SliverPadding(
                                  padding: const EdgeInsets.all(16),
                                  sliver: SliverToBoxAdapter(
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 928),
                                        child: Wrap(
                                          spacing: gap,
                                          runSpacing: gap,
                                          children: unlockedMaterials
                                              .map(
                                                (material) => SizedBox(
                                                  width: cardWidth,
                                                  child: ItemCard(
                                                    item: material,
                                                    gameService: gameService,
                                                    mode: ItemCardMode.buy,
                                                  ),
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Isolated widget for auto-buy machine status and 1-second countdown
/// Only ticks and updates when auto-buy machines are owned and active,
/// preventing screen-wide rebuild churn.
class _AutoBuyStatusWidget extends StatefulWidget {
  const _AutoBuyStatusWidget();

  @override
  State<_AutoBuyStatusWidget> createState() => _AutoBuyStatusWidgetState();
}

class _AutoBuyStatusWidgetState extends State<_AutoBuyStatusWidget> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final gameService =
          Provider.of<ProductionGameService>(context, listen: false);
      if (gameService.state.autoBuyMachinesOwned > 0 &&
          gameService.state.autoBuyEnabled) {
        setState(() {}); // Rebuild only this widget for the countdown
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameService = Provider.of<ProductionGameService>(context);
    final secondsRemaining = gameService.getSecondsUntilNextAutoBuyTick();
    final nextMaterial = gameService.getNextMaterialToBuy();
    final isActive = gameService.state.autoBuyEnabled;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with On/Off toggle
          Row(
            children: [
              Icon(
                Icons.precision_manufacturing,
                color: isActive ? Colors.green[300] : Colors.grey,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'AUTO-BUY MACHINE',
                style: TextStyle(
                  color: isActive ? Colors.green[300] : Colors.grey,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              // On/Off toggle
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? Colors.green : Colors.red,
                    width: 1.5,
                  ),
                ),
                child: InkWell(
                  onTap: gameService.toggleAutoBuy,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isActive ? Icons.power_settings_new : Icons.power_off,
                        color: isActive ? Colors.green : Colors.red,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? 'ON' : 'OFF',
                        style: TextStyle(
                          color: isActive ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Status info grid
          Row(
            children: [
              // Machines count
              Expanded(
                child: _buildStatusItem(
                  icon: Icons.settings_input_component,
                  label: 'Machines',
                  value: '${gameService.state.autoBuyMachinesOwned}',
                  valueColor: Colors.white,
                ),
              ),

              // Throughput
              Expanded(
                child: _buildStatusItem(
                  icon: Icons.bolt,
                  label: 'Throughput',
                  value: 'Lv.${gameService.state.autoBuyIntakeLevel}',
                  valueColor: Colors.amberAccent,
                ),
              ),

              // Next tick countdown
              Expanded(
                child: _buildStatusItem(
                  icon: Icons.timer_outlined,
                  label: 'Next Tick',
                  value: isActive
                      ? (secondsRemaining != null
                          ? '${secondsRemaining}s'
                          : '--')
                      : 'Paused',
                  valueColor: isActive
                      ? (secondsRemaining != null && secondsRemaining <= 2
                          ? Colors.orange
                          : Colors.green[300]!)
                      : Colors.grey,
                ),
              ),

              // Current/next material
              Expanded(
                child: _buildStatusItem(
                  icon: Icons.shopping_basket_outlined,
                  label: 'Buying',
                  value: isActive ? (nextMaterial ?? '--') : 'Paused',
                  valueColor: isActive ? Colors.blue[300]! : Colors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: 12),

          // Capacity controls embedded in status
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                color: Colors.cyan[300],
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Capacity per Resource:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),

              // Decrement button
              IconButton(
                onPressed: gameService.state.autoBuyResourceCapacity > 10
                    ? gameService.decreaseAutoBuyCapacity
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: Colors.red[400],
                disabledColor: Colors.grey,
                iconSize: 24,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),

              const SizedBox(width: 8),

              // Capacity display
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.cyan.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: Colors.cyan.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '${gameService.state.autoBuyResourceCapacity}',
                  style: TextStyle(
                    color: Colors.cyan[300],
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Increment button
              IconButton(
                onPressed: gameService.increaseAutoBuyCapacity,
                icon: const Icon(Icons.add_circle_outline),
                color: Colors.green[400],
                iconSize: 24,
                padding: const EdgeInsets.all(8),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
            ],
          ),

          // Info text
          const SizedBox(height: 8),
          Text(
            'Buying ${gameService.getAutoBuyTotalThroughput()} materials every 5s${isActive ? " (active)" : " (paused)"}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Build a single status item
  Widget _buildStatusItem({
    required IconData icon,
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white54, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
