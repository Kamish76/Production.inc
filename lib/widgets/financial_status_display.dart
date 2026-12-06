import 'package:flutter/material.dart';
import '../services/production_game_service.dart';

enum FinancialDisplayMode {
  moneyOnly,
  portfolio,
}

/// Universal financial status display widget combining MoneyDisplay and PortfolioDisplay
class FinancialStatusDisplay extends StatelessWidget {
  final ProductionGameService gameService;
  final FinancialDisplayMode mode;
  final Color? backgroundColor;
  final String? label;

  const FinancialStatusDisplay({
    super.key,
    required this.gameService,
    this.mode = FinancialDisplayMode.moneyOnly,
    this.backgroundColor,
    this.label,
  });

  double _calculatePortfolioValue() {
    double totalValue = 0;
    for (final entry in gameService.state.products.entries) {
      final productId = entry.key;
      final quantity = entry.value;
      final product = gameService.getProduct(productId);
      if (product != null && quantity > 0) {
        totalValue += product.sellPrice * quantity;
      }
    }
    return totalValue;
  }

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case FinancialDisplayMode.moneyOnly:
        return _buildMoneyOnlyDisplay(context);
      case FinancialDisplayMode.portfolio:
        return _buildPortfolioDisplay(context);
    }
  }

  Widget _buildMoneyOnlyDisplay(BuildContext context) {
    final accent = backgroundColor ?? const Color(0xFF22C55E);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF172234),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: 0.45),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            color: accent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Text(
            '${label ?? 'Money'}: \$${gameService.state.money.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioDisplay(BuildContext context) {
    final totalProducts = gameService.state.products.values.fold(0, (sum, count) => sum + count);
    final portfolioValue = _calculatePortfolioValue();

    final accent = backgroundColor ?? const Color(0xFF38BDF8);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF171F30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2B3954),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Total Products',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$totalProducts',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 26,
            width: 1,
            color: accent.withValues(alpha: 0.25),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Portfolio Value',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '\$${portfolioValue.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF86EFAC),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 26,
            width: 1,
            color: accent.withValues(alpha: 0.25),
          ),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'Fleets Active',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${gameService.state.activeShippingOrders.length}/${gameService.state.maxSimultaneousShipments}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFBBF24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}