import 'package:get/get.dart';

import 'package:resepkita_app/app/data/local/meal_local_datasource.dart';
import 'package:resepkita_app/app/data/remote/meal_remote_datasource.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // Repository dipakai juga oleh halaman Detail, jadi dibuat sekali dan dipertahankan
    if (!Get.isRegistered<MealRepository>()) {
      Get.put(
        MealRepository(MealRemoteDataSource(Get.find()), MealLocalDataSource()),
        permanent: true,
      );
    }
    Get.lazyPut<HomeController>(() => HomeController(Get.find()));
  }
}
