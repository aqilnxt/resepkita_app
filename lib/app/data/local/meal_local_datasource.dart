import 'package:hive_ce/hive.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';

/// Bonus B: cache katalog awal di Hive CE agar Home tetap terisi saat mode pesawat.
class MealLocalDataSource {
  static const boxName = 'meals_cache';

  Box<MealModel> get _box => Hive.box<MealModel>(boxName);

  List<MealModel> getCachedMeals() => _box.values.toList();

  Future<void> cacheMeals(List<MealModel> meals) async {
    await _box.clear();
    await _box.addAll(meals);
  }
}
