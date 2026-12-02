import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'menu_screen.dart';
import 'order_planner_screen.dart';
import 'order_plans_screen.dart';

/// Main shell: branded app bar plus bottom navigation between the
/// planner, the menu and the saved order plans.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  /// Builds the page for the selected tab. Pages are rebuilt on each
  /// switch, so they always reload fresh data from the database.
  Widget _buildPage() {
    switch (_currentIndex) {
      case 0:
        return const OrderPlannerScreen();
      case 1:
        return const MenuScreen();
      default:
        return const OrderPlansScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 32),
            SizedBox(width: 10),
            Flexible(
              child: Text(AppBrand.appName, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: _buildPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_calendar_outlined),
            selectedIcon: Icon(Icons.edit_calendar),
            label: 'Plan Order',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Order Plans',
          ),
        ],
      ),
    );
  }
}
