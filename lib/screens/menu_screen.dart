import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Lists every food item on the menu with its cost.
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<FoodItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  /// Reads the menu from the database and refreshes the list.
  Future<void> _loadItems() async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            '${AppBrand.restaurantName} menu · ${_items.length} items',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: _items.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 72),
            itemBuilder: (context, index) {
              final item = _items[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppBrand.red,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.restaurant),
                ),
                title: Text(item.name),
                trailing: Text(
                  formatCurrency(item.cost),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
