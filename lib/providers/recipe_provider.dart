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

  // Daftar resep tersaring berdasarkan pencarian & kategori/favorit/cepat saji
  List<RecipeModel> get filteredRecipes {
    return _recipes.where((recipe) {
      final matchesCategory =
          _selectedCategory == 'Semua' ||
          (_selectedCategory == 'Favorit' && recipe.isFavorite) ||
          (_selectedCategory == 'Cepat' && recipe.prepTime <= 20) ||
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

  // Daftar resep cepat (<= 20 menit)
  List<RecipeModel> get quickRecipes =>
      _recipes.where((recipe) => recipe.prepTime <= 20).toList();

  // Daftar menu pilihan untuk carousel inspirasi di dasbor awal
  List<RecipeModel> get featuredRecipes {
    if (_recipes.isEmpty) return [];
    final favs = _recipes.where((r) => r.isFavorite).toList();
    final others = _recipes.where((r) => !r.isFavorite).toList();
    return [...favs, ...others].take(5).toList();
  }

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

  // UPDATE Favorit: Tandai / hapus favorit secara responsif tanpa flicker loading
  Future<void> toggleFavorite(RecipeModel recipe) async {
    final updated = recipe.copyWith(isFavorite: !recipe.isFavorite);
    final index = _recipes.indexWhere((item) => item.id == recipe.id);

    if (index != -1) {
      _recipes[index] = updated;
      notifyListeners();
    }

    try {
      await _dbHelper.updateRecipe(updated);
    } catch (e) {
      if (index != -1) {
        _recipes[index] = recipe;
      }
      _errorMessage = 'Gagal memperbarui status favorit: $e';
      notifyListeners();
    }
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
