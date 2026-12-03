import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ResepKita'),
        actions: [
          Obx(
            () => AuthService.to.isLoggedIn.value
                ? Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Center(child: Text(AuthService.to.currentEmail.value)),
                  )
                : IconButton(
                    tooltip: 'Masuk',
                    icon: const Icon(Icons.person_outline_rounded),
                    onPressed: () => Get.toNamed(Routes.LOGIN),
                  ),
          ),
        ],
      ),
      body: const Center(child: Text('Katalog resep segera hadir')),
    );
  }
}
