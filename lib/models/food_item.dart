/// A menu item and its cost, stored in the `food_items` table.
class FoodItem {
  const FoodItem({this.id, required this.name, required this.cost});

  /// Null until the item has been inserted into the database.
  final int? id;
  final String name;
  final double cost;

  /// Builds a FoodItem from a database row.
  factory FoodItem.fromMap(Map<String, Object?> map) {
    return FoodItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      cost: (map['cost'] as num).toDouble(),
    );
  }

  /// Converts the item to a row for insert/update.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'cost': cost,
    };
  }
}
