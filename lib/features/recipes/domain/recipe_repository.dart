import 'recipe_entity.dart';

class RecipeResult {
  final bool success;
  final String message;
  final Recipe? data;

  RecipeResult({required this.success, required this.message, this.data});
}

abstract class RecipeRepository {
  Future<List<Recipe>> getRecipes();
  Future<Recipe> getRecipeById(int id);
  Future<RecipeResult> addRecipe(Recipe recipe, {String? imagePath});
  Future<RecipeResult> updateRecipe(Recipe recipe, {String? imagePath});
  Future<List<Recipe>> searchRecipes(String query);
}
