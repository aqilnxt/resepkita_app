import 'package:hive_ce/hive.dart';

part 'meal_model.g.dart';

/// Satu resep dari TheMealDB. Semua field dibaca defensif karena API sering
/// mengirim null atau string kosong (terutama dari endpoint filter.php).
// Bonus B: disimpan di Hive CE sebagai cache katalog untuk mode offline
@HiveType(typeId: 0)
class MealModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String category;
  @HiveField(3)
  final String area;
  @HiveField(4)
  final String thumbnail;
  @HiveField(5)
  final String instructions;
  @HiveField(6)
  final List<String> ingredients; // sudah digabung dengan takarannya, misal "200 g Chicken"
  @HiveField(7)
  final String youtubeUrl;

  /// Nama bahan tanpa takaran, sejajar dengan [ingredients]. Dipakai Daftar Belanja
  /// untuk menggabungkan bahan yang sama; sengaja tidak disimpan di Hive.
  final List<String> ingredientNames;

  const MealModel({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.thumbnail = '',
    this.instructions = '',
    this.ingredients = const [],
    this.youtubeUrl = '',
    this.ingredientNames = const [],
  });

  /// true jika data berasal dari filter.php yang belum memuat bahan & langkah.
  bool get isPartial => instructions.isEmpty;

  /// Langkah memasak bernomor. API kadang menulis "STEP 1" atau angka di baris sendiri,
  /// kadang satu paragraf panjang, jadi keduanya dirapikan di sini.
  List<String> get steps {
    final marker = RegExp(r'^(step\s*)?\d+[.):]?$', caseSensitive: false);
    // Beberapa resep menyisipkan baris simbol saja (misal "▢") di antara langkah
    final hasText = RegExp(r'[\p{L}\p{N}]', unicode: true);
    var parts = instructions
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        .where((line) => hasText.hasMatch(line) && !marker.hasMatch(line))
        .toList();
    if (parts.length <= 1 && instructions.isNotEmpty) {
      parts = instructions
          .split(RegExp(r'(?<=\.)\s+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return parts;
  }

  /// Info singkat untuk kartu, misal "Chicken • Japanese".
  String get subtitle => [category, area].where((e) => e.isNotEmpty).join(' • ');

  factory MealModel.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] as String?)?.trim() ?? '';

    final ingredients = <String>[];
    final names = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = read('strIngredient$i');
      if (ingredient.isEmpty) continue;
      final measure = read('strMeasure$i');
      ingredients.add(measure.isEmpty ? ingredient : '$measure $ingredient');
      names.add(ingredient);
    }

    return MealModel(
      id: read('idMeal'),
      name: read('strMeal').isEmpty ? 'Resep tanpa nama' : read('strMeal'),
      category: read('strCategory'),
      area: read('strArea'),
      thumbnail: read('strMealThumb'),
      instructions: read('strInstructions'),
      ingredients: ingredients,
      youtubeUrl: read('strYoutube'),
      ingredientNames: names,
    );
  }
}
