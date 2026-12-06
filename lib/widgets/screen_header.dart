import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/settings_screen.dart';
import '../services/production_game_service.dart';
import '../utils/format_utils.dart';
import '../utils/responsive_utils.dart';

/// Reusable screen header widget used across multiple screens
/// Provides consistent styling for screen titles with icons and optional actions
class ScreenHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final List<Widget>? actions;
  final bool showCashPill;
  final bool showSettingsButton;

  const ScreenHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.iconColor,
    this.actions,
    this.showCashPill = false,
    this.showSettingsButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: ResponsiveUtils.getHeaderPadding(context),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (showCashPill) ...[
            const SizedBox(width: 8),
            Selector<ProductionGameService, double>(
              selector: (_, s) => s.state.money,
              builder: (_, money, _) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF142922),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF22C55E).withValues(alpha: 0.55),
                    ),
                  ),
                  child: Text(
                    money >= 10000
                        ? formatCompactCurrency(money)
                        : '\$${money.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Color(0xFF86EFAC),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                );
              },
            ),
          ],
          // Add any additional action widgets
          if (actions != null) ...[
            const SizedBox(width: 6),
            ...actions!,
          ],
          if (showSettingsButton) ...[
            const SizedBox(width: 2),
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SettingsScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.settings_outlined,
                color: Color(0xFFCBD5E1),
                size: 22,
              ),
              tooltip: 'Settings',
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ],
        ],
      ),
    );
  }
}