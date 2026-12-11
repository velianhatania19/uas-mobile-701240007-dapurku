import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import 'recipe_form_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final RecipeModel recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late RecipeModel _currentRecipe;
  late int _targetServings;

  @override
  void initState() {
    super.initState();
    _currentRecipe = widget.recipe;
    _targetServings = widget.recipe.servings;
  }

  // Menyesuaikan angka takaran bahan jika jumlah porsi diubah
  String _scaleIngredients(String rawIngredients) {
    if (_currentRecipe.servings <= 0 ||
        _targetServings == _currentRecipe.servings) {
      return rawIngredients;
    }

    final factor = _targetServings / _currentRecipe.servings;
    final numberRegex = RegExp(r'(?<!\w)(\d+(?:[.,]\d+)?)(?!\w)');

    return rawIngredients.replaceAllMapped(numberRegex, (match) {
      final rawNum = match.group(1)!.replaceAll(',', '.');
      final parsed = double.tryParse(rawNum);
      if (parsed == null) return match.group(0)!;

      final scaled = parsed * factor;
      if ((scaled - scaled.roundToDouble()).abs() < 0.01) {
        return scaled.round().toString();
      }
      return scaled.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    });
  }

  Future<void> _confirmAndDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Resep?'),
        content: Text(
          'Resep "${_currentRecipe.title}" akan dihapus secara permanen dari DapurKu. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final recipeId = _currentRecipe.id;
    if (recipeId == null) return;

    final provider = context.read<RecipeProvider>();
    final success = await provider.deleteRecipe(recipeId);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Resep berhasil dihapus')));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal menghapus resep'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _openEditScreen() async {
    final updated = await Navigator.push<RecipeModel>(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeFormScreen(existingRecipe: _currentRecipe),
      ),
    );

    if (updated != null && mounted) {
      setState(() {
        _currentRecipe = updated;
        _targetServings = updated.servings;
      });
    }
  }

  Future<void> _handleFavoriteToggle() async {
    final provider = context.read<RecipeProvider>();
    await provider.toggleFavorite(_currentRecipe);
    if (!mounted) return;
    setState(() {
      _currentRecipe = _currentRecipe.copyWith(
        isFavorite: !_currentRecipe.isFavorite,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Resep'),
        actions: [
          IconButton(
            onPressed: _handleFavoriteToggle,
            tooltip: _currentRecipe.isFavorite
                ? 'Hapus dari favorit'
                : 'Tandai favorit',
            icon: Icon(
              _currentRecipe.isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: _currentRecipe.isFavorite ? Colors.red : null,
            ),
          ),
          IconButton(
            onPressed: _openEditScreen,
            tooltip: 'Edit resep',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _confirmAndDelete,
            tooltip: 'Hapus resep',
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _currentRecipe.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.category, size: 16),
                label: Text(_currentRecipe.category),
              ),
              Chip(
                avatar: const Icon(Icons.schedule, size: 16),
                label: Text('${_currentRecipe.prepTime} menit'),
              ),
              Chip(
                avatar: const Icon(Icons.calendar_today, size: 16),
                label: Text('Dibuat: ${_currentRecipe.createdAt}'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Penyesuaian Porsi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Bawaan resep: ${_currentRecipe.servings} porsi',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: _targetServings > 1
                            ? () => setState(() => _targetServings--)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '$_targetServings porsi',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _targetServings++),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bahan-bahan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                _scaleIngredients(_currentRecipe.ingredients),
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Langkah Memasak',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                _currentRecipe.steps,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
