import 'package:flutter/foundation.dart';

import '../models/recipe_model.dart';
import '../services/recipe_catalog_service.dart';

class RecipeProvider extends ChangeNotifier {
  RecipeProvider(this._catalogService) {
    _recipes = _catalogService.getRecipes();
  }

  final RecipeCatalogService _catalogService;
  late List<RecipeModel> _recipes;

  List<RecipeModel> get allRecipes => List.unmodifiable(_recipes);
  List<RecipeModel> get featuredRecipes =>
      _recipes.take(5).toList(growable: false);
  List<RecipeModel> get favoriteRecipes =>
      _recipes.where((recipe) => recipe.isFavorite).toList(growable: false);

  List<RecipeModel> recommendationsForIngredients(List<String> ingredients) {
    final recommended = _catalogService.recommendRecipes(
      detectedIngredients: ingredients,
    );

    return recommended
        .map((recipe) => _recipeById(recipe.id) ?? recipe)
        .toList(growable: false);
  }

  List<String> matchedChipsFor(
    RecipeModel recipe,
    List<String> detectedIngredients,
    String language,
  ) {
    return _catalogService.ingredientChipsFor(
      recipe,
      detectedIngredients,
      language,
    );
  }

  RecipeModel? recipeById(String id) => _recipeById(id);

  void toggleFavorite(String recipeId) {
    _recipes = _recipes.map((recipe) {
      if (recipe.id != recipeId) return recipe;
      return recipe.copyWith(isFavorite: !recipe.isFavorite);
    }).toList(growable: false);
    notifyListeners();
  }

  RecipeModel _updateFavoriteState(RecipeModel recipe) {
    return _recipeById(recipe.id) ?? recipe;
  }

  RecipeModel? _recipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (_) {
      return null;
    }
  }

  List<RecipeModel> currentRecommendations(List<String> ingredients) {
    return recommendationsForIngredients(ingredients)
        .map(_updateFavoriteState)
        .toList(growable: false);
  }
}
