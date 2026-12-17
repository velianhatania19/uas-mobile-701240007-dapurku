import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';
import 'favorite_screen.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

class StatsScreen extends StatelessWidget {
  final bool isTab;
  final ValueChanged<String>? onSelectCategory;
  final VoidCallback? onOpenFavorites;

  const StatsScreen({
    super.key,
    this.isTab = false,
    this.onSelectCategory,
    this.onOpenFavorites,
  });

  static const List<String> _categories = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
    'Minuman',
    'Kue & Dessert',
  ];

  void _filterAndGoHome(BuildContext context, String category) {
    if (onSelectCategory != null) {
      onSelectCategory!(category);
      return;
    }
    context.read<RecipeProvider>().setCategory(category);
    Navigator.pop(context);
  }

  void _showDurationRecipesSheet(
    BuildContext context,
    String title,
    List<RecipeModel> items,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFBF7),
      builder: (sheetCtx) {
        final maxHeight = MediaQuery.of(sheetCtx).size.height * 0.72;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title (${items.length} resep)',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D1E17),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'Belum ada resep di rentang durasi ini.',
                          style: TextStyle(color: Color(0xFF78675F)),
                        ),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final recipe = items[index];
                          final style = RecipeCategoryStyle.of(recipe.category);
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: style.badgeBgColor,
                              child: Icon(
                                style.icon,
                                size: 18,
                                color: style.badgeTextColor,
                              ),
                            ),
                            title: Text(
                              recipe.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${recipe.category} • ${recipe.prepTime} mnt',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.pop(sheetCtx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RecipeDetailScreen(recipe: recipe),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPhotoActionSheet(BuildContext context, List<RecipeModel> recipes) {
    final withoutPhoto = recipes
        .where((r) => r.imagePath == null || r.imagePath!.isEmpty)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFFFBF7),
      builder: (sheetCtx) {
        final maxHeight = MediaQuery.of(sheetCtx).size.height * 0.72;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Foto Resep dengan Kamera',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D1E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Buat resep baru atau pilih resep yang sudah ada untuk ditambahkan foto masakannya.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF78675F)),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFD96B27),
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RecipeFormScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_a_photo_rounded),
                    label: const Text('Tambah Resep Baru + Foto'),
                  ),
                  if (withoutPhoto.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Text(
                      'Atau tambahkan foto ke resep yang ada:',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4A372E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: withoutPhoto.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final recipe = withoutPhoto[index];
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            leading: const Icon(
                              Icons.camera_alt_outlined,
                              color: Color(0xFFD96B27),
                              size: 20,
                            ),
                            title: Text(
                              recipe.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(recipe.category),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () {
                              Navigator.pop(sheetCtx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RecipeFormScreen(existingRecipe: recipe),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isTab,
        title: const Text('Ringkasan & Grafik Resep'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Consumer<RecipeProvider>(
            builder: (context, provider, _) {
              final recipes = provider.recipes;
              if (recipes.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Belum ada data resep untuk ditampilkan dalam grafik.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF78675F)),
                    ),
                  ),
                );
              }

              final total = recipes.length;
              final favCount = provider.favoriteRecipes.length;
              final avgMinutes =
                  (recipes.fold<int>(0, (sum, r) => sum + r.prepTime) / total)
                      .round();
              final withPhotoCount = recipes
                  .where((r) => r.imagePath != null && r.imagePath!.isNotEmpty)
                  .length;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSummaryGrid(
                    context,
                    recipes: recipes,
                    total: total,
                    favCount: favCount,
                    avgMinutes: avgMinutes,
                    withPhotoCount: withPhotoCount,
                  ),
                  const SizedBox(height: 18),
                  _buildCategoryBarChart(context, recipes, total),
                  const SizedBox(height: 18),
                  _buildDurationBarChart(context, recipes, total),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid(
    BuildContext context, {
    required List<RecipeModel> recipes,
    required int total,
    required int favCount,
    required int avgMinutes,
    required int withPhotoCount,
  }) {
    final favPercent = ((favCount / total) * 100).round();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatSummaryCard(
                icon: Icons.menu_book_rounded,
                color: const Color(0xFFD96B27),
                bgColor: const Color(0xFFFFEFE3),
                value: '$total',
                label: 'Total Resep',
                onTap: () => _filterAndGoHome(context, 'Semua'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatSummaryCard(
                icon: Icons.favorite_rounded,
                color: const Color(0xFFE53935),
                bgColor: const Color(0xFFFFEBEE),
                value: '$favCount ($favPercent%)',
                label: 'Resep Favorit',
                onTap: () {
                  if (onOpenFavorites != null) {
                    onOpenFavorites!();
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoriteScreen()),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatSummaryCard(
                icon: Icons.schedule_rounded,
                color: const Color(0xFF2F7E79),
                bgColor: const Color(0xFFE6F6F4),
                value: '$avgMinutes mnt',
                label: 'Menu Cepat ≤20m',
                onTap: () => _filterAndGoHome(context, 'Cepat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatSummaryCard(
                icon: Icons.photo_camera_rounded,
                color: const Color(0xFF8E2F34),
                bgColor: const Color(0xFFFCEAEA),
                value: '$withPhotoCount / $total',
                label: 'Tambah Foto Resep',
                onTap: () => _showPhotoActionSheet(context, recipes),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryBarChart(
    BuildContext context,
    List<RecipeModel> recipes,
    int total,
  ) {
    final counts = <String, int>{
      for (final cat in _categories)
        cat: recipes.where((r) => r.category == cat).length,
    };
    final maxCount = counts.values.fold<int>(1, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2E4D8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD96B27).withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: Color(0xFFD96B27)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Grafik Resep per Kategori',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1E17),
                  ),
                ),
              ),
              Text(
                'Ketuk untuk filter',
                style: TextStyle(fontSize: 11, color: Color(0xFF8C7B72)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._categories.map((category) {
            final count = counts[category] ?? 0;
            final ratio = maxCount == 0 ? 0.0 : count / maxCount;
            final percent = ((count / total) * 100).round();
            final style = RecipeCategoryStyle.of(category);

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _filterAndGoHome(context, category),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(style.icon, size: 15, color: style.badgeTextColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2D1E17),
                            ),
                          ),
                        ),
                        Text(
                          '$count resep ($percent%)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: style.badgeTextColor,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: Color(0xFF9C8B82),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        height: 11,
                        width: double.infinity,
                        color: const Color(0xFFF6EFE8),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: ratio),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: value.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: style.gradientColors,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDurationBarChart(
    BuildContext context,
    List<RecipeModel> recipes,
    int total,
  ) {
    final fastList = recipes.where((r) => r.prepTime <= 20).toList();
    final mediumList = recipes
        .where((r) => r.prepTime > 20 && r.prepTime <= 45)
        .toList();
    final slowList = recipes.where((r) => r.prepTime > 45).toList();

    final buckets = [
      ('Cepat (≤ 20 mnt)', fastList, const Color(0xFF2E7D32)),
      ('Sedang (21–45 mnt)', mediumList, const Color(0xFFEF6C00)),
      ('Santai (> 45 mnt)', slowList, const Color(0xFFC62828)),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2E4D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.timelapse_rounded, color: Color(0xFFD96B27)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Distribusi Durasi Memasak',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1E17),
                  ),
                ),
              ),
              Text(
                'Ketuk untuk lihat',
                style: TextStyle(fontSize: 11, color: Color(0xFF8C7B72)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...buckets.map((bucket) {
            final label = bucket.$1;
            final list = bucket.$2;
            final color = bucket.$3;
            final ratio = total == 0 ? 0.0 : list.length / total;

            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _showDurationRecipesSheet(context, label, list),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 132,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4A372E),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFF6EFE8),
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${list.length}',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Color(0xFF9C8B82),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _StatSummaryCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String value;
  final String label;
  final VoidCallback onTap;

  const _StatSummaryCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF2E4D8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD96B27).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, size: 20, color: color),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Color(0xFFB39F94),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1E17),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF78675F),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
