import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class DetailController extends GetxController {
  DetailController(this._repository);

  final MealRepository _repository;

  late final Rx<MealModel> meal;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Bahan yang sudah disiapkan pengguna (dicentang) selama membuka resep ini
  final checkedIngredients = <int>{}.obs;

  void toggleIngredient(int index) {
    if (!checkedIngredients.remove(index)) checkedIngredients.add(index);
  }

  @override
  void onInit() {
    super.onInit();
    // Data awal dari kartu Home (Get.toNamed(..., arguments: meal))
    meal = (Get.arguments as MealModel).obs;
    // Kartu hasil filter kategori / Rencana Masak belum memuat bahan & langkah
    if (meal.value.isPartial) loadDetail();
  }

  Future<void> loadDetail() async {
    isLoading.value = true;
    errorMessage.value = '';
    final result = await _repository.getMealDetail(meal.value.id);
    switch (result) {
      case Success(data: final data):
        if (data != null) {
          meal.value = data;
        } else {
          errorMessage.value = 'Resep ini sudah tidak tersedia di server.';
        }
      case Failure(error: final error):
        errorMessage.value = error;
    }
    isLoading.value = false;
  }

  /// Rute dijaga AuthMiddleware: tamu dicegat ke Login, lalu kembali ke sini setelah masuk.
  void saveToPlan() => Get.toNamed('${Routes.SAVED}?mealId=${meal.value.id}');
}
