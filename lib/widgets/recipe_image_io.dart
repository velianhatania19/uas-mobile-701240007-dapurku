import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

Widget buildRecipeImage({
  required String imagePath,
  required BoxFit fit,
  required Widget Function() fallbackBuilder,
}) {
  final file = File(imagePath);
  if (!file.existsSync()) {
    return fallbackBuilder();
  }

  return Image.file(
    file,
    fit: fit,
    errorBuilder: (_, _, _) => fallbackBuilder(),
  );
}

/// Menyalin file foto dari cache kamera/galeri ke direktori permanen aplikasi.
Future<String> persistRecipeImage(XFile picked) async {
  try {
    final dbDir = await getDatabasesPath();
    final imagesDir = Directory(p.join(p.dirname(dbDir), 'recipe_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final ext = p.extension(picked.path).isEmpty
        ? '.jpg'
        : p.extension(picked.path);
    final fileName = 'recipe_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile = await File(picked.path)
        .copy(p.join(imagesDir.path, fileName));
    return savedFile.path;
  } catch (_) {
    return picked.path;
  }
}
