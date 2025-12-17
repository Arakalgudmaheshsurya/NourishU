import 'dart:convert';
import 'dart:developer';

import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nourishu_ai/core_models/user_session_model.dart';
import 'package:nourishu_ai/features/generated_recipe/generated_recipe_repo.dart';
import 'package:nourishu_ai/features/generated_recipe/presentation/recipe_history.dart';
import 'package:nourishu_ai/features/pantry/model/pantry_model.dart';
import 'package:nourishu_ai/features/recipe_generation/cubit/recipe_gen_state.dart';
import 'package:nourishu_ai/features/recipe_generation/models/recipe_response.dart';
import 'package:nourishu_ai/features/recipe_generation/recipe_repo.dart';
import 'package:nourishu_ai/main.dart';
import 'package:slugify/slugify.dart';

class RecipeGenCubit extends Cubit<RecipeGenState> {
  RecipeGenCubit(this._repo) : super(const RecipeGenIdle());

  final GeminiRecipeRepository _repo;

  generate({
    required List<PantryModel> pantry,
    required UserSessionModel user,
    required String mealType,
    required int min,
    required int max,
    String? customInstructions,
    required String Function({
      required List<String> ingredients,
      required UserSessionModel user,
      required String mealType,
      required int min,
      required int max,
      String? customInstructions,
    })
    promptBuilder,
  }) async {
    try {
      emit(const RecipeGenLoading('Assembling your prompt…'));

      final ingredients = pantry.map((e) => e.name).toList();

      final prompt = promptBuilder(
        ingredients: ingredients,
        user: user,
        mealType: mealType,
        min: min,
        max: max,
        customInstructions: customInstructions,
      );

      emit(const RecipeGenLoading('Talking to the chef (AI)…'));

      final result = await _repo.generateRecipes(prompt: prompt);

      if (result is RecipeSuccessResponse && result.recipes.isNotEmpty) {
        // Save it to the supabase database
        try {
          final genRes = await supabase
              .from('recipe_generations')
              .insert({
                'user_id': supabase.auth.currentUser!.id,
                'status': 'success',
                'units': "metric",
                'meal_type': mealType,
                'model_name': 'gemini-2.5-flash',
                'prompt': prompt,
                'prompt_hash': sha256.convert(utf8.encode(prompt)).toString(),
                'ingredients_snapshot': pantry.map((p) => p.toJson()).toList(),
                'goals_snapshot': user.goals,
                'excludes_snapshot': user.excludes,
                'allergies_snapshot': user.allergies,
                'skills_snapshot': user.cookingSkills,
                'raw_response': result.toJson(),
              })
              .select('id')
              .single();
          final generationId = genRes['id'] as String;
          final rows = <Map<String, dynamic>>[];
          for (var i = 0; i < result.recipes.length; i++) {
            final r = result.recipes[i];
            rows.add({
              'generation_id': generationId,
              'ordinal': i + 1,
              'slug': slugify(r.dishName), // optional
              'dish_name': r.dishName,
              'description': r.description,
              'cuisine': r.cuisine,
              'course': r.course,
              'prep_time_minutes': r.prepTimeMinutes,
              'cook_time_minutes': r.cookTimeMinutes,
              'total_time_minutes': r.totalTimeMinutes,
              'servings': r.servings,
              'difficulty': r.difficulty.name == 'unknown'
                  ? null
                  : r.difficulty.name,
              'protein': r.nutritionalEstimate.proteinGrams,
              'carbs': r.nutritionalEstimate.carbsGrams,
              'fats': r.nutritionalEstimate.fatGrams,
              'calories': r.nutritionalEstimate.caloriesPerServing,
              'pro_tip': r.proTip,
              'serving_suggestion': r.servingSuggestion,
              'tags': r.tags,
              'equipment': r.equipment,
            });
          }
          final recipesRes = await supabase
              .from('recipes')
              .insert(rows)
              .select('id, ordinal');

          final idByOrdinal = {
            for (final m in recipesRes as List)
              m['ordinal'] as int: m['id'] as String,
          };

          // 3) Insert ingredients + instructions
          for (var i = 0; i < result.recipes.length; i++) {
            final recipeId = idByOrdinal[i + 1]!;
            final r = result.recipes[i];

            if (r.ingredientsUsed.isNotEmpty) {
              await supabase.from('recipe_ingredients').insert([
                for (final ing in r.ingredientsUsed)
                  {
                    'recipe_id': recipeId,
                    'name': ing.name,
                    'quantity': ing.quantity,
                    'unit': ing.unit,
                    'notes': ing.notes,
                    // 'pantry_item_id': ... // link to your pantry item if applicable
                  },
              ]);
            }

            if (r.instructions.isNotEmpty) {
              await supabase.from('instructions').insert([
                for (final st in r.instructions)
                  {
                    'recipe_id': recipeId,
                    'step': st.step,
                    'description': st.description,
                  },
              ]);
            }

            if (r.interactiveInstructions.isNotEmpty) {
              await supabase.from('interactive_instructions').insert([
                for (final st in r.interactiveInstructions)
                  {
                    'recipe_id': recipeId,
                    'step': st.step,
                    'description': st.description,
                    'duration_seconds': st.durationSeconds,
                    'type': st.type.name == 'unknown' ? null : st.type.name,
                    'start_cue': st.startCue,
                    'end_cue': st.endCue,
                    'depends_on': st.dependsOn,
                  },
              ]);
            }
          }

          // (Optional) record which pantry items fed into the generation
          await supabase.from('generation_selected_ingredients').insert([
            for (final p in pantry)
              {'generation_id': generationId, 'pantry_item_id': p.id},
          ]);

          GenerationsRepo repo = GenerationsRepo(supabase);
          final detail = await repo.loadGenerationDetail(generationId);

          final recipes = detail.recipeRows
              .map((row) => toRecipeFromDbRow(row))
              .toList();

          emit(RecipeGenSuccess(recipes));
        } catch (e) {
          log("====================");
          log(e.toString());
          log("====================");
        }
      } else if (result is RecipeFailureResponse) {
        emit(
          RecipeGenFailure(
            result.failures.isEmpty
                ? const ['Generation failed.']
                : result.failures,
          ),
        );
      } else {
        emit(
          const RecipeGenFailure([
            'Unknown response format. Please try again.',
          ]),
        );
      }
    } catch (e) {
      emit(RecipeGenFailure(['Network or parsing error: $e']));
    }
  }
}
