import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class HomeController extends GetxController {
  HomeController(this._repository);

  final MealRepository _repository;

  final meals = <MealModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  late final TextEditingController searchController;
  final searchInput = ''.obs; // berubah setiap ketikan
  final keyword = ''.obs; // berubah 500ms setelah berhenti mengetik
  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    _searchWorker = debounce<String>(
      searchInput,
      (value) => keyword.value = value.trim(),
      time: const Duration(milliseconds: 500),
    );
    // ever: setiap kata kunci final berubah, ambil ulang dari API
    ever<String>(keyword, (_) => fetchMeals());
    fetchMeals();
  }

  Future<void> fetchMeals() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _repository.searchMeals(keyword.value);
    switch (result) {
      case Success(data: final data):
        meals.assignAll(data);
      case Failure(error: final error):
        meals.clear();
        errorMessage.value = error;
    }
    isLoading.value = false;
  }

  void onSearchChanged(String value) => searchInput.value = value;

  void clearSearch() {
    searchController.clear();
    searchInput.value = '';
    keyword.value = '';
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
