// Dart/Flutter models for the Recipe Generation API response.
// Fault-tolerant parsing with safe helpers and fallbacks.
// No external packages required.

// -----------------------------
// ENUMS
// -----------------------------

enum ApiStatus { success, failure, unknown }

enum Units { metric, imperial, unknown }

enum Difficulty { beginner, intermediate, advanced, unknown }

enum StepType { active, passive, unknown }

ApiStatus apiStatusFromString(Object? v) {
  final s = (v ?? '').toString().toLowerCase().trim();
  switch (s) {
    case 'success':
      return ApiStatus.success;
    case 'failure':
      return ApiStatus.failure;
    default:
      return ApiStatus.unknown;
  }
}

Units unitsFromString(Object? v) {
  final s = (v ?? '').toString().toLowerCase().trim();
  switch (s) {
    case 'metric':
      return Units.metric;
    case 'imperial':
      return Units.imperial;
    default:
      return Units.unknown;
  }
}

Difficulty difficultyFromString(Object? v) {
  final s = (v ?? '').toString().toLowerCase().trim();
  switch (s) {
    case 'beginner':
      return Difficulty.beginner;
    case 'intermediate':
      return Difficulty.intermediate;
    case 'advanced':
      return Difficulty.advanced;
    default:
      return Difficulty.unknown;
  }
}

StepType stepTypeFromString(Object? v) {
  final s = (v ?? '').toString().toLowerCase().trim();
  switch (s) {
    case 'active':
      return StepType.active;
    case 'passive':
      return StepType.passive;
    default:
      return StepType.unknown;
  }
}

// -----------------------------
// SAFE JSON HELPERS
// -----------------------------

T? _cast<T>(Object? v) => v is T ? v : null;

String _asString(Object? v, {String fallback = ''}) {
  if (v == null) return fallback;
  if (v is String) return v;
  return v.toString();
}

int _asInt(Object? v, {int fallback = 0}) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  final s = v.toString();
  final parsed = int.tryParse(s);
  if (parsed != null) return parsed;
  final parsedDouble = double.tryParse(s);
  return parsedDouble?.round() ?? fallback;
}

double _asDouble(Object? v, {double fallback = 0.0}) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  final parsed = double.tryParse(v.toString());
  return parsed ?? fallback;
}

List<T> _asListOf<T>(Object? v, T Function(Object?) mapper) {
  if (v is List) {
    return v.map((e) => mapper(e)).whereType<T>().toList();
  }
  return <T>[];
}

List<String> _asStringList(Object? v) {
  if (v is List) {
    return v.map((e) => _asString(e)).where((s) => s.isNotEmpty).toList();
  }
  return <String>[];
}

Map<String, Object?> _asMap(Object? v) {
  if (v is Map<String, Object?>) return v;
  if (v is Map) {
    // Try best-effort cast
    return v.map((key, value) => MapEntry(key.toString(), value));
  }
  return <String, Object?>{};
}

// -----------------------------
// ROOT POLYMORPHIC RESPONSE
// -----------------------------

abstract class RecipeApiResponse {
  final ApiStatus status;
  final List<String> failures; // empty for success
  final Units units; // metric | imperial | unknown

  const RecipeApiResponse({
    required this.status,
    required this.failures,
    required this.units,
  });

  factory RecipeApiResponse.fromJson(Map<String, Object?> json) {
    final status = apiStatusFromString(json['status']);
    final failures = _asStringList(json['failures']);
    final units = unitsFromString(json['units']);

    if (status == ApiStatus.failure) {
      return RecipeFailureResponse(
        status: status,
        failures: failures,
        units: units,
      );
    }

    final recipesJson = json['recipes'];
    final recipes = _asListOf<Recipe>(
      recipesJson,
      (o) => Recipe.fromJson(_asMap(o)),
    );

    return RecipeSuccessResponse(
      status: status == ApiStatus.unknown && recipes.isEmpty
          ? ApiStatus.failure
          : ApiStatus.success,
      failures: failures,
      units: units,
      recipes: recipes,
    );
  }

  Map<String, Object?> toJson();
}

class RecipeSuccessResponse extends RecipeApiResponse {
  final List<Recipe> recipes;

