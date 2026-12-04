import 'package:get/get.dart';

import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';

import '../controllers/detail_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DetailController>(() => DetailController(Get.find(), SavedRecipeRepository()));
  }
}
