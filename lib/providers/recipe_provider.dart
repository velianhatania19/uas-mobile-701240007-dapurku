import 'package:flutter/material.dart';

import '../models/recipe_model.dart';
import '../services/database_helper.dart';

class RecipeProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<RecipeModel> _recipes = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';

  List<RecipeModel> get recipes => _recipes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Daftar resep tersaring berdasarkan pencarian & kategori/favorit
  List<RecipeModel> get filteredRecipes {
    return _recipes.where((recipe) {
      final matchesCategory =
          _selectedCategory == 'Semua' ||
          (_selectedCategory == 'Favorit' && recipe.isFavorite) ||
          recipe.category == _selectedCategory;
      final query = _searchQuery.toLowerCase().trim();
      final matchesSearch =
          query.isEmpty ||
          recipe.title.toLowerCase().contains(query) ||
          recipe.ingredients.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  // Daftar khusus resep favorit
  List<RecipeModel> get favoriteRecipes =>
      _recipes.where((recipe) => recipe.isFavorite).toList();

  // READ: Muat semua data resep dari SQLite
  Future<void> loadRecipes() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _recipes = await _dbHelper.getAllRecipes();
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar resep: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE: Tambah resep baru
  Future<bool> addRecipe(RecipeModel recipe) async {
    try {
      await _dbHelper.insertRecipe(recipe);
      await loadRecipes();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menyimpan resep: $e';
      notifyListeners();
      return false;
    }
  }

  // UPDATE: Perbarui resep
  Future<bool> updateRecipe(RecipeModel recipe) async {
    try {
      await _dbHelper.updateRecipe(recipe);
      await loadRecipes();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui resep: $e';
      notifyListeners();
      return false;
    }
  }

  // UPDATE Favorit: Tandai / hapus favorit
  Future<void> toggleFavorite(RecipeModel recipe) async {
    final updated = recipe.copyWith(isFavorite: !recipe.isFavorite);
    await updateRecipe(updated);
  }

  // DELETE: Hapus resep
  Future<bool> deleteRecipe(int id) async {
    try {
      await _dbHelper.deleteRecipe(id);
      await loadRecipes();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus resep: $e';
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}
