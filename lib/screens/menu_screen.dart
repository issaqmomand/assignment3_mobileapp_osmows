import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_messages.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/food_item_dialog.dart';

enum _FoodItemAction { edit, delete }

/// Lists every food item with its cost and lets the user add,
/// edit and delete items.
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

  /// Opens the dialog and inserts the new item.
  Future<void> _addItem() async {
    final newItem = await showFoodItemDialog(context);
    if (newItem == null) return;
    await _db.insertFoodItem(newItem);
    await _loadItems();
    if (!mounted) return;
    showAppMessage(context, '${newItem.name} added to the menu');
  }

  /// Opens the dialog pre-filled with [item] and saves the changes.
  Future<void> _editItem(FoodItem item) async {
    final updatedItem = await showFoodItemDialog(context, existingItem: item);
    if (updatedItem == null) return;
    await _db.updateFoodItem(updatedItem);
    await _loadItems();
    if (!mounted) return;
    showAppMessage(context, '${updatedItem.name} updated');
  }

  /// Confirms, then deletes [item] from the menu.
  Future<void> _deleteItem(FoodItem item) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${item.name}?',
      message: 'It will be removed from the menu. '
          'Order plans that already include it are not changed.',
    );
    if (!confirmed) return;
    await _db.deleteFoodItem(item.id!);
    await _loadItems();
    if (!mounted) return;
    showAppMessage(context, '${item.name} deleted');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    '${AppBrand.restaurantName} menu · ${_items.length} items',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Expanded(child: _buildList()),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _buildList() {
    if (_items.isEmpty) {
      return const Center(child: Text('The menu is empty. Tap "Add item".'));
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _items.length,
      separatorBuilder: (context, index) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final item = _items[index];
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: AppBrand.red,
            foregroundColor: Colors.white,
            child: Icon(Icons.restaurant),
          ),
          title: Text(item.name),
          onTap: () => _editItem(item),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatCurrency(item.cost),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              PopupMenuButton<_FoodItemAction>(
                onSelected: (action) {
                  if (action == _FoodItemAction.edit) {
                    _editItem(item);
                  } else {
                    _deleteItem(item);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _FoodItemAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _FoodItemAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
