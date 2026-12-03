/// Satu resep dari TheMealDB. Semua field dibaca defensif karena API sering
/// mengirim null atau string kosong (terutama dari endpoint filter.php).
class MealModel {
  final String id;
  final String name;
  final String category;
  final String area;
  final String thumbnail;
  final String instructions;
  final List<String> ingredients; // sudah digabung dengan takarannya, misal "200 g Chicken"
  final String youtubeUrl;

  const MealModel({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.thumbnail = '',
    this.instructions = '',
    this.ingredients = const [],
    this.youtubeUrl = '',
  });

  /// true jika data berasal dari filter.php yang belum memuat bahan & langkah.
  bool get isPartial => instructions.isEmpty;

  /// Info singkat untuk kartu, misal "Chicken • Japanese".
  String get subtitle => [category, area].where((e) => e.isNotEmpty).join(' • ');

  factory MealModel.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] as String?)?.trim() ?? '';

    final ingredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = read('strIngredient$i');
      if (ingredient.isEmpty) continue;
      final measure = read('strMeasure$i');
      ingredients.add(measure.isEmpty ? ingredient : '$measure $ingredient');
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
    );
  }
}
