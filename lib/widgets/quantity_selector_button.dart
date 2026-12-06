import 'package:flutter/material.dart';
import '../utils/format_utils.dart';

/// Reusable quantity selector button used across buy/sell/build screens
class QuantitySelectorButton extends StatelessWidget {
  final int quantity;
  final double cost;
  final bool isSelected;
  final bool canAfford;
  final VoidCallback onPressed;
  final String label;

  const QuantitySelectorButton({
    super.key,
    required this.quantity,
    required this.cost,
    required this.isSelected,
    required this.canAfford,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isSelected
        ? (canAfford ? const Color(0xFF16A34A) : const Color(0xFF3A2429))
        : (canAfford ? const Color(0xFF1B332A) : const Color(0xFF1E2436));
    final Color foregroundColor =
        canAfford ? Colors.white : const Color(0xFF94A3B8);
    final BorderSide borderSide = isSelected
        ? BorderSide(
            color: canAfford
                ? const Color(0xFF4ADE80)
                : const Color(0xFFF87171),
            width: 1.8,
          )
        : BorderSide(
            color: canAfford
                ? const Color(0xFF22C55E).withValues(alpha: 0.45)
                : Colors.white.withValues(alpha: 0.1),
            width: 1,
          );

    return SizedBox(
      height: 40,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: borderSide,
          ),
          elevation: isSelected && canAfford ? 3 : 0,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              if (cost > 0) ...[
                Text(
                  formatCompactCurrency(cost),
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(
                    fontSize: 9,
                    color: canAfford
                        ? Colors.white.withValues(alpha: 0.88)
                        : const Color(0xFF94A3B8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}