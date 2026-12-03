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

  // API mengirim {"meals": null} saat hasil kosong, bukan list kosong
  List<MealModel> _parseMeals(dynamic data) {
    final list = data is Map ? data['meals'] : null;
    if (list is! List) return [];
    return list.whereType<Map<String, dynamic>>().map(MealModel.fromJson).toList();
  }
}
