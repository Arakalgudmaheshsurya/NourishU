import 'package:nourishu_ai/features/nutritional_intake/models/nutritional_intake_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class NutrientsIntakeRepository {
  Future<List<NutrientIntakeRow>> fetchRange({
    required String userId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });
}

class SupabaseNutrientsIntakeRepository implements NutrientsIntakeRepository {
  final SupabaseClient supabase;
  SupabaseNutrientsIntakeRepository(this.supabase);

  @override
  Future<List<NutrientIntakeRow>> fetchRange({
    required String userId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async {
    final res = await supabase
        .from('nutrients_intake')
        .select()
        .eq('user_id', userId)
        .gte('created_at', fromUtc.toIso8601String())
        .lte('created_at', toUtc.toIso8601String())
        .order('created_at', ascending: true);

    final list = (res as List).cast<Map<String, dynamic>>();
    return list.map(NutrientIntakeRow.fromMap).toList();
  }
}
