import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

import '../controllers/home_controller.dart';
import 'widgets/meal_card.dart';
import 'widgets/meal_grid_shimmer.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ResepKita'),
        actions: [
          IconButton(
            tooltip: 'Rencana Masak',
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: controller.openSaved,
          ),
          Obx(
            () => IconButton(
              tooltip: AuthService.to.isLoggedIn.value
                  ? AuthService.to.currentEmail.value
                  : 'Masuk',
              icon: Icon(
                AuthService.to.isLoggedIn.value
                    ? Icons.account_circle_rounded
                    : Icons.person_outline_rounded,
              ),
              onPressed: AuthService.to.isLoggedIn.value
                  ? controller.openSaved
                  : () => Get.toNamed(Routes.LOGIN),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari resep, misal: chicken',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Obx(
                  () => controller.searchInput.value.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: controller.clearSearch,
                        ),
                ),
              ),
            ),
          ),
          Expanded(child: Obx(_buildContent)),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (controller.isLoading.value) return const MealGridShimmer();

    if (controller.errorMessage.value.isNotEmpty) {
      return _Message(
        icon: Icons.wifi_off_rounded,
        title: 'Gagal Memuat Resep',
        message: controller.errorMessage.value,
        actionLabel: 'Coba Lagi',
        onAction: controller.fetchMeals,
      );
    }

    if (controller.meals.isEmpty) {
      return _Message(
        icon: Icons.search_off_rounded,
        title: 'Resep Tidak Ditemukan',
        message: 'Tidak ada resep untuk "${controller.keyword.value}". Coba kata kunci lain.',
        actionLabel: 'Hapus Pencarian',
        onAction: controller.clearSearch,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.fetchMeals,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: controller.meals.length,
        gridDelegate: mealGridDelegate,
        itemBuilder: (context, index) {
          final meal = controller.meals[index];
          return MealCard(meal: meal, onTap: () => controller.openDetail(meal));
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
