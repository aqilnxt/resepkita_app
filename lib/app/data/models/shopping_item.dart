import 'meal_model.dart';

/// Satu bahan di Daftar Belanja, gabungan dari semua resep yang memakainya.
class ShoppingItem {
  const ShoppingItem({required this.key, required this.name, required this.uses});

  /// Nama bahan huruf kecil, dipakai sebagai ID centang.
  final String key;
  final String name;

  /// Takaran per resep, misal "100g · Flan".
  final List<String> uses;
}

/// Gabungkan bahan dari beberapa resep: bahan bernama sama (tanpa beda huruf besar/kecil)
/// jadi satu item, diurutkan sesuai abjad.
List<ShoppingItem> buildShoppingList(List<MealModel> meals) {
  final names = <String, String>{};
  final uses = <String, List<String>>{};
  for (final meal in meals) {
    for (final (i, name) in meal.ingredientNames.indexed) {
      final key = name.toLowerCase();
      names.putIfAbsent(key, () => name);
      final full = i < meal.ingredients.length ? meal.ingredients[i] : name;
      final measure = full.length > name.length
          ? full.substring(0, full.length - name.length).trim()
          : '';
      uses.putIfAbsent(key, () => []).add(measure.isEmpty ? meal.name : '$measure · ${meal.name}');
    }
  }
  final keys = names.keys.toList()..sort();
  return [for (final k in keys) ShoppingItem(key: k, name: names[k]!, uses: uses[k]!)];
}
