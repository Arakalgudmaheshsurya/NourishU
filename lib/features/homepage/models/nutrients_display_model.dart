import 'dart:convert';

class Dish {
  final int id;
  final double calories;
  final double fat;
  final double protein;
  final double carbs;
  final String user;
  final String createdAt;
  final String dishName;
  final String dishId;
  final String userId;

  Dish({
    required this.id,
    required this.calories,
    required this.fat,
    required this.protein,
    required this.carbs,
    required this.user,
    required this.createdAt,
    required this.dishName,
    required this.dishId,
    required this.userId,
  });

  factory Dish.fromJson(Map<String, dynamic> json) {
    return Dish(
      id: json['id'],
      calories: json['calories'],
      fat: json['fats'],
      protein: json['protein'],
      carbs: json['carbs'],
      user: json['user'],
      createdAt: json['created_at'],
      dishName: json['dish_name'],
      dishId: json['dish_id'],
      userId: json['user_id'],
    );
  }
}

NutrientsAggregate nutrientsAggregateFromJson(String str) {
  final data = json.decode(str) as List<dynamic>;
  return NutrientsAggregate.fromJsonList(data);
}

class NutrientsAggregate {
  final List<Dish> dishes;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;

  NutrientsAggregate({
    required this.dishes,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFats,
  });

  factory NutrientsAggregate.fromJsonList(List<dynamic> jsonList) {
    final dishes = jsonList.map((e) => Dish.fromJson(e)).toList();

    final totalCalories = dishes.fold<double>(
      0,
      (sum, dish) => sum + dish.calories,
    );
    final totalProtein = dishes.fold<double>(
      0,
      (sum, dish) => sum + dish.protein,
    );
    final totalCarbs = dishes.fold<double>(0, (sum, dish) => sum + dish.carbs);
    final totalFats = dishes.fold<double>(0, (sum, dish) => sum + dish.fat);

    return NutrientsAggregate(
      dishes: dishes,
      totalCalories: totalCalories,
      totalProtein: totalProtein,
      totalCarbs: totalCarbs,
      totalFats: totalFats,
    );
  }
}
