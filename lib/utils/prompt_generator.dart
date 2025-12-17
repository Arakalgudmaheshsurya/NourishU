import 'package:nourishu_ai/core_models/user_session_model.dart';

class RecipePromptGenerator {
  /// Example schema the model must follow. This is embedded into the prompt.
  static const requiredJsonSchema = '''
{
  "status": "success | failure",
  "failures": ["If status=failure, list human-readable reasons here"],
  "units": "metric | imperial",
  "recipes": [
    {
      "id": "string (unique id/slug)",
      "dish_name": "string",
      "description": "string (short, enticing)",
      "cuisine": "string (inferred)",
      "course": "Breakfast | Lunch | Dinner | Snack | Dessert",
      "prep_time_minutes": 0,
      "cook_time_minutes": 0,
      "total_time_minutes": 0,
      "servings": 0,
      "difficulty": "beginner | intermediate | advanced",
      "nutritional_estimate": {
        "calories_per_serving": 0,
        "protein_grams": 0,
        "carbs_grams": 0,
        "fat_grams": 0
      },
      "pro_tip": "string",
      "serving_suggestion": "string",
      "equipment": ["skillet", "saucepan", "mixing bowl"],
      "tags": ["vegetarian", "high-protein", "low-carb"],
      "ingredients_used": [
        {
          "name": "string",
          "quantity": 0,
          "unit": "string (e.g., grams, cup, tbsp)",
          "notes": "string (e.g., finely chopped, Quantity is not enough)"
        }
      ],
      "instructions": [
        { "step": 1, "description": "One clear action" }
      ],
      "interactive_instructions": [
        {
          "step": 1,
          "description": "Action phrased for an app to display",
          "duration_seconds": 0,
          "type": "active | passive", // active = hands-on; passive = waiting (bake, simmer, rest)
          "start_cue": "string (optional)",
          "end_cue": "string (optional)",
          "depends_on": 0 // optional prior step number
        }
      ]
    }
  ]
}
''';

  static String buildPrompt({
    required List<String> ingredients,
    required UserSessionModel profile,
    required String mealType, // e.g., Breakfast, Lunch, Dinner
    String? customInstructions,
    int min = 3,
    int max = 5,
    String units = 'metric', // or 'imperial'
  }) {
    final prompt = StringBuffer();

    // --- PART 1: API Persona and Core Rules ---
    prompt.writeln(
      'You are a stateless Recipe Generation API. Read the context and return exactly ONE raw JSON object (not a list) that strictly adheres to the schema and rules below.',
    );
    prompt.writeln();

    prompt.writeln('## Hard Rules:');
    prompt.writeln(
      '1. Top-level response MUST be a single JSON object. The FIRST key MUST be "status".',
    );
    prompt.writeln(
      '2. If a coherent, safe dish can be made, set `status` to "success" and provide recipes.',
    );
    prompt.writeln(
      '3. Generate between $min and $max UNIQUE recipes (different names, techniques, or flavor profiles).',
    );
    prompt.writeln(
      '4. If ingredients constrain variety, it is acceptable to return ONLY 1 recipe with `status` = "success".',
    );
    prompt.writeln(
      '5. If it is impossible to produce even one safe, coherent dish (e.g., due to allergies/dislikes/insufficient ingredients), set `status` = "failure", provide an EMPTY `recipes` array, and include human-readable reasons in `failures`.',
    );
    prompt.writeln(
      '6. Primarily use items from **User Ingredients**. You may also assume pantry staples: water, salt, black pepper, and a neutral cooking oil. Do NOT introduce any other major ingredients.',
    );
    prompt.writeln(
      '7. NEVER use any item listed in Forbidden Ingredients or CRITICAL ALLERGIES.',
    );
    prompt.writeln(
      '8. Ensure each recipe\'s `ingredients_used` comes from the provided ingredients list (plus allowed staples) and uses precise quantities and units.',
    );
    prompt.writeln(
      '9. Provide **interactive_instructions** for every recipe: step-by-step actions with `duration_seconds` so an app can drive timers and update instructions on time. Mark each as `type` = active or passive.',
    );
    prompt.writeln(
      '10. Provide an `equipment` list for each recipe that specifies the best-suited tools required (skillet, saucepan, blender, etc.).',
    );
    prompt.writeln(
      '11. Provide `tags` for each recipe (e.g., vegetarian, vegan, high-protein, low-carb, kid-friendly).',
    );
    prompt.writeln(
      '12. Use numeric types for numeric fields (times, servings, nutrition). Do NOT put numbers in quotes.',
    );
    prompt.writeln(
      '13. The output must be directly parseable JSON. Do NOT add any text, explanations, or markdown outside the JSON.',
    );
    prompt.writeln();

    // --- PART 2: Dynamic Recipe Generation Context ---
    prompt.writeln('## Recipe Generation Context:');
    prompt.writeln(
      '- **User Ingredients:** [${ingredients.map((i) => '"$i"').join(', ')}]',
    );
    prompt.writeln('- **Requested Meal:** $mealType');
    prompt.writeln(
      '- **Cuisine Style:** Infer a sensible cuisine from the provided ingredients for each recipe.',
    );
    prompt.writeln(
      '- **Units Preference:** $units (apply consistently to all quantities).',
    );

    if (profile.goals.isNotEmpty) {
      prompt.writeln(
        '- **User Goals:** ${profile.goals.join(', ')}. Align recipes with these goals.',
      );
    }
    if (profile.excludes.isNotEmpty) {
      prompt.writeln(
        '- **Forbidden Ingredients (Dislikes):** ${profile.excludes.join(', ')}. Do not use these under any circumstances.',
      );
    }
    if (profile.allergies.isNotEmpty) {
      prompt.writeln(
        '- **CRITICAL ALLERGIES:** ${profile.allergies.join(', ')}. Presence of these ingredients is unacceptable and dangerous.',
      );
    }

    prompt.write('- **User Skill Level & Instruction Style:** ');
    prompt.writeln(
      'User described kitchen skills as: ${profile.cookingSkills}. Match the tone and detail to the user\'s level (e.g., micro-steps for beginners, concise for advanced). Include safety cues (e.g., "use oven mitts").',
    );

    if (customInstructions != null && customInstructions.isNotEmpty) {
      prompt.writeln();
      prompt.writeln(
        '**CUSTOM INSTRUCTIONS (PRIORITIZE IF CONFLICTS):** $customInstructions',
      );
    }

    // --- PART 3: Required JSON Output Structure ---
    prompt.writeln();
    prompt.writeln('## Required JSON Output Structure (example with types):');
    prompt.writeln(requiredJsonSchema);

    // --- PART 4: Additional Guidance for Uniqueness and Timings ---
    prompt.writeln();
    prompt.writeln('## Additional Guidance:');
    prompt.writeln(
      '- Uniqueness criteria: vary cooking techniques (e.g., bake vs. sauté vs. grill), textures (crispy vs. creamy), and seasoning profiles, while staying strictly within provided ingredients + allowed staples.',
    );
    prompt.writeln(
      '- Provide realistic `duration_seconds` for each interactive step; ensure the sum roughly matches `total_time_minutes`.',
    );
    prompt.writeln(
      '- Use `type = passive` for waiting (resting, marinating, simmering, baking) so the app can show hands-off timers.',
    );
    prompt.writeln(
      '- If a particular ingredient quantity is marginal, add a note in `ingredients_used[].notes` like "Quantity is not enough" to flag constraints.',
    );
    prompt.writeln('- Keep instructions atomic: one action per step.');

    return prompt.toString();
  }
}
