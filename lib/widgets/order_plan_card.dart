import 'package:flutter/material.dart';

import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Expandable card showing a plan's date, totals and its food items.
class OrderPlanCard extends StatelessWidget {
  const OrderPlanCard({
    super.key,
    required this.plan,
    this.initiallyExpanded = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  final OrderPlan plan;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: CircleAvatar(
          backgroundColor: AppBrand.gold,
          foregroundColor: AppBrand.charcoal,
          child: Text('${plan.date.day}'),
        ),
        title: Text(
          formatDisplayDate(plan.date),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${plan.items.length} item(s) · ${formatCurrency(plan.totalCost)}'
          ' of ${formatCurrency(plan.targetCost)} target',
        ),
        children: [
          for (final item in plan.items)
            ListTile(
              dense: true,
              leading: const Icon(Icons.fastfood, size: 20),
              title: Text(item.name),
              trailing: Text(formatCurrency(item.cost)),
            ),
        ],
      ),
    );
  }
}
