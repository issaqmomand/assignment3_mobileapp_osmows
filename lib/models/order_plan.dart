import '../utils/formatters.dart';

/// One food item inside an order plan (a row in `order_plan_items`).
/// The name and cost are copied at save time, so a saved plan keeps its
/// original prices even if the menu item is edited or deleted later.
class OrderPlanItem {
  const OrderPlanItem({
    this.id,
    this.foodItemId,
    required this.name,
    required this.cost,
  });

  final int? id;
  final int? foodItemId;
  final String name;
  final double cost;

  /// Builds an item from a database row.
  factory OrderPlanItem.fromMap(Map<String, Object?> map) {
    return OrderPlanItem(
      id: map['id'] as int?,
      foodItemId: map['food_item_id'] as int?,
      name: map['name'] as String,
      cost: (map['cost'] as num).toDouble(),
    );
  }

  /// Converts the item to a row linked to the plan with [planId].
  Map<String, Object?> toMap(int planId) {
    return {
      'plan_id': planId,
      'food_item_id': foodItemId,
      'name': name,
      'cost': cost,
    };
  }
}

/// A saved order plan: a date, a daily target cost and the chosen items.
class OrderPlan {
  const OrderPlan({
    this.id,
    required this.date,
    required this.targetCost,
    required this.items,
  });

  final int? id;
  final DateTime date;
  final double targetCost;
  final List<OrderPlanItem> items;

  /// Sum of the costs of every item in the plan.
  double get totalCost =>
      items.fold<double>(0, (sum, item) => sum + item.cost);

  /// Builds a plan from an `order_plans` row and its item rows.
  factory OrderPlan.fromMap(
      Map<String, Object?> map, List<OrderPlanItem> items) {
    return OrderPlan(
      id: map['id'] as int?,
      date: fromDatabaseDate(map['plan_date'] as String),
      targetCost: (map['target_cost'] as num).toDouble(),
      items: items,
    );
  }

  /// Converts the plan header to an `order_plans` row.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'plan_date': toDatabaseDate(date),
      'target_cost': targetCost,
    };
  }
}
