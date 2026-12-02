import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/app_messages.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/order_plan_card.dart';
import 'order_planner_screen.dart';

/// Query a plan by date and browse all saved plans (newest first).
/// Plans can be edited or deleted from here.
class OrderPlansScreen extends StatefulWidget {
  const OrderPlansScreen({super.key});

  @override
  State<OrderPlansScreen> createState() => _OrderPlansScreenState();
}

class _OrderPlansScreenState extends State<OrderPlansScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<OrderPlan> _plans = [];
  bool _isLoading = true;

  DateTime? _queryDate;
  OrderPlan? _queryResult;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  /// Loads every plan, ordered by date descending.
  Future<void> _loadPlans() async {
    final plans = await _db.getOrderPlans();
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _isLoading = false;
    });
  }

  /// Asks for a date, then looks up the plan saved for that date.
  Future<void> _queryByDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _queryDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      helpText: 'Find order plan for date',
    );
    if (picked == null) return;
    final plan = await _db.getOrderPlanByDate(picked);
    if (!mounted) return;
    setState(() {
      _queryDate = picked;
      _queryResult = plan;
    });
  }

  /// Reloads the list and re-runs the current date query.
  Future<void> _refreshAll() async {
    await _loadPlans();
    final queryDate = _queryDate;
    if (queryDate == null) return;
    final plan = await _db.getOrderPlanByDate(queryDate);
    if (!mounted) return;
    setState(() => _queryResult = plan);
  }

  /// Opens the planner in edit mode for [plan].
  Future<void> _editPlan(OrderPlan plan) async {
    final wasUpdated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OrderPlannerScreen(existingPlan: plan),
      ),
    );
    if (wasUpdated != true) return;
    await _refreshAll();
    if (!mounted) return;
    showAppMessage(context, 'Order plan updated');
  }

  /// Confirms, then deletes [plan] and its items.
  Future<void> _deletePlan(OrderPlan plan) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete order plan?',
      message:
          'The plan for ${formatDisplayDate(plan.date)} will be removed.',
    );
    if (!confirmed) return;
    await _db.deleteOrderPlan(plan.id!);
    await _refreshAll();
    if (!mounted) return;
    showAppMessage(context, 'Order plan deleted');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _refreshAll,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _buildQuerySection(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'All order plans (newest first)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_plans.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No order plans saved yet.'),
            )
          else
            for (final plan in _plans)
              OrderPlanCard(
                key: ValueKey('plan-${plan.id}'),
                plan: plan,
                onEdit: () => _editPlan(plan),
                onDelete: () => _deletePlan(plan),
              ),
        ],
      ),
    );
  }

  Widget _buildQuerySection(BuildContext context) {
    final queryDate = _queryDate;
    final result = _queryResult;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Find a plan by date',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _queryByDate,
              icon: const Icon(Icons.search),
              label: Text(queryDate == null
                  ? 'Pick a date'
                  : formatDisplayDate(queryDate)),
            ),
            if (queryDate != null) ...[
              const SizedBox(height: 12),
              if (result != null)
                OrderPlanCard(
                  key: ValueKey('query-${result.id}'),
                  plan: result,
                  initiallyExpanded: true,
                  margin: EdgeInsets.zero,
                  onEdit: () => _editPlan(result),
                  onDelete: () => _deletePlan(result),
                )
              else
                Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('No order plan found for '
                          '${formatDisplayDate(queryDate)}.'),
                    ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
