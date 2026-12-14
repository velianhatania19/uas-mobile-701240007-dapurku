import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'recipe_image_web.dart'
    if (dart.library.io) 'recipe_image_io.dart'
    as impl;

/// Menyimpan foto resep secara permanen pada platform yang mendukung file lokal.
Future<String> persistRecipeImage(XFile picked) {
  return impl.persistRecipeImage(picked);
}

/// Menampilkan foto resep secara aman untuk Android/Mobile (File) maupun Web (URL).
class RecipeImage extends StatelessWidget {
  final String imagePath;
  final BoxFit fit;
  final Widget Function() fallbackBuilder;

  const RecipeImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    required this.fallbackBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return impl.buildRecipeImage(
      imagePath: imagePath,
      fit: fit,
      fallbackBuilder: fallbackBuilder,
    );
  }
}
