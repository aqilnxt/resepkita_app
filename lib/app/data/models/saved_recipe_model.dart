import 'package:cloud_firestore/cloud_firestore.dart';

import 'meal_model.dart';

/// Satu resep di Rencana Masak milik pengguna (dokumen koleksi 'saved_recipes').
class SavedRecipeModel {
  final String id;
  final String uid;
  final String mealId;
  final String mealName;
  final String thumbnail;
  final String category;
  final String area;
  final String note;
  final DateTime createdAt;

  const SavedRecipeModel({
    required this.id,
    required this.uid,
    required this.mealId,
    required this.mealName,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.note,
    required this.createdAt,
  });

  /// ID dokumen dibuat dari uid + id resep supaya satu resep tidak tersimpan dobel.
  static String docIdFor(String uid, String mealId) => '${uid}_$mealId';

  /// Bentuk MealModel ringkas untuk membuka halaman Detail dari daftar tersimpan.
  MealModel toMeal() =>
      MealModel(id: mealId, name: mealName, category: category, area: area, thumbnail: thumbnail);

  factory SavedRecipeModel.fromMap(Map<String, dynamic> map, String id) {
    final rawDate = map['createdAt'];
    return SavedRecipeModel(
      id: id,
      uid: map['uid'] as String? ?? '',
      mealId: map['mealId'] as String? ?? '',
      mealName: map['mealName'] as String? ?? 'Resep',
      thumbnail: map['thumbnail'] as String? ?? '',
      category: map['category'] as String? ?? '',
      area: map['area'] as String? ?? '',
      note: map['note'] as String? ?? '',
      // serverTimestamp masih null sesaat sebelum dikonfirmasi server
      createdAt: rawDate is Timestamp ? rawDate.toDate() : DateTime.now(),
    );
  }
}
