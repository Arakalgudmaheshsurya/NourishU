class NutrientIntakeRow {
  final int id; // int8 PK
  final double calories; // float8
  final double fat; // float8 (g)
  final double protein; // float8 (g)
  final double carbs; // float8 (g)
  final String? user; // varchar (legacy/display)
  final DateTime createdAt; // timestamp (UTC)
  final String dishName; // text
  final String dishId; // varchar
  final String userId; // uuid as string

  const NutrientIntakeRow({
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

  factory NutrientIntakeRow.fromMap(Map<String, dynamic> m) {
    num n(String k) => (m[k] as num?) ?? 0;
    String s(String k) => (m[k]?.toString()) ?? '';
    return NutrientIntakeRow(
      id: (m['id'] as int?) ?? int.tryParse(s('id')) ?? 0,
      calories: n('calories').toDouble(),
      fat: n('fat').toDouble(),
      protein: n('protein').toDouble(),
      carbs: n('carbs').toDouble(),
      user: m['user']?.toString(),
      createdAt: (m['created_at'] is DateTime)
          ? (m['created_at'] as DateTime).toUtc()
          : DateTime.parse(s('created_at')).toUtc(),
      dishName: s('dish_name'),
      dishId: s('dish_id'),
      userId: s('user_id'),
    );
  }
}

class DailyPoint {
  final DateTime day; // local midnight
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  DailyPoint({
    required this.day,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}
