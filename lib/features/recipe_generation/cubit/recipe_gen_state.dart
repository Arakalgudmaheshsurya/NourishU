import 'package:nourishu_ai/features/recipe_generation/models/recipe_response.dart';

sealed class RecipeGenState {
  const RecipeGenState();
}

class RecipeGenIdle extends RecipeGenState {
  const RecipeGenIdle();
}

class RecipeGenLoading extends RecipeGenState {
  final String message;
  const RecipeGenLoading(this.message);
}

class RecipeGenSuccess extends RecipeGenState {
  final List<Recipe> recipes;
  const RecipeGenSuccess(this.recipes);
}

class RecipeGenFailure extends RecipeGenState {
  final List<String> errors;
  const RecipeGenFailure(this.errors);
}