  const RecipeSuccessResponse({
    required super.status,
    required super.failures,
    required super.units,
    required this.recipes,
  });

  factory RecipeSuccessResponse.fromJson(Map<String, Object?> json) {
    final base = RecipeApiResponse.fromJson(json);
    if (base is RecipeSuccessResponse) return base;
    // If the incoming JSON says failure but contains recipes, try to recover.
    final recipes = _asListOf<Recipe>(
      json['recipes'],
      (o) => Recipe.fromJson(_asMap(o)),
    );
    return RecipeSuccessResponse(
      status: ApiStatus.success,
      failures: _asStringList(json['failures']),
      units: unitsFromString(json['units']),
      recipes: recipes,
    );
  }

  @override
  Map<String, Object?> toJson() => {
    'status': 'success',
    'failures': failures,
    'units': units.name,
    'recipes': recipes.map((e) => e.toJson()).toList(),
  };
}

class RecipeFailureResponse extends RecipeApiResponse {
  const RecipeFailureResponse({
    required super.status,
    required super.failures,
    required super.units,
  });

  factory RecipeFailureResponse.fromJson(Map<String, Object?> json) =>
      RecipeFailureResponse(
        status: ApiStatus.failure,
        failures: _asStringList(json['failures']),
        units: unitsFromString(json['units']),
      );

  @override
  Map<String, Object?> toJson() => {
    'status': 'failure',
    'failures': failures,
    'units': units.name,
    'recipes': <Object?>[],
  };
}

// -----------------------------
// RECIPE TREE
// -----------------------------

class Recipe {
  final String id;
  final String dishName;
  final String description;
  final String cuisine;
  final String course; // Breakfast | Lunch | Dinner | Snack | Dessert
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int totalTimeMinutes;
  final int servings;
  final Difficulty difficulty;
  final NutritionalEstimate nutritionalEstimate;
  final String proTip;
  final String servingSuggestion;
  final List<String> equipment; // best options list
  final List<String> tags; // dietary / lifestyle
  final List<Ingredient> ingredientsUsed;
  final List<StepInstruction> instructions;
  final List<InteractiveInstruction> interactiveInstructions;

  const Recipe({
    required this.id,
    required this.dishName,
    required this.description,
    required this.cuisine,
    required this.course,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.totalTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.nutritionalEstimate,
    required this.proTip,
    required this.servingSuggestion,
    required this.equipment,
    required this.tags,
    required this.ingredientsUsed,
    required this.instructions,
    required this.interactiveInstructions,
  });

  factory Recipe.fromJson(Map<String, Object?> json) => Recipe(
    id: _asString(json['id']),
    dishName: _asString(json['dish_name']),
    description: _asString(json['description']),
    cuisine: _asString(json['cuisine']),
    course: _asString(json['course']),
    prepTimeMinutes: _asInt(json['prep_time_minutes']),
    cookTimeMinutes: _asInt(json['cook_time_minutes']),
    totalTimeMinutes: _asInt(json['total_time_minutes']),
    servings: _asInt(json['servings'], fallback: 1),
    difficulty: difficultyFromString(json['difficulty']),
    nutritionalEstimate: NutritionalEstimate.fromJson(
      _asMap(json['nutritional_estimate']),
    ),
    proTip: _asString(json['pro_tip']),
    servingSuggestion: _asString(json['serving_suggestion']),
    equipment: _asStringList(json['equipment']),
    tags: _asStringList(json['tags']),
    ingredientsUsed: _asListOf<Ingredient>(
      json['ingredients_used'],
      (o) => Ingredient.fromJson(_asMap(o)),
    ),
    instructions: _asListOf<StepInstruction>(
      json['instructions'],
      (o) => StepInstruction.fromJson(_asMap(o)),
    ),
    interactiveInstructions: _asListOf<InteractiveInstruction>(
      json['interactive_instructions'],
      (o) => InteractiveInstruction.fromJson(_asMap(o)),
    ),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'dish_name': dishName,
    'description': description,
    'cuisine': cuisine,
    'course': course,
    'prep_time_minutes': prepTimeMinutes,
    'cook_time_minutes': cookTimeMinutes,
    'total_time_minutes': totalTimeMinutes,
    'servings': servings,
    'difficulty': _difficultyToString(difficulty),
    'nutritional_estimate': nutritionalEstimate.toJson(),
    'pro_tip': proTip,
    'serving_suggestion': servingSuggestion,
    'equipment': equipment,
    'tags': tags,
    'ingredients_used': ingredientsUsed.map((e) => e.toJson()).toList(),
    'instructions': instructions.map((e) => e.toJson()).toList(),
    'interactive_instructions': interactiveInstructions
        .map((e) => e.toJson())
        .toList(),
  };
}

