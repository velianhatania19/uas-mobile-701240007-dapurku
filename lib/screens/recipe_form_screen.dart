import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/recipe_model.dart';
import '../providers/recipe_provider.dart';
import '../widgets/recipe_image.dart';

class RecipeFormScreen extends StatefulWidget {
  final RecipeModel? existingRecipe;

  const RecipeFormScreen({super.key, this.existingRecipe});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _prepTimeController;
  late TextEditingController _servingsController;
  late TextEditingController _ingredientsController;
  late TextEditingController _stepsController;

  final List<String> _categories = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Camilan',
    'Minuman',
    'Kue & Dessert',
  ];

  late String _selectedCategory;
  String? _imagePath;
  bool _isSaving = false;
  final ImagePicker _imagePicker = ImagePicker();

  bool get _isEditing => widget.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    final recipe = widget.existingRecipe;
    _titleController = TextEditingController(text: recipe?.title ?? '');
    _prepTimeController = TextEditingController(
      text: recipe != null ? recipe.prepTime.toString() : '',
    );
    _servingsController = TextEditingController(
      text: recipe != null ? recipe.servings.toString() : '',
    );
    _ingredientsController = TextEditingController(
      text: recipe?.ingredients ?? '',
    );
    _stepsController = TextEditingController(text: recipe?.steps ?? '');
    _selectedCategory = recipe?.category ?? _categories.first;
    _imagePath = recipe?.imagePath;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1200,
      );
      if (picked == null) return;

      final savedPath = await persistRecipeImage(picked);
      if (!mounted) return;
      setState(() => _imagePath = savedPath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak dapat mengakses kamera/galeri: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _prepTimeController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final provider = context.read<RecipeProvider>();
    final now = DateTime.now().toIso8601String().split('T').first;

    final recipeData = RecipeModel(
      id: widget.existingRecipe?.id,
      title: _titleController.text.trim(),
      category: _selectedCategory,
      prepTime: int.parse(_prepTimeController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      ingredients: _ingredientsController.text.trim(),
      steps: _stepsController.text.trim(),
      isFavorite: widget.existingRecipe?.isFavorite ?? false,
      createdAt: widget.existingRecipe?.createdAt ?? now,
      imagePath: _imagePath,
    );

    final success = _isEditing
        ? await provider.updateRecipe(recipeData)
        : await provider.addRecipe(recipeData);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Resep berhasil diperbarui!'
                : 'Resep baru berhasil disimpan!',
          ),
        ),
      );
      Navigator.pop(context, recipeData);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Terjadi kesalahan saat menyimpan',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Resep' : 'Tambah Resep Baru'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildPhotoSection(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Masakan / Resep',
                    hintText: 'Contoh: Nasi Goreng Kampung Spesial',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.fastfood_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama resep wajib diisi';
                    }
                    if (value.trim().length < 3) {
                      return 'Nama resep minimal 3 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _prepTimeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Waktu (menit)',
                          hintText: '20',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.timer_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Wajib diisi';
                          }
                          final numVal = int.tryParse(value.trim());
                          if (numVal == null || numVal <= 0) {
                            return 'Harus > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _servingsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Porsi',
                          hintText: '2',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.restaurant_outlined),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Wajib diisi';
                          }
                          final numVal = int.tryParse(value.trim());
                          if (numVal == null || numVal <= 0) {
                            return 'Harus > 0';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _ingredientsController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Daftar Bahan-bahan',
                    hintText: 'Tulis satu bahan per baris, misal:\n- 2 piring nasi putih\n- 2 siung bawang putih',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Daftar bahan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _stepsController,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Langkah Memasak',
                    hintText: 'Tulis urutan cara memasak secara bertahap...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Langkah memasak wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveForm,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Resep'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildPhotoSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAD9CA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.photo_camera_outlined,
                size: 18,
                color: Color(0xFFD96B27),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Foto Hasil Masakan (Opsional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2D1E17),
                  ),
                ),
              ),
              if (_imagePath != null)
                TextButton.icon(
                  onPressed: () => setState(() => _imagePath = null),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Hapus'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_imagePath != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 170,
                width: double.infinity,
                child: RecipeImage(
                  imagePath: _imagePath!,
                  fallbackBuilder: () => Container(
                    color: const Color(0xFFFFEFE3),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                      color: Color(0xFFD96B27),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ] else ...[
            Material(
              color: const Color(0xFFFFF7F0),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _pickImage(ImageSource.camera),
                child: Container(
                  height: 96,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF2DFCE)),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 28,
                        color: Color(0xFFD96B27),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Ketuk di sini untuk membuka kamera',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB5541B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded, size: 18),
                  label: const Text('Kamera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded, size: 18),
                  label: const Text('Galeri'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
