import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/modules/home/controllers/home_controller.dart';

const chicken = MealModel(id: '1', name: 'Teriyaki Chicken', category: 'Chicken');
const curry = MealModel(id: '2', name: 'Chicken Curry', category: 'Chicken');
const flan = MealModel(id: '3', name: 'Flan', category: 'Dessert');

/// Repository palsu: bisa disetel online/offline tanpa internet sungguhan.
class FakeMealRepository implements MealRepository {
  bool online = true;
  final cache = <MealModel>[];
  final searchedKeywords = <String>[];

  @override
  Future<Result<List<MealModel>, String>> searchMeals(String keyword) async {
    searchedKeywords.add(keyword);
    if (!online) return const Failure('Gagal terhubung ke server.');
    final data = [
      chicken,
      curry,
      flan,
    ].where((m) => m.name.toLowerCase().contains(keyword.toLowerCase())).toList();
    if (keyword.isEmpty) {
      cache
        ..clear()
        ..addAll(data);
    }
    return Success(data);
  }

  @override
  List<MealModel> getCachedMeals() => cache;

  @override
  Future<Result<List<String>, String>> getCategories() async =>
      online ? const Success(['Chicken', 'Dessert']) : const Failure('offline');

  @override
  Future<Result<List<MealModel>, String>> filterByCategory(String category) async => online
      ? Success([chicken, curry, flan].where((m) => m.category == category).toList())
      : const Failure('offline');

  @override
  Future<Result<MealModel?, String>> getMealDetail(String id) async => const Success(null);
}

void main() {
  setUp(() => Get.testMode = true);
  tearDown(Get.reset);

  Future<HomeController> start(FakeMealRepository repo) async {
    final controller = Get.put(HomeController(repo));
    await Future<void>.delayed(Duration.zero);
    return controller;
  }

  test('kategori dan kata kunci saling melengkapi', () async {
    final controller = await start(FakeMealRepository());
    expect(controller.categories, ['Semua', 'Chicken', 'Dessert']);
    expect(controller.visibleMeals.length, 3);

    controller.selectCategory('Chicken');
    await Future<void>.delayed(Duration.zero);
    expect(controller.visibleMeals.map((m) => m.id), ['1', '2']);

    controller.keyword.value = 'curry'; // disaring di HP, bukan ke API
    expect(controller.visibleMeals.single.name, 'Chicken Curry');

    controller.resetFilters();
    await Future<void>.delayed(Duration.zero);
    expect(controller.selectedCategory.value, 'Semua');
    expect(controller.visibleMeals.length, 3);
  });

  test('offline memakai cache Hive dan pencarian tetap jalan', () async {
    final repo = FakeMealRepository()..cache.addAll([chicken, flan]);
    repo.online = false;
    final controller = await start(repo);

    expect(controller.isOffline.value, isTrue);
    expect(controller.errorMessage.value, isEmpty);
    controller.keyword.value = 'flan';
    await Future<void>.delayed(Duration.zero);
    expect(controller.visibleMeals.single.id, '3');
  });

  test('tanpa cache dan tanpa internet menampilkan pesan error', () async {
    final repo = FakeMealRepository()..online = false;
    final controller = await start(repo);
    expect(controller.isOffline.value, isFalse);
    expect(controller.errorMessage.value, contains('Gagal terhubung'));
  });
}
