import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import '../widgets/order_plan_card.dart';

/// Query a plan by date and browse all saved plans (newest first).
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
