import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/data/models/shopping_item.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';

class ShoppingController extends GetxController {
  ShoppingController(this._savedRepository, this._mealRepository);

  final SavedRecipeRepository _savedRepository;
  final MealRepository _mealRepository;

  final items = <ShoppingItem>[].obs;
  final checked = <String>{}.obs;
  final recipeCount = 0.obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;

  SharedPreferences? _prefs;
  String get _prefsKey => 'shopping_checked_${AuthService.to.currentUid.value}';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      _prefs ??= await SharedPreferences.getInstance();
      checked.assignAll(_prefs!.getStringList(_prefsKey) ?? const []);

      // Rencana Masak hanya menyimpan ringkasan resep, jadi bahannya diambil dari API
      final saved = await _savedRepository.watch(AuthService.to.currentUid.value).first;
      final results = await Future.wait(
        saved.map((item) => _mealRepository.getMealDetail(item.mealId)),
      );
      final meals = [
        for (final result in results)
          if (result case Success(data: final meal?)) meal,
      ];

      if (saved.isNotEmpty && meals.isEmpty) {
        errorMessage.value = 'Bahan tidak bisa dimuat. Periksa koneksi internetmu.';
        return;
      }
      if (meals.length < saved.length) {
        showError(
          'Sebagian Gagal Dimuat',
          '${saved.length - meals.length} resep belum masuk daftar.',
        );
      }
      recipeCount.value = meals.length;
      items.assignAll(buildShoppingList(meals));
    } catch (_) {
      errorMessage.value = 'Bahan tidak bisa dimuat. Periksa koneksi internetmu.';
    } finally {
      isLoading.value = false;
    }
  }

  void toggle(ShoppingItem item) {
    if (!checked.remove(item.key)) checked.add(item.key);
    _prefs?.setStringList(_prefsKey, checked.toList());
  }

  void clearChecked() {
    checked.clear();
    _prefs?.remove(_prefsKey);
  }
}
