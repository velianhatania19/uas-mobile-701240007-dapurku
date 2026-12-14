class RecipeModel {
  final int? id;
  final String title;
  final String category;
  final int prepTime; // dalam menit
  final int servings; // jumlah porsi
  final String ingredients;
  final String steps;
  final bool isFavorite;
  final String createdAt;
  final String? imagePath;

  RecipeModel({
    this.id,
    required this.title,
    required this.category,
    required this.prepTime,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
    required this.createdAt,
    this.imagePath,
  });

  // Mengubah objek RecipeModel menjadi Map untuk disimpan ke SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'prep_time': prepTime,
      'servings': servings,
      'ingredients': ingredients,
      'steps': steps,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt,
      'image_path': imagePath,
    };
  }

  // Mengubah Map dari SQLite kembali menjadi objek RecipeModel
  factory RecipeModel.fromMap(Map<String, dynamic> map) {
    return RecipeModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: map['category'] as String,
      prepTime: map['prep_time'] as int,
      servings: map['servings'] as int,
      ingredients: map['ingredients'] as String,
      steps: map['steps'] as String,
      isFavorite: (map['is_favorite'] as int) == 1,
      createdAt: map['created_at'] as String,
      imagePath: map['image_path'] as String?,
    );
  }

  // Mempermudah salin objek saat proses edit atau ubah status favorit
  RecipeModel copyWith({
    int? id,
    String? title,
    String? category,
    int? prepTime,
    int? servings,
    String? ingredients,
    String? steps,
    bool? isFavorite,
    String? createdAt,
    String? imagePath,
    bool clearImagePath = false,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      prepTime: prepTime ?? this.prepTime,
      servings: servings ?? this.servings,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
    );
  }
}
