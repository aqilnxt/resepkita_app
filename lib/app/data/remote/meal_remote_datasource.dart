import 'package:resepkita_app/app/core/network/dio_client.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';

/// Pemanggilan endpoint TheMealDB. Error jaringan dilempar sebagai NetworkFailure oleh DioClient.
class MealRemoteDataSource {
  MealRemoteDataSource(this._client);

  final DioClient _client;

  /// Kata kunci kosong mengembalikan daftar awal (sekitar 25 resep).
  Future<List<MealModel>> searchMeals(String keyword) async {
    final response = await _client.get('/search.php', queryParameters: {'s': keyword});
    return _parseMeals(response.data);
  }

  Future<MealModel?> getMealDetail(String id) async {
    final response = await _client.get('/lookup.php', queryParameters: {'i': id});
    final meals = _parseMeals(response.data);
    return meals.isEmpty ? null : meals.first;
  }

  /// Bonus A: daftar nama kategori, misal Beef, Chicken, Dessert.
  Future<List<String>> getCategories() async {
    final response = await _client.get('/categories.php');
    final list = response.data is Map ? response.data['categories'] : null;
    if (list is! List) return [];
    return list
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['strCategory'] as String?)?.trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Hasilnya parsial (hanya id, nama, gambar), detail diambil saat kartu dibuka.
  Future<List<MealModel>> filterByCategory(String category) async {
    final response = await _client.get('/filter.php', queryParameters: {'c': category});
    return _parseMeals(response.data);
  }

  // API mengirim {"meals": null} saat hasil kosong, bukan list kosong
  List<MealModel> _parseMeals(dynamic data) {
    final list = data is Map ? data['meals'] : null;
    if (list is! List) return [];
    return list.whereType<Map<String, dynamic>>().map(MealModel.fromJson).toList();
  }
}
