import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/game_constants.dart';
import '../services/production_game_service.dart';
import '../models/game_models.dart';
import '../utils/responsive_utils.dart';
import 'buy_materials_screen.dart';
import 'build_products_screen.dart';
import 'sell_products_screen.dart';
import 'shipping_screen.dart';
import 'control_screen.dart';

class MainGameScreen extends StatefulWidget {
  final int initialIndex;

  const MainGameScreen({super.key, this.initialIndex = 0});

  @override
  State<MainGameScreen> createState() => _MainGameScreenState();
}

class _MainGameScreenState extends State<MainGameScreen> {
  late int _currentIndex;
  late PageController _pageController;
  final ValueNotifier<int> _controlSectionNotifier = ValueNotifier<int>(0);
  StreamSubscription<MpEarnedEvent>? _mpSub;

  late final List<Widget> _screens;

  void _switchToTab(int index) {
    if (!mounted) return;
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _screens = [
      const BuyMaterialsScreen(),
      BuildProductsScreen(onSwitchTab: _switchToTab),
      SellProductsScreen(onSwitchTab: _switchToTab),
      ShippingScreen(onSwitchTab: _switchToTab),
      ControlScreen(sectionNotifier: _controlSectionNotifier),
    ];
    _mpSub = context
        .read<ProductionGameService>()
        .onMpEarned
        .listen(_showMpEarnedSnackBar);
  }

  void _showMpEarnedSnackBar(MpEarnedEvent event) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF3B1D5E),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '+${event.amount} MP Earned!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    event.source,
                    style: TextStyle(
                      color: Colors.purple[100],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'View',
          textColor: AppColors.accentAmber,
          onPressed: () {
            _controlSectionNotifier.value = 2; // Upgrades
            _switchToTab(4);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mpSub?.cancel();
    _controlSectionNotifier.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while game state is being loaded
    final isLoaded =
        context.select<ProductionGameService, bool>((s) => s.isLoaded);
    if (!isLoaded) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F3460), Color(0xFF533483)],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
                SizedBox(height: 24),
                Text(
                  'Loading Game...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Restoring your progress',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Game is loaded, show adaptive interface (BottomNav on phone, NavigationRail on tablet+)
    final bool isCompact = ResponsiveUtils.isCompact(context);
    final Widget pageView = PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      onPageChanged: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      children: _screens,
    );

    if (!isCompact) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                ),
                border: Border(
                  right: BorderSide(color: Colors.white12, width: 1),
                ),
              ),
              child: NavigationRail(
                selectedIndex: _currentIndex,
                onDestinationSelected: _switchToTab,
                backgroundColor: Colors.transparent,
                labelType: NavigationRailLabelType.all,
                useIndicator: true,
                indicatorColor: _accentColorForIndex(_currentIndex)
                    .withValues(alpha: 0.22),
                selectedLabelTextStyle: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                ),
                destinations: [
                  const NavigationRailDestination(
                    icon: Icon(Icons.shopping_cart, color: Color(0xFF94A3B8)),
                    selectedIcon: Icon(Icons.shopping_cart, color: AppColors.accentEmerald),
                    label: Text('Buy'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.build, color: Color(0xFF94A3B8)),
                    selectedIcon: Icon(Icons.build, color: AppColors.accentAmber),
                    label: Text('Build'),
                  ),
                  NavigationRailDestination(
                    icon: _buildSellNavIcon(isSelected: false),
                    selectedIcon: _buildSellNavIcon(isSelected: true),
                    label: const Text('Sell'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.local_shipping, color: Color(0xFF94A3B8)),
                    selectedIcon: Icon(Icons.local_shipping, color: AppColors.accentAmber),
                    label: Text('Shipping'),
                  ),
                  const NavigationRailDestination(
                    icon: Icon(Icons.tune, color: Color(0xFF94A3B8)),
                    selectedIcon: Icon(Icons.tune, color: AppColors.accentSlateBlue),
                    label: Text('Control'),
                  ),
                ],
              ),
            ),
            Expanded(child: pageView),
          ],
        ),
      );
    }

    return Scaffold(
          body: pageView,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _switchToTab,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: Colors.white,
              unselectedItemColor: const Color(0xFF94A3B8),
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 12),
              items: [
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == 0
                              ? AppColors.accentEmerald.withValues(alpha: 0.22)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.shopping_cart,
                      color:
                          _currentIndex == 0
                              ? AppColors.accentEmerald
                              : const Color(0xFF94A3B8),
                    ),
                  ),
                  label: 'Buy',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == 1
                              ? AppColors.accentAmber.withValues(alpha: 0.22)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.build,
                      color:
                          _currentIndex == 1
                              ? AppColors.accentAmber
                              : const Color(0xFF94A3B8),
                    ),
                  ),
                  label: 'Build',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == 2
                              ? AppColors.accentEmerald.withValues(alpha: 0.22)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _buildSellNavIcon(isSelected: _currentIndex == 2),
                  ),
                  label: 'Sell',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == 3
                              ? AppColors.accentAmber.withValues(alpha: 0.22)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.local_shipping,
                      color:
                          _currentIndex == 3
                              ? AppColors.accentAmber
                              : const Color(0xFF94A3B8),
                    ),
                  ),
                  label: 'Shipping',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == 4
                              ? AppColors.accentSlateBlue.withValues(alpha: 0.22)
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.tune,
                      color:
                          _currentIndex == 4
                              ? AppColors.accentSlateBlue
                              : const Color(0xFF94A3B8),
                    ),
                  ),
                  label: 'Control',
                ),
              ],
            ),
          ),
        );
  }

  Color _accentColorForIndex(int index) {
    switch (index) {
      case 0:
      case 2:
        return AppColors.accentEmerald;
      case 1:
      case 3:
        return AppColors.accentAmber;
      case 4:
      default:
        return AppColors.accentSlateBlue;
    }
  }

  Widget _buildSellNavIcon({required bool isSelected}) {
    return Selector<ProductionGameService, int>(
      selector: (context, gameService) {
        // Badge actionable fulfillable B2B contracts on Sell (where B2B Contracts live)
        return gameService.state.corporateContracts.where((c) {
          if (c.status != ContractStatus.active &&
              c.status != ContractStatus.available) {
            return false;
          }
          return c.canFulfill(gameService.state.products);
        }).length;
      },
      builder: (context, fulfillableCount, child) {
        return Badge(
          isLabelVisible: fulfillableCount > 0,
          label: Text('$fulfillableCount'),
          backgroundColor: Colors.redAccent,
          child: child,
        );
      },
      child: Icon(
        Icons.attach_money,
        color: isSelected ? AppColors.accentEmerald : const Color(0xFF94A3B8),
      ),
    );
  }
}
