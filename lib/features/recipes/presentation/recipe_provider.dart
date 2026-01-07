import 'package:flutter/material.dart';
import '../../../../core/errors/failure.dart';
import '../domain/recipe_entity.dart';
import '../domain/recipe_repository.dart';
import '../data/recipe_repository_impl.dart';

class RecipeProvider extends ChangeNotifier {
  final RecipeRepositoryImpl _repository;

  RecipeProvider(this._repository);

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;

  List<Recipe> _filteredRecipes = [];
  List<Recipe> get filteredRecipes => _filteredRecipes;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _fetchError;
  String? get fetchError => _fetchError;

  String? _saveError;
  String? get saveError => _saveError;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  Future<void> fetchRecipes() async {
    _isLoading = true;
    _fetchError = null;
    notifyListeners();

    try {
      _recipes = await _repository.getRecipes();
      _applyFilter();
    } on Failure catch (e) {
      _fetchError = e.message;
    } catch (e) {
      _fetchError = 'Failed to load recipes';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    if (_selectedCategory == 'All') {
      _filteredRecipes = List.from(_recipes);
    } else {
      _filteredRecipes = _recipes.where((r) => r.category == _selectedCategory).toList();
    }
  }

  Future<RecipeResult> addRecipe(Recipe recipe, {String? imagePath}) async {
    _isLoading = true;
    _saveError = null; 
    notifyListeners();
    try {
      final result = await _repository.addRecipe(recipe, imagePath: imagePath);
      if (result.success) {
        _recipes.add(recipe);
        _applyFilter();
      } else {
        _saveError = result.message;
      }
      notifyListeners();
      return result;
    } catch (e) {
      _saveError = 'Unexpected error: $e';
      notifyListeners();
      return RecipeResult(success: false, message: _saveError!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<RecipeResult> updateRecipe(Recipe recipe, {String? imagePath}) async {
    _isLoading = true;
    _saveError = null; 
    notifyListeners();
    try {
      final result = await _repository.updateRecipe(recipe, imagePath: imagePath);
      if (result.success) {
        final index = _recipes.indexWhere((r) => r.id == recipe.id);
        if (index != -1) {
          _recipes[index] = recipe;
          _applyFilter();
        }
      } else {
        _saveError = result.message;
      }
      notifyListeners();
      return result;
    } catch (e) {
      _saveError = 'Unexpected error: $e';
      notifyListeners();
      return RecipeResult(success: false, message: _saveError!);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchRecipes(String query) {
    if (query.isEmpty) {
      _applyFilter();
    } else {
      _filteredRecipes = _recipes.where((r) => 
        r.title.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    notifyListeners();
  }
}
