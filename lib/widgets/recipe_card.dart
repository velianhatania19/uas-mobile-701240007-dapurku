import 'package:flutter/material.dart';

import '../models/recipe_model.dart';
import 'recipe_image.dart';

class RecipeCategoryStyle {
  final IconData icon;
  final List<Color> gradientColors;
  final Color badgeBgColor;
  final Color badgeTextColor;

  const RecipeCategoryStyle({
    required this.icon,
    required this.gradientColors,
    required this.badgeBgColor,
    required this.badgeTextColor,
  });

  static RecipeCategoryStyle of(String category) {
    switch (category) {
      case 'Sarapan':
        return const RecipeCategoryStyle(
          icon: Icons.free_breakfast_rounded,
          gradientColors: [Color(0xFFF6A63B), Color(0xFFE77C22)],
          badgeBgColor: Color(0xFFFFF3DF),
          badgeTextColor: Color(0xFFB35C0E),
        );
      case 'Makan Siang':
        return const RecipeCategoryStyle(
          icon: Icons.lunch_dining_rounded,
          gradientColors: [Color(0xFFE86F3A), Color(0xFFC94B24)],
          badgeBgColor: Color(0xFFFFECE3),
          badgeTextColor: Color(0xFFAB3B19),
        );
      case 'Makan Malam':
        return const RecipeCategoryStyle(
          icon: Icons.dinner_dining_rounded,
          gradientColors: [Color(0xFFC85A53), Color(0xFF98383D)],
          badgeBgColor: Color(0xFFFCEAEA),
          badgeTextColor: Color(0xFF8E2F34),
        );
      case 'Camilan':
        return const RecipeCategoryStyle(
          icon: Icons.bakery_dining_rounded,
          gradientColors: [Color(0xFFF2994A), Color(0xFFD97228)],
          badgeBgColor: Color(0xFFFFF0E2),
          badgeTextColor: Color(0xFFA85213),
        );
      case 'Minuman':
        return const RecipeCategoryStyle(
          icon: Icons.local_cafe_rounded,
          gradientColors: [Color(0xFF4CA69D), Color(0xFF2F7E79)],
          badgeBgColor: Color(0xFFE6F6F4),
          badgeTextColor: Color(0xFF216460),
        );
      case 'Kue & Dessert':
        return const RecipeCategoryStyle(
          icon: Icons.cake_rounded,
          gradientColors: [Color(0xFFE5738A), Color(0xFFC44B67)],
          badgeBgColor: Color(0xFFFDEBF0),
          badgeTextColor: Color(0xFF9E324D),
        );
      case 'Favorit':
        return const RecipeCategoryStyle(
          icon: Icons.favorite_rounded,
          gradientColors: [Color(0xFFEF5350), Color(0xFFC62828)],
          badgeBgColor: Color(0xFFFFEBEE),
          badgeTextColor: Color(0xFFC62828),
        );
      case 'Cepat':
        return const RecipeCategoryStyle(
          icon: Icons.bolt_rounded,
          gradientColors: [Color(0xFFFFA726), Color(0xFFEF6C00)],
          badgeBgColor: Color(0xFFFFF3E0),
          badgeTextColor: Color(0xFFE65100),
        );
      default:
        return const RecipeCategoryStyle(
          icon: Icons.restaurant_menu_rounded,
          gradientColors: [Color(0xFFE58343), Color(0xFFC85823)],
          badgeBgColor: Color(0xFFFFEFE5),
          badgeTextColor: Color(0xFFA34517),
        );
    }
  }
}

class RecipeCard extends StatelessWidget {
  final RecipeModel recipe;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  String _ingredientPreview(String raw) {
    final cleaned = raw
        .split('\n')
        .map(
          (line) =>
              line.replaceFirst(RegExp(r'^(?:[-•*]+|\d+\.)\s*'), '').trim(),
        )
        .where((line) => line.isNotEmpty)
        .take(3)
        .join(' • ');
    return cleaned.isEmpty ? 'Lihat detail bahan & langkah' : cleaned;
  }

  @override
  Widget build(BuildContext context) {
    final style = RecipeCategoryStyle.of(recipe.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF2E4D8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD96B27).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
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
            child: Row(
              children: [
                // Thumbnail ilustrasi kategori bergradasi + badge cepat saji
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: style.gradientColors,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: style.gradientColors.last.withValues(
                              alpha: 0.28,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child:
                            (recipe.imagePath != null &&
                                recipe.imagePath!.isNotEmpty)
                            ? RecipeImage(
                                imagePath: recipe.imagePath!,
                                fallbackBuilder: () =>
                                    _buildCategoryThumbnail(style),
                              )
                            : _buildCategoryThumbnail(style),
                      ),
                    ),
                    if (recipe.prepTime <= 20)
                      Positioned(
                        top: -5,
                        left: -5,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFB300),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            size: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D1E17),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.kitchen_outlined,
                            size: 12.5,
                            color: Color(0xFF9C8B82),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _ingredientPreview(recipe.ingredients),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF8C7B72),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: style.badgeBgColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  style.icon,
                                  size: 11.5,
                                  color: style.badgeTextColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  recipe.category,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: style.badgeTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _MetaBadge(
                            icon: Icons.schedule_rounded,
                            label: '${recipe.prepTime} mnt',
                            bgColor: const Color(0xFFFFF5EC),
                            fgColor: const Color(0xFFB5541B),
                          ),
                          _MetaBadge(
                            icon: Icons.people_alt_outlined,
                            label: '${recipe.servings} porsi',
                            bgColor: const Color(0xFFF6F2EE),
                            fgColor: const Color(0xFF6B5B53),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Material(
                  color: recipe.isFavorite
                      ? const Color(0xFFFFEBEE)
                      : const Color(0xFFF7F2EE),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onFavoriteToggle,
                    child: Tooltip(
                      message: recipe.isFavorite
                          ? 'Hapus dari favorit'
                          : 'Tandai favorit',
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Icon(
                            recipe.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            key: ValueKey(recipe.isFavorite),
                            size: 21,
                            color: recipe.isFavorite
                                ? const Color(0xFFE53935)
                                : const Color(0xFF8C7B72),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryThumbnail(RecipeCategoryStyle style) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          right: -8,
          bottom: -8,
          child: Icon(
            style.icon,
            size: 40,
            color: Colors.white.withValues(alpha: 0.16),
          ),
        ),
        Icon(style.icon, color: Colors.white, size: 30),
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;

  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}
