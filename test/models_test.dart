import 'package:flutter_test/flutter_test.dart';
import 'package:osmows_order_planner/database/seed_data.dart';
import 'package:osmows_order_planner/models/food_item.dart';
import 'package:osmows_order_planner/models/order_plan.dart';
import 'package:osmows_order_planner/utils/formatters.dart';

void main() {
  test('seed data has at least 20 food items', () {
    expect(seedFoodItems.length, greaterThanOrEqualTo(20));
  });

  test('FoodItem survives a round trip through a database map', () {
    const item = FoodItem(id: 3, name: 'Falafel Wrap', cost: 9.49);
    final copy = FoodItem.fromMap(item.toMap());
    expect(copy.id, 3);
    expect(copy.name, 'Falafel Wrap');
    expect(copy.cost, 9.49);
  });

  test('OrderPlan total is the sum of its items', () {
    final plan = OrderPlan(
      date: DateTime(2026, 11, 30),
      targetCost: 25,
      items: const [
        OrderPlanItem(name: 'Chicken Shawarma Wrap', cost: 10.99),
        OrderPlanItem(name: 'Seasoned Fries', cost: 4.99),
      ],
    );
    expect(plan.totalCost, closeTo(15.98, 0.001));
    expect(plan.toMap()['plan_date'], '2026-11-30');
  });

  test('database dates convert both ways', () {
    final date = DateTime(2026, 1, 5);
    expect(toDatabaseDate(date), '2026-01-05');
    expect(fromDatabaseDate('2026-01-05'), date);
  });
}
