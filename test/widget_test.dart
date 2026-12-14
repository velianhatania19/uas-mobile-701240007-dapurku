import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:dapurku/main.dart';
import 'package:dapurku/models/recipe_model.dart';
import 'package:dapurku/providers/recipe_provider.dart';
import 'package:dapurku/screens/stats_screen.dart';
import 'package:dapurku/widgets/recipe_card.dart';

void main() {
  group('RecipeModel unit tests', () {
    test(
      'toMap, fromMap, dan copyWith bekerja dengan benar termasuk imagePath',
      () {
        final original = RecipeModel(
          id: 10,
          title: 'Mango Sticky Rice',
          category: 'Kue & Dessert',
          prepTime: 35,
          servings: 3,
          ingredients: '- 200 gr beras ketan',
          steps: '1. Kukus ketan',
          isFavorite: true,
          createdAt: '2026-12-14',
          imagePath: '/tmp/mango.jpg',
        );

        final map = original.toMap();
        expect(map['is_favorite'], 1);
        expect(map['image_path'], '/tmp/mango.jpg');

        final restored = RecipeModel.fromMap(map);
        expect(restored.id, 10);
        expect(restored.title, 'Mango Sticky Rice');
        expect(restored.isFavorite, isTrue);
        expect(restored.imagePath, '/tmp/mango.jpg');

        final cleared = restored.copyWith(
          clearImagePath: true,
          isFavorite: false,
        );
        expect(cleared.imagePath, isNull);
        expect(cleared.isFavorite, isFalse);
      },
    );
  });

  group('Widget tests', () {
    testWidgets('DapurKuApp menampilkan shell utama dan aksi navigasi', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const DapurKuApp());
      await tester.pump();

      expect(find.text('DapurKu'), findsOneWidget);
      expect(find.text('Mau masak spesial apa hari ini?'), findsOneWidget);
      expect(find.text('Tambah Resep'), findsOneWidget);
      expect(find.byIcon(Icons.bar_chart_rounded), findsOneWidget);
      expect(find.byIcon(Icons.favorite_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
    });

    testWidgets(
      'RecipeCard menampilkan info resep, angka takaran utuh, dan tombol favorit',
      (WidgetTester tester) async {
        var toggled = false;
        final sample = RecipeModel(
          id: 1,
          title: 'Mango Sticky Rice',
          category: 'Kue & Dessert',
          prepTime: 20,
          servings: 2,
          ingredients: '- 200 gr beras ketan\n- 200 ml santan kental',
          steps: '1. Kukus ketan',
          isFavorite: false,
          createdAt: '2026-12-14',
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RecipeCard(
                recipe: sample,
                onTap: () {},
                onFavoriteToggle: () => toggled = true,
              ),
            ),
          ),
        );

        expect(find.text('Mango Sticky Rice'), findsOneWidget);
        expect(find.text('Kue & Dessert'), findsOneWidget);
        expect(
          find.text('200 gr beras ketan • 200 ml santan kental'),
          findsOneWidget,
        );
        expect(find.text('20 mnt'), findsOneWidget);
        expect(find.text('2 porsi'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.favorite_border_rounded));
        expect(toggled, isTrue);
      },
    );

    testWidgets('StatsScreen merender halaman ringkasan grafik tanpa error', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => RecipeProvider(),
          child: const MaterialApp(home: StatsScreen()),
        ),
      );

      expect(find.text('Ringkasan & Grafik Resep'), findsOneWidget);
    });
  });
}
