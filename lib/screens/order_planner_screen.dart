import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/app_messages.dart';

/// Lets the user set a daily target cost, pick a date and choose food
/// items without going over the target, then save the order plan.
/// When [existingPlan] is given, the same screen edits that plan.
class OrderPlannerScreen extends StatefulWidget {
  const OrderPlannerScreen({super.key, this.existingPlan});

  final OrderPlan? existingPlan;

  @override
  State<OrderPlannerScreen> createState() => _OrderPlannerScreenState();
}

class _OrderPlannerScreenState extends State<OrderPlannerScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _targetController = TextEditingController();
  final Set<int> _selectedIds = {};

  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  List<FoodItem> _foodItems = [];
  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isEditing => widget.existingPlan != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.existingPlan;
    if (plan != null) {
      _targetController.text = plan.targetCost.toStringAsFixed(2);
      _selectedDate = plan.date;
    }
    _loadFoodItems();
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  /// Loads the menu. When editing, re-selects the plan's items that
  /// still exist on the menu.
  Future<void> _loadFoodItems() async {
    final items = await _db.getFoodItems();
    if (!mounted) return;
    setState(() {
      _foodItems = items;
      final plan = widget.existingPlan;
      if (plan != null) {
        final menuIds = items.map((item) => item.id).toSet();
        _selectedIds.addAll(plan.items
            .map((item) => item.foodItemId)
            .whereType<int>()
            .where(menuIds.contains));
      }
      _isLoading = false;
    });
  }

  double get _targetCost => double.tryParse(_targetController.text.trim()) ?? 0;

  List<FoodItem> get _selectedItems =>
      _foodItems.where((item) => _selectedIds.contains(item.id)).toList();

  double get _totalCost =>
      _selectedItems.fold<double>(0, (sum, item) => sum + item.cost);

  /// Compares in cents so floating-point rounding can't cause false alarms.
  bool _exceedsTarget(double amount) =>
      (amount * 100).round() > (_targetCost * 100).round();

  /// Selects or deselects [item]. Selecting is blocked (with a message)
  /// if there is no target yet or the new total would go over it.
  void _onItemToggled(FoodItem item, bool selected) {
    if (!selected) {
      setState(() => _selectedIds.remove(item.id));
      return;
    }
    if (_targetCost <= 0) {
      showAppMessage(context, 'Enter a target cost before selecting items.',
          isError: true);
      return;
    }
    final newTotal = _totalCost + item.cost;
    if (_exceedsTarget(newTotal)) {
      showAppMessage(
        context,
        "Can't add ${item.name}: total would be ${formatCurrency(newTotal)}, "
        'over your ${formatCurrency(_targetCost)} target.',
        isError: true,
      );
      return;
    }
    setState(() => _selectedIds.add(item.id!));
  }

  /// Opens the date picker and stores the chosen date.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      helpText: 'Order plan date',
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  /// Saves a new plan, or updates the plan being edited.
  /// Only one plan is allowed per date.
  Future<void> _savePlan() async {
    final plan = OrderPlan(
      id: widget.existingPlan?.id,
      date: _selectedDate,
      targetCost: _targetCost,
      items: _selectedItems
          .map((item) => OrderPlanItem(
                foodItemId: item.id,
                name: item.name,
                cost: item.cost,
              ))
          .toList(),
    );

    setState(() => _isSaving = true);
    final planOnSameDate = await _db.getOrderPlanByDate(_selectedDate);
    if (!mounted) return;
    if (planOnSameDate != null && planOnSameDate.id != plan.id) {
      setState(() => _isSaving = false);
      showAppMessage(
        context,
        'A plan already exists for ${formatShortDate(_selectedDate)}. '
        'Edit it from the Order Plans tab.',
        isError: true,
      );
      return;
    }

    if (_isEditing) {
      await _db.updateOrderPlan(plan);
      if (!mounted) return;
      Navigator.of(context).pop(true);
      return;
    }

    await _db.insertOrderPlan(plan);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _selectedIds.clear();
    });
    showAppMessage(
        context, 'Order plan saved for ${formatShortDate(plan.date)}');
  }

  @override
  Widget build(BuildContext context) {
    final content = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              _buildPlanInputs(),
              _buildBudgetSummary(context),
              const Divider(height: 1),
              Expanded(child: _buildFoodList()),
              _buildSaveBar(),
            ],
          );

    if (!_isEditing) return content;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Order Plan')),
      body: content,
    );
  }

  Widget _buildPlanInputs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _targetController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              decoration: const InputDecoration(
                labelText: 'Target cost / day',
                prefixText: '\$ ',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(formatShortDate(_selectedDate)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSummary(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final target = _targetCost;
    final total = _totalCost;
    final isOverTarget = target > 0 && _exceedsTarget(total);
    final progress = target > 0 ? (total / target).clamp(0.0, 1.0).toDouble() : 0.0;

    final String status;
    if (target <= 0) {
      status = 'Enter a target cost to start selecting items';
    } else if (isOverTarget) {
      status = 'Over target by ${formatCurrency(total - target)} '
          '- remove some items';
    } else {
      status = '${formatCurrency(target - total)} left of '
          '${formatCurrency(target)}';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total: ${formatCurrency(total)}',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text('${_selectedIds.length} selected'),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: isOverTarget ? colors.error : colors.primary,
            backgroundColor: colors.surfaceContainerHighest,
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(color: isOverTarget ? colors.error : null),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodList() {
    if (_foodItems.isEmpty) {
      return const Center(
        child: Text('No food items yet. Add some from the Menu tab.'),
      );
    }
    final total = _totalCost;
    final hasTarget = _targetCost > 0;
    return ListView.builder(
      itemCount: _foodItems.length,
      itemBuilder: (context, index) {
        final item = _foodItems[index];
        final isSelected = _selectedIds.contains(item.id);
        final wouldExceed =
            !isSelected && hasTarget && _exceedsTarget(total + item.cost);
        return CheckboxListTile(
          value: isSelected,
          controlAffinity: ListTileControlAffinity.leading,
          onChanged: (checked) => _onItemToggled(item, checked ?? false),
          title: Text(item.name),
          subtitle: wouldExceed ? const Text('Would go over your target') : null,
          secondary: Text(
            formatCurrency(item.cost),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: wouldExceed ? Colors.grey : null,
            ),
          ),
        );
      },
    );
  }

  Widget _buildSaveBar() {
    final canSave = !_isSaving &&
        _selectedIds.isNotEmpty &&
        _targetCost > 0 &&
        !_exceedsTarget(_totalCost);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: canSave ? _savePlan : null,
            icon: Icon(_isEditing ? Icons.save : Icons.add_task),
            label: Text(_isEditing ? 'Update Order Plan' : 'Save Order Plan'),
          ),
        ),
      ),
    );
  }
}
