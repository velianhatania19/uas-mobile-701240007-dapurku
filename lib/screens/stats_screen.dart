import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const List<String> _categories = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
    'Minuman',
    'Kue & Dessert',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan & Grafik Resep')),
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
              final quickCount = provider.quickRecipes.length;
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
                    total: total,
                    favCount: favCount,
                    quickCount: quickCount,
                    avgMinutes: avgMinutes,
                    withPhotoCount: withPhotoCount,
                  ),
                  const SizedBox(height: 18),
                  _buildCategoryBarChart(recipes, total),
                  const SizedBox(height: 18),
                  _buildDurationBarChart(recipes, total),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid({
    required int total,
    required int favCount,
    required int quickCount,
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
                label: 'Rata-rata Masak',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatSummaryCard(
                icon: Icons.photo_camera_rounded,
                color: const Color(0xFF8E2F34),
                bgColor: const Color(0xFFFCEAEA),
                value: '$withPhotoCount / $total',
                label: 'Resep Berfoto ($quickCount cepat)',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryBarChart(List<RecipeModel> recipes, int total) {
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
              Text(
                'Grafik Resep per Kategori',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D1E17),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._categories.map((category) {
            final count = counts[category] ?? 0;
            final ratio = maxCount == 0 ? 0.0 : count / maxCount;
            final percent = ((count / total) * 100).round();
            final style = RecipeCategoryStyle.of(category);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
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
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDurationBarChart(List<RecipeModel> recipes, int total) {
    final fast = recipes.where((r) => r.prepTime <= 20).length;
    final medium = recipes
        .where((r) => r.prepTime > 20 && r.prepTime <= 45)
        .length;
    final slow = recipes.where((r) => r.prepTime > 45).length;

    final buckets = [
      ('Cepat (≤ 20 mnt)', fast, const Color(0xFF2E7D32)),
      ('Sedang (21–45 mnt)', medium, const Color(0xFFEF6C00)),
      ('Santai (> 45 mnt)', slow, const Color(0xFFC62828)),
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
              Text(
                'Distribusi Durasi Memasak',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D1E17),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...buckets.map((bucket) {
            final label = bucket.$1;
            final count = bucket.$2;
            final color = bucket.$3;
            final ratio = total == 0 ? 0.0 : count / total;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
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
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$count',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                  ),
                ],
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

  const _StatSummaryCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF2E4D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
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
            style: const TextStyle(fontSize: 12, color: Color(0xFF78675F)),
          ),
        ],
      ),
    );
  }
}
