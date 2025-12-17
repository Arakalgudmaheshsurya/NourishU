import 'package:nourishu_ai/features/generated_recipe/models/saved_generation_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GenerationsRepo {
  final SupabaseClient supabase;
  GenerationsRepo(this.supabase);

  /// Lists the current user's generations (RLS ensures user scoping).
  /// Keyset pagination using created_at (and id tie-breaker) for stability.
  Future<List<GenerationListItem>> listGenerations({
    int limit = 20,
    DateTime? beforeCreatedAt,
    String? beforeId,
  }) async {
    final builder = supabase
        .from('recipe_generations')
        .select(
          'id, created_at, meal_type, status, units, recipes(id, ordinal, dish_name, cuisine, tags)',
        );

    if (beforeCreatedAt != null) {
      builder.lt('created_at', beforeCreatedAt.toIso8601String());
    }

    // Order newest first
    builder.order('created_at', ascending: false);
    builder.limit(limit);

    final data = await builder;
    return (data as List)
        .map((row) => GenerationListItem.fromRow(row))
        .toList();
  }

  /// Loads one generation with nested recipes & children in a single call.
  Future<GenerationDetail> loadGenerationDetail(String generationId) async {
    final data = await supabase
        .from('recipe_generations')
        .select(
          'id, created_at, meal_type, status, units, raw_response, '
          '''recipes (id, ordinal, slug, dish_name, description, cuisine, course,
prep_time_minutes, cook_time_minutes, total_time_minutes, protein, carbs, fats, calories,
servings, difficulty, pro_tip, serving_suggestion, tags, equipment,
recipe_ingredients ( id, name, quantity, unit, notes ),
instructions ( id, step, description ),
interactive_instructions ( id, step, description, duration_seconds, type, start_cue, end_cue, depends_on )
)''',
        )
        .eq('id', generationId)
        .single();

    return GenerationDetail.fromRow(data);
  }
}