String _difficultyToString(Difficulty d) {
  switch (d) {
    case Difficulty.beginner:
      return 'beginner';
    case Difficulty.intermediate:
      return 'intermediate';
    case Difficulty.advanced:
      return 'advanced';
    case Difficulty.unknown:
    default:
      return 'unknown';
  }
}

class NutritionalEstimate {
  final double caloriesPerServing;
  final double proteinGrams;
  final double carbsGrams;
  final double fatGrams;

  const NutritionalEstimate({
    required this.caloriesPerServing,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
  });

  factory NutritionalEstimate.fromJson(Map<String, Object?> json) =>
      NutritionalEstimate(
        caloriesPerServing: _asDouble(json['calories_per_serving']),
        proteinGrams: _asDouble(json['protein_grams']),
        carbsGrams: _asDouble(json['carbs_grams']),
        fatGrams: _asDouble(json['fat_grams']),
      );

  Map<String, Object?> toJson() => {
    'calories_per_serving': caloriesPerServing,
    'protein_grams': proteinGrams,
    'carbs_grams': carbsGrams,
    'fat_grams': fatGrams,
  };
}

class Ingredient {
  final String name;
  final double quantity; // allow fractions via double
  final String unit;
  final String notes;

  const Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.notes,
  });

  factory Ingredient.fromJson(Map<String, Object?> json) => Ingredient(
    name: _asString(json['name']),
    quantity: _asDouble(json['quantity']),
    unit: _asString(json['unit']),
    notes: _asString(json['notes']),
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'notes': notes,
  };
}

class StepInstruction {
  final int step;
  final String description;

  const StepInstruction({required this.step, required this.description});

  factory StepInstruction.fromJson(Map<String, Object?> json) =>
      StepInstruction(
        step: _asInt(json['step'], fallback: 1),
        description: _asString(json['description']),
      );

  Map<String, Object?> toJson() => {'step': step, 'description': description};
}

class InteractiveInstruction {
  final int step;
  final String description;
  final int durationSeconds; // for app timers
  final StepType type; // active | passive | unknown
  final String startCue; // optional ("When oil shimmers...")
  final String endCue; // optional ("Edges golden brown")
  final int? dependsOn; // optional prior step number

  const InteractiveInstruction({
    required this.step,
    required this.description,
    required this.durationSeconds,
    required this.type,
    required this.startCue,
    required this.endCue,
    this.dependsOn,
  });

  factory InteractiveInstruction.fromJson(Map<String, Object?> json) =>
      InteractiveInstruction(
        step: _asInt(json['step'], fallback: 1),
        description: _asString(json['description']),
        durationSeconds: _asInt(json['duration_seconds']),
        type: stepTypeFromString(json['type']),
        startCue: _asString(json['start_cue']),
        endCue: _asString(json['end_cue']),
        dependsOn: json['depends_on'] == null
            ? null
            : _asInt(json['depends_on']),
      );

  Map<String, Object?> toJson() => {
    'step': step,
    'description': description,
    'duration_seconds': durationSeconds,
    'type': _stepTypeToString(type),
    'start_cue': startCue,
    'end_cue': endCue,
    'depends_on': dependsOn,
  };
}

String _stepTypeToString(StepType t) {
  switch (t) {
    case StepType.active:
      return 'active';
    case StepType.passive:
      return 'passive';
    case StepType.unknown:
    default:
      return 'unknown';
  }
}

// -----------------------------
// CONVENIENCE: TOP-LEVEL PARSE FUNCTIONS
// -----------------------------

RecipeApiResponse parseRecipeApiResponse(Object? json) {
  final map = _asMap(json);
  return RecipeApiResponse.fromJson(map);
}

// Optionally add copyWiths if needed by your app state management.
