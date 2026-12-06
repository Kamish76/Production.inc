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

  String formatScaled(double value, String suffix) {
    final fixed = value.toStringAsFixed(1);
    final trimmed = fixed.endsWith('.0') ? fixed.substring(0, fixed.length - 2) : fixed;
    return '$prefix$trimmed$suffix';
  }

  if (abs >= 1e9) return formatScaled(abs / 1e9, 'B');
  if (abs >= 1e6) return formatScaled(abs / 1e6, 'M');
  if (abs >= 1e3) return formatScaled(abs / 1e3, 'k');
  if (abs == abs.roundToDouble()) return '$prefix${abs.toStringAsFixed(0)}';
  return '$prefix${abs.toStringAsFixed(2)}';
}
