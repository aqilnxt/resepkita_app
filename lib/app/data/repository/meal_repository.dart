import 'package:resepkita_app/app/core/network/dio_exception.dart';
import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/local/meal_local_datasource.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/remote/meal_remote_datasource.dart';

/// Satu pintu data resep untuk Controller: selalu mengembalikan Success atau Failure.
class MealRepository {
  MealRepository(this._remote, this._local);

  final MealRemoteDataSource _remote;
  final MealLocalDataSource? _local;

  Future<Result<List<MealModel>, String>> searchMeals(String keyword) async {
    final result = await _guard(() => _remote.searchMeals(keyword.trim()));
    // Hanya katalog awal (tanpa kata kunci) yang disimpan sebagai cache offline
    if (result case Success(data: final data) when keyword.trim().isEmpty && data.isNotEmpty) {
      await _local?.cacheMeals(data);
    }
    return result;
  }

  /// Katalog terakhir yang berhasil dimuat, dipakai saat internet mati.
  List<MealModel> getCachedMeals() => _local?.getCachedMeals() ?? [];

  Future<Result<List<String>, String>> getCategories() => _guard(_remote.getCategories);

  Future<Result<List<MealModel>, String>> filterByCategory(String category) =>
      _guard(() => _remote.filterByCategory(category));

  Future<Result<MealModel?, String>> getMealDetail(String id) =>
      _guard(() => _remote.getMealDetail(id));

  Future<Result<T, String>> _guard<T>(Future<T> Function() call) async {
    try {
      return Success(await call());
    } on NetworkFailure catch (e) {
      return Failure(e.message);
    } catch (_) {
      return const Failure('Data resep tidak bisa dibaca. Coba lagi nanti.');
    }
  }
}
