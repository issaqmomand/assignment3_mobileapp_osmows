import '../models/food_item.dart';

/// The 20+ menu items inserted the first time the database is created,
/// so the app opens with a full menu right after install.
const List<FoodItem> seedFoodItems = [
  FoodItem(name: 'Chicken on the Rocks', cost: 14.49),
  FoodItem(name: 'Beef on the Rocks', cost: 15.49),
  FoodItem(name: 'Mixed on the Rocks', cost: 15.99),
  FoodItem(name: 'Falafel on the Rocks', cost: 13.49),
  FoodItem(name: 'Chicken Shawarma Wrap', cost: 10.99),
  FoodItem(name: 'Beef Shawarma Wrap', cost: 11.99),
  FoodItem(name: 'Falafel Wrap', cost: 9.49),
  FoodItem(name: 'Chicken Shawarma Plate', cost: 16.99),
  FoodItem(name: 'Beef Shawarma Plate', cost: 17.99),
  FoodItem(name: 'Chicken Shawarma Poutine', cost: 13.99),
  FoodItem(name: 'Chicken Shawarma Salad', cost: 12.99),
  FoodItem(name: 'Seasoned Fries', cost: 4.99),
  FoodItem(name: 'Garlic Potatoes', cost: 5.49),
  FoodItem(name: 'Hummus & Pita', cost: 6.49),
  FoodItem(name: 'Fattoush Salad', cost: 7.49),
  FoodItem(name: 'Lentil Soup', cost: 5.99),
  FoodItem(name: 'Extra Garlic Sauce', cost: 0.99),
  FoodItem(name: 'Baklava', cost: 3.99),
  FoodItem(name: 'Rice Pudding', cost: 3.49),
  FoodItem(name: 'Canned Pop', cost: 1.99),
  FoodItem(name: 'Mango Juice', cost: 2.99),
  FoodItem(name: 'Bottled Water', cost: 1.79),
];
