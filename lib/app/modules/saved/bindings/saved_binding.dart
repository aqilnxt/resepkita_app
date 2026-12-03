import 'package:get/get.dart';

import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';

import '../controllers/saved_controller.dart';

class SavedBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SavedController>(() => SavedController(SavedRecipeRepository(), Get.find()));
  }
}
