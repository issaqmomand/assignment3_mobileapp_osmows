import 'package:flutter/material.dart';

import '../models/order_plan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

enum _PlanAction { edit, delete }

/// Expandable card showing a plan's date, totals and its food items.
/// Edit/delete menu is shown only when the callbacks are provided.
class OrderPlanCard extends StatelessWidget {
  const OrderPlanCard({
    super.key,
    required this.plan,
    this.onEdit,
    this.onDelete,
    this.initiallyExpanded = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  final OrderPlan plan;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool initiallyExpanded;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final hasActions = onEdit != null || onDelete != null;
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
        trailing: hasActions ? _buildActionsMenu() : null,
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

  Widget _buildActionsMenu() {
    return PopupMenuButton<_PlanAction>(
      onSelected: (action) {
        if (action == _PlanAction.edit) {
          onEdit?.call();
        } else {
          onDelete?.call();
        }
      },
      itemBuilder: (_) => [
        if (onEdit != null)
          const PopupMenuItem(
            value: _PlanAction.edit,
            child: ListTile(leading: Icon(Icons.edit), title: Text('Edit')),
          ),
        if (onDelete != null)
          const PopupMenuItem(
            value: _PlanAction.delete,
            child: ListTile(
              leading: Icon(Icons.delete_outline),
              title: Text('Delete'),
            ),
          ),
      ],
    );
  }
}
