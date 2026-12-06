import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/models/shopping_item.dart';

void main() {
  test('bahan yang sama dari beberapa resep digabung jadi satu item', () {
    final flan = MealModel.fromJson({
      'idMeal': '1',
      'strMeal': 'Flan',
      'strIngredient1': 'Sugar',
      'strMeasure1': '100g',
      'strIngredient2': 'Milk',
      'strMeasure2': '350g',
    });
    final pancake = MealModel.fromJson({
      'idMeal': '2',
      'strMeal': 'Pancake',
      'strIngredient1': 'sugar',
      'strMeasure1': '2 tbsp',
      'strIngredient2': 'Eggs',
      'strMeasure2': '',
    });

    final list = buildShoppingList([flan, pancake]);

    expect(list.map((e) => e.name), ['Eggs', 'Milk', 'Sugar']);
    final sugar = list.last;
    expect(sugar.uses, ['100g · Flan', '2 tbsp · Pancake']);
    expect(list.first.uses, ['Pancake']); // tanpa takaran
  });

  test('resep dari cache Hive tanpa nama bahan tidak membuat daftar error', () {
    const cached = MealModel(id: '3', name: 'Lama', ingredients: ['1 cup Rice']);
    expect(buildShoppingList([cached]), isEmpty);
  });
}
