import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

Widget buildRecipeImage({
  required String imagePath,
  required BoxFit fit,
  required Widget Function() fallbackBuilder,
}) {
  return Image.network(
    imagePath,
    fit: fit,
    errorBuilder: (_, _, _) => fallbackBuilder(),
  );
}

Future<String> persistRecipeImage(XFile picked) async {
  return picked.path;
}
