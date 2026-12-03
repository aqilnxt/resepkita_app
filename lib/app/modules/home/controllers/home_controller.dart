import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class HomeController extends GetxController {
  HomeController(this._repository);

  static const allCategory = 'Semua';

  final MealRepository _repository;

  final meals = <MealModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isOffline = false.obs; // true saat yang tampil adalah cache Hive

  late final TextEditingController searchController;
  final searchInput = ''.obs; // berubah setiap ketikan
  final keyword = ''.obs; // berubah 500ms setelah berhenti mengetik
  Worker? _searchWorker;

  // Bonus A: filter kategori
  final categories = <String>[allCategory].obs;
  final selectedCategory = allCategory.obs;

  bool get isAllCategory => selectedCategory.value == allCategory;

  /// Kategori "Semua" sudah dicari di server; kategori lain disaring per nama di HP
  /// karena endpoint filter.php tidak menerima kata kunci.
  List<MealModel> get visibleMeals {
    final query = keyword.value.toLowerCase();
    if ((isAllCategory && !isOffline.value) || query.isEmpty) return meals;
    return meals.where((meal) => meal.name.toLowerCase().contains(query)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    _searchWorker = debounce<String>(
      searchInput,
      (value) => keyword.value = value.trim(),
      time: const Duration(milliseconds: 500),
    );
    // Hanya kategori "Semua" yang perlu memanggil API ulang saat kata kunci berubah
    ever<String>(keyword, (_) {
      if (isAllCategory) fetchMeals();
    });
    fetchMeals();
    fetchCategories();
  }

  Future<void> fetchMeals() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = isAllCategory
        ? await _repository.searchMeals(keyword.value)
        : await _repository.filterByCategory(selectedCategory.value);

    switch (result) {
      case Success(data: final data):
        meals.assignAll(data);
        isOffline.value = false;
      case Failure(error: final error):
        final cached = isAllCategory ? _repository.getCachedMeals() : <MealModel>[];
        if (cached.isNotEmpty) {
          // Bonus B: tampilkan katalog terakhir dari Hive, pencarian disaring di HP
          meals.assignAll(cached);
          isOffline.value = true;
        } else {
          meals.clear();
          errorMessage.value = error;
        }
    }
    isLoading.value = false;
  }

  Future<void> fetchCategories() async {
    final result = await _repository.getCategories();
    if (result case Success(data: final data)) {
      categories.assignAll([allCategory, ...data]);
    }
  }

  void selectCategory(String category) {
    if (selectedCategory.value == category) return;
    selectedCategory.value = category;
    fetchMeals();
  }

  void onSearchChanged(String value) => searchInput.value = value;

  void clearSearch() {
    searchController.clear();
    searchInput.value = '';
    keyword.value = '';
  }

  void resetFilters() {
    clearSearch();
    selectCategory(allCategory);
  }

  void openDetail(MealModel meal) => Get.toNamed(Routes.DETAIL, arguments: meal);

  void openSaved() => Get.toNamed(Routes.SAVED);

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }
}
