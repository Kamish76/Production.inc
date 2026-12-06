String _formatScaled(String prefix, double value, String suffix) {
  final fixed = value.toStringAsFixed(1);
  final trimmed = fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
  return '$prefix$trimmed$suffix';
}

/// Formats currency amounts compactly for buttons, cards, and tight UI spaces.
///
/// Examples:
/// - `4.0` -> `$4`
/// - `12.5` -> `$12.50`
/// - `1000.0` -> `$1k`
/// - `62500.0` -> `$62.5k`
/// - `2500000.0` -> `$2.5M`
/// - `1500000000.0` -> `$1.5B`
String formatCompactCurrency(double amount) {
  final isNegative = amount < 0;
  final abs = amount.abs();
  final prefix = isNegative ? '-\$' : '\$';

  if (abs >= 1e9) return _formatScaled(prefix, abs / 1e9, 'B');
  if (abs >= 1e6) return _formatScaled(prefix, abs / 1e6, 'M');
  if (abs >= 1e3) return _formatScaled(prefix, abs / 1e3, 'k');
  if (abs == abs.roundToDouble()) return '$prefix${abs.toStringAsFixed(0)}';
  return '$prefix${abs.toStringAsFixed(2)}';
}

/// Formats integer inventory counts compactly for tight badges.
///
/// Examples:
/// - `425` -> `425`
/// - `1000` -> `1k`
/// - `1200` -> `1.2k`
/// - `12500` -> `12.5k`
/// - `1500000` -> `1.5M`
/// - `2000000000` -> `2B`
String formatCompactCount(int count) {
  final isNegative = count < 0;
  final abs = count.abs();
  final prefix = isNegative ? '-' : '';

  if (abs >= 1000000000) return _formatScaled(prefix, abs / 1e9, 'B');
  if (abs >= 1000000) return _formatScaled(prefix, abs / 1e6, 'M');
  if (abs >= 1000) return _formatScaled(prefix, abs / 1e3, 'k');
  return '$count';
}
