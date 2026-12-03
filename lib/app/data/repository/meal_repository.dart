import 'package:resepkita_app/app/core/network/dio_exception.dart';
import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/remote/meal_remote_datasource.dart';

/// Satu pintu data resep untuk Controller: selalu mengembalikan Success atau Failure.
class MealRepository {
  MealRepository(this._remote);

  final MealRemoteDataSource _remote;

  Future<Result<List<MealModel>, String>> searchMeals(String keyword) =>
      _guard(() => _remote.searchMeals(keyword.trim()));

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
