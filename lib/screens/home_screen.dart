import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';
import 'about_screen.dart';
import 'favorite_screen.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Random _random = Random();

  final List<String> _filterCategories = [
    'Semua',
    'Favorit',
    'Cepat',
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
    'Minuman',
    'Kue & Dessert',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().loadRecipes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi, Koki!';
    if (hour < 15) return 'Selamat Siang, Koki!';
    if (hour < 18) return 'Selamat Sore, Koki!';
    return 'Selamat Malam, Koki!';
  }

  IconData _greetingIcon() {
    final hour = DateTime.now().hour;
    if (hour < 11) return Icons.wb_twilight_rounded;
    if (hour < 17) return Icons.wb_sunny_rounded;
    return Icons.nights_stay_rounded;
  }

  void _resetFilters(RecipeProvider provider) {
    _searchController.clear();
    provider.setSearchQuery('');
    provider.setCategory('Semua');
  }

  void _openRandomRecipe(RecipeProvider provider) {
    final list = provider.recipes;
    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada resep untuk diacak.')),
      );
      return;
    }
    final picked = list[_random.nextInt(list.length)];
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: picked)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFBF7),
        surfaceTintColor: Colors.transparent,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE07234), Color(0xFFF09854)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD96B27).withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.soup_kitchen_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DapurKu',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: Color(0xFF2D1E17),
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Koleksi Resep Rumahan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8C7B72),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Consumer<RecipeProvider>(
            builder: (context, provider, _) => IconButton(
              onPressed: () => _openRandomRecipe(provider),
              tooltip: 'Inspirasi Menu Acak',
              icon: const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFD96B27),
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatsScreen()),
              );
            },
            tooltip: 'Grafik Ringkasan',
            icon: const Icon(Icons.bar_chart_rounded, color: Color(0xFF6B4E3D)),
          ),
          Consumer<RecipeProvider>(
            builder: (context, provider, _) {
              final favCount = provider.favoriteRecipes.length;
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FavoriteScreen()),
                  );
                },
                tooltip: 'Resep Favorit',
                icon: Badge(
                  isLabelVisible: favCount > 0,
                  backgroundColor: const Color(0xFFE53935),
                  label: Text(
                    '$favCount',
                    style: const TextStyle(fontSize: 10),
                  ),
                  child: const Icon(
                    Icons.favorite_outline_rounded,
                    color: Color(0xFF6B4E3D),
                  ),
                ),
              );
            },
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
            tooltip: 'Tentang Aplikasi',
            icon: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF6B4E3D),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Consumer<RecipeProvider>(
            builder: (context, provider, _) {
              final items = provider.filteredRecipes;
              final showFeatured =
                  !provider.isLoading &&
                  provider.featuredRecipes.isNotEmpty &&
                  provider.searchQuery.isEmpty;

              return RefreshIndicator(
                color: const Color(0xFFD96B27),
                onRefresh: provider.loadRecipes,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: _buildHeroBanner(provider),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                        child: _buildSearchBar(provider),
                      ),
                    ),
                    if (showFeatured)
                      SliverToBoxAdapter(
                        child: _buildFeaturedSection(provider),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(top: showFeatured ? 14 : 0),
                        child: _buildCategoryChips(provider),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                        child: _buildSectionHeader(provider, items.length),
                      ),
                    ),
                    ..._buildBodySlivers(
                      context,
                      provider,
                      colorScheme,
                      items.length,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFD96B27),
        foregroundColor: Colors.white,
        elevation: 3,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RecipeFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah Resep',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(RecipeProvider provider) {
    final totalCount = provider.recipes.length;
    final favCount = provider.favoriteRecipes.length;
    final quickCount = provider.quickRecipes.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD96B27), Color(0xFFE7823F), Color(0xFFF3A162)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD96B27).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -12,
            bottom: -18,
            child: Icon(
              Icons.restaurant_rounded,
              size: 98,
              color: Colors.white.withValues(alpha: 0.14),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _greetingIcon(),
                    size: 16,
                    color: Colors.white.withValues(alpha: 0.95),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _greetingText(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.94),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (kIsWeb)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Mode Web',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Mau masak spesial apa hari ini?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Catat bumbu rahasia & atur porsi masak dengan praktis.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroStatPill(
                    icon: Icons.menu_book_rounded,
                    label: '$totalCount Resep',
                    onTap: () => provider.setCategory('Semua'),
                  ),
                  _HeroStatPill(
                    icon: Icons.favorite_rounded,
                    label: '$favCount Favorit',
                    onTap: () => provider.setCategory('Favorit'),
                  ),
                  _HeroStatPill(
                    icon: Icons.bolt_rounded,
                    label: '$quickCount Cepat ≤20m',
                    onTap: () => provider.setCategory('Cepat'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection(RecipeProvider provider) {
    final featured = provider.featuredRecipes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 19,
                color: Color(0xFFD96B27),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Inspirasi Masak Hari Ini',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1E17),
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _openRandomRecipe(provider),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEFE3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shuffle_rounded,
                        size: 13.5,
                        color: Color(0xFFB5541B),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Pilihkan',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB5541B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final recipe = featured[index];
              return _FeaturedRecipeTile(
                recipe: recipe,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecipeDetailScreen(recipe: recipe),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(RecipeProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E2D5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: provider.setSearchQuery,
        decoration: InputDecoration(
          hintText: 'Cari nama resep atau bahan...',
          hintStyle: const TextStyle(color: Color(0xFF9C8B82), fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFFD96B27),
          ),
          suffixIcon: provider.searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: const Color(0xFF8C7B72),
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(RecipeProvider provider) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _filterCategories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _filterCategories[index];
          final isSelected = provider.selectedCategory == category;
          final style = RecipeCategoryStyle.of(category);
          final chipIcon = category == 'Semua'
              ? Icons.apps_rounded
              : style.icon;

          return ChoiceChip(
            showCheckmark: false,
            avatar: Icon(
              chipIcon,
              size: 16,
              color: isSelected ? Colors.white : const Color(0xFFB5541B),
            ),
            label: Text(
              category,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
                color: isSelected ? Colors.white : const Color(0xFF4A372E),
              ),
            ),
            selected: isSelected,
            selectedColor: const Color(0xFFD96B27),
            backgroundColor: Colors.white,
            side: BorderSide(
              color: isSelected
                  ? const Color(0xFFD96B27)
                  : const Color(0xFFEAD9CA),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            onSelected: (_) => provider.setCategory(category),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(RecipeProvider provider, int visibleCount) {
    final isFiltering =
        provider.selectedCategory != 'Semua' || provider.searchQuery.isNotEmpty;
    final title = provider.selectedCategory == 'Semua'
        ? (provider.searchQuery.isNotEmpty
              ? 'Hasil Pencarian'
              : 'Koleksi Resep')
        : 'Kategori: ${provider.selectedCategory}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D1E17),
            ),
          ),
        ),
        Row(
          children: [
            if (isFiltering)
              TextButton(
                onPressed: () => _resetFilters(provider),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: const Color(0xFFD96B27),
                ),
                child: const Text('Reset'),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFE3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$visibleCount menu',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFB5541B),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildBodySlivers(
    BuildContext context,
    RecipeProvider provider,
    ColorScheme colorScheme,
    int itemCount,
  ) {
    if (provider.isLoading) {
      return [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: Color(0xFFD96B27)),
            ),
          ),
        ),
      ];
    }

    if (provider.errorMessage != null) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF6D4D0)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: 36,
                      color: colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Oops, gagal memuat resep',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B5B53),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonalIcon(
                    onPressed: provider.loadRecipes,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    final items = provider.filteredRecipes;

    if (items.isEmpty) {
      final hasFilter =
          provider.selectedCategory != 'Semua' ||
          provider.searchQuery.isNotEmpty;

      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFF2E4D8)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEFE3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      hasFilter
                          ? Icons.search_off_rounded
                          : Icons.menu_book_rounded,
                      size: 38,
                      color: const Color(0xFFD96B27),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    hasFilter
                        ? 'Resep tidak ditemukan'
                        : 'Belum ada catatan resep',
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D1E17),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasFilter
                        ? 'Coba ubah kata kunci pencarian atau pilih kategori lain.'
                        : 'Tekan tombol "Tambah Resep" untuk mulai mencatat resep andalanmu.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF78675F),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (hasFilter)
                    OutlinedButton.icon(
                      onPressed: () => _resetFilters(provider),
                      icon: const Icon(Icons.filter_alt_off_rounded),
                      label: const Text('Tampilkan Semua Resep'),
                    )
                  else
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD96B27),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RecipeFormScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Buat Resep Pertama'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final recipe = items[index];
            return RecipeCard(
              recipe: recipe,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailScreen(recipe: recipe),
                  ),
                );
              },
              onFavoriteToggle: () => provider.toggleFavorite(recipe),
            );
          },
        ),
      ),
    ];
  }
}

class _HeroStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HeroStatPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: Colors.white),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedRecipeTile extends StatelessWidget {
  final RecipeModel recipe;
  final VoidCallback onTap;

  const _FeaturedRecipeTile({required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = RecipeCategoryStyle.of(recipe.category);

    return SizedBox(
      width: 215,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: style.gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: style.gradientColors.last.withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Stack(
              children: [
                Positioned(
                  right: -12,
                  bottom: -14,
                  child: Icon(
                    style.icon,
                    size: 74,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(style.icon, size: 11, color: Colors.white),
                                const SizedBox(width: 4),
                                Text(
                                  recipe.category,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (recipe.isFavorite)
                            const Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 12.5,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${recipe.prepTime} mnt • ${recipe.servings} porsi',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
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
