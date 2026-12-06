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

  test('langkah memasak dipecah dan penanda nomor dibuang', () {
    const withMarkers = MealModel(
      id: '1',
      name: 'Flan',
      instructions: 'STEP 1\r\nPanaskan gula.\r\n\r\n2\r\nTuang susu.\r\nStep 3:\r\nDinginkan.',
    );
    expect(withMarkers.steps, ['Panaskan gula.', 'Tuang susu.', 'Dinginkan.']);

    const paragraph = MealModel(
      id: '2',
      name: 'X',
      instructions: 'Rebus air. Masukkan mie. Sajikan.',
    );
    expect(paragraph.steps, ['Rebus air.', 'Masukkan mie.', 'Sajikan.']);
  });

  test('baris berisi simbol saja (misal "▢") tidak dianggap langkah', () {
    const meal = MealModel(
      id: '3',
      name: 'Æbleskiver',
      instructions: 'Kocok tepung.\r\n▢\r\nMasukkan telur.\r\n▢\r\nGoreng.',
    );
    expect(meal.steps, ['Kocok tepung.', 'Masukkan telur.', 'Goreng.']);
  });
}
