class GenerationListItem {
  final String id;
  final DateTime createdAt;
  final String? mealType;
  final String status; // 'success' | 'failure'
  final String? units; // 'metric' | 'imperial' | null
  final List<_MiniRecipe> recipes; // shallow info

  GenerationListItem({
    required this.id,
    required this.createdAt,
    required this.mealType,
    required this.status,
    required this.units,
    required this.recipes,
  });
  factory GenerationListItem.fromRow(Map<String, dynamic> row) {
    final rxs = (row['recipes'] as List? ?? [])
        .map((e) => _MiniRecipe.fromRow(e as Map<String, dynamic>))
        .toList();
    return GenerationListItem(
      id: row['id'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      mealType: row['meal_type'] as String?,
      status: row['status'] as String,
      units: row['units'] as String?,
      recipes: rxs,
    );
  }

  int get recipeCount => recipes.length;
}

class _MiniRecipe {
  final String id;
  final int ordinal;
  final String dishName;
  final String? cuisine;
  final List<dynamic>? tags; // text[] comes back as List<dynamic>

  _MiniRecipe({
    required this.id,
    required this.ordinal,
    required this.dishName,
    required this.cuisine,
    required this.tags,
  });

  factory _MiniRecipe.fromRow(Map<String, dynamic> row) => _MiniRecipe(
    id: row['id'] as String,
    ordinal: (row['ordinal'] as num).toInt(),
    dishName: row['dish_name'] as String,
    cuisine: row['cuisine'] as String?,
    tags: row['tags'] as List?,
  );
}

class GenerationDetail {
  final String id;
  final DateTime createdAt;
  final String? mealType;
  final String status;
  final String? units;
  final List<Map<String, dynamic>>
  recipeRows; // raw child rows to map into your Recipe models

  GenerationDetail({
    required this.id,
    required this.createdAt,
    required this.mealType,
    required this.status,
    required this.units,
    required this.recipeRows,
  });

  factory GenerationDetail.fromRow(Map<String, dynamic> row) =>
      GenerationDetail(
        id: row['id'] as String,
        createdAt: DateTime.parse(row['created_at'] as String),
        mealType: row['meal_type'] as String?,
        status: row['status'] as String,
        units: row['units'] as String?,
        recipeRows: ((row['recipes'] as List?) ?? [])
            .cast<Map<String, dynamic>>(),
      );
}
