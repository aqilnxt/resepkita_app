import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';

void main() {
  test('bahan dan takaran digabung, field kosong atau null diabaikan', () {
    final meal = MealModel.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'Masak.',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': ' ',
      'strIngredient3': '',
      'strIngredient4': null,
    });
    expect(meal.ingredients, ['3/4 cup soy sauce', 'water']);
    expect(meal.subtitle, 'Chicken • Japanese');
    expect(meal.isPartial, isFalse);
  });

  test('data parsial dari filter.php tidak membuat crash', () {
    final meal = MealModel.fromJson({'idMeal': '1', 'strMeal': null, 'strArea': null});
    expect(meal.name, 'Resep tanpa nama');
    expect(meal.subtitle, '');
    expect(meal.thumbnail, '');
    expect(meal.isPartial, isTrue);
  });
}
