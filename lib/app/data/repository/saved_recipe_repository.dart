import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';

/// CRUD Rencana Masak di Cloud Firestore, selalu disaring per uid pemilik.
class SavedRecipeRepository {
  SavedRecipeRepository({FirebaseFirestore? firestore})
    : _collection = (firestore ?? FirebaseFirestore.instance).collection('saved_recipes');

  final CollectionReference<Map<String, dynamic>> _collection;

  /// Read real-time. Diurutkan di HP supaya tidak butuh composite index where + orderBy.
  Stream<List<SavedRecipeModel>> watch(String uid) {
    return _collection.where('uid', isEqualTo: uid).snapshots().map((snapshot) {
      final items = snapshot.docs
          .map((doc) => SavedRecipeModel.fromMap(doc.data(), doc.id))
          .toList();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  /// Status satu resep milik pengguna (null jika belum disimpan), untuk halaman Detail.
  Stream<SavedRecipeModel?> watchOne(String uid, String mealId) {
    return _collection.doc(SavedRecipeModel.docIdFor(uid, mealId)).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : SavedRecipeModel.fromMap(data, doc.id);
    });
  }

  /// Create. Jika resep sudah ada, catatannya diperbarui (merge).
  Future<void> save(String uid, MealModel meal, String note) {
    return _collection.doc(SavedRecipeModel.docIdFor(uid, meal.id)).set({
      'uid': uid,
      'mealId': meal.id,
      'mealName': meal.name,
      'thumbnail': meal.thumbnail,
      'category': meal.category,
      'area': meal.area,
      'note': note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Update catatan saja.
  Future<void> updateNote(String docId, String note) =>
      _collection.doc(docId).update({'note': note.trim()});

  /// Delete.
  Future<void> delete(String docId) => _collection.doc(docId).delete();
}
