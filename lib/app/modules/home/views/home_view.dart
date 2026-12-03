import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/services/theme_service.dart';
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
          // Bonus C: ganti tema, pilihan tersimpan di SharedPreferences
          Obx(
            () => IconButton(
              tooltip: ThemeService.to.isDark.value ? 'Mode Terang' : 'Mode Gelap',
              icon: Icon(
                ThemeService.to.isDark.value ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              ),
              onPressed: ThemeService.to.toggle,
            ),
          ),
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mau masak apa hari ini?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: 4),
                Obx(
                  () => Text(
                    controller.isLoading.value
                        ? 'Menyiapkan resep...'
                        : '${controller.visibleMeals.length} resep siap dicoba',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
          // Bonus A: chip kategori, tetap sinkron dengan kotak pencarian
          SizedBox(
            height: 44,
            child: Obx(() {
              final selected = controller.selectedCategory.value;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = controller.categories[index];
                  return ChoiceChip(
                    label: Text(category),
                    selected: category == selected,
                    showCheckmark: false,
                    onSelected: (_) => controller.selectCategory(category),
                  );
                },
              );
            }),
          ),
          Obx(
            () => controller.isOffline.value
                ? Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 20),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text('Mode offline: menampilkan resep tersimpan di HP.'),
                        ),
                        TextButton(
                          onPressed: controller.fetchMeals,
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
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

    final meals = controller.visibleMeals;
    if (meals.isEmpty) {
      final keyword = controller.keyword.value;
      final category = controller.selectedCategory.value;
      return _Message(
        icon: Icons.search_off_rounded,
        title: 'Resep Tidak Ditemukan',
        message: keyword.isEmpty
            ? 'Belum ada resep di kategori $category.'
            : 'Tidak ada resep "$keyword" di kategori $category. Coba kata kunci lain.',
        actionLabel: 'Reset Pencarian & Filter',
        onAction: controller.resetFilters,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.fetchMeals,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: meals.length,
        gridDelegate: mealGridDelegate,
        itemBuilder: (context, index) {
          final meal = meals[index];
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
