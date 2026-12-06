import 'package:get/get.dart';

import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';

import '../controllers/shopping_controller.dart';

class ShoppingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShoppingController>(() => ShoppingController(SavedRecipeRepository(), Get.find()));
  }
}
