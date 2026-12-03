import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';

void main() {
  test('dokumen Firestore dibaca aman, termasuk Timestamp dan field hilang', () {
    final item = SavedRecipeModel.fromMap({
      'uid': 'u1',
      'mealId': '52772',
      'mealName': 'Teriyaki Chicken',
      'note': 'Masak Minggu',
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 4, 10)),
    }, 'u1_52772');
    expect(item.createdAt, DateTime(2026, 12, 4, 10));
    expect(item.thumbnail, '');
    expect(item.toMeal().isPartial, isTrue); // Detail akan mengambil data lengkap dari API
  });

  test('ID dokumen unik per pengguna dan resep', () {
    expect(SavedRecipeModel.docIdFor('u1', '52772'), 'u1_52772');
  });
}
