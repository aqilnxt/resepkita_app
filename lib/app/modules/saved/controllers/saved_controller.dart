import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/navigation.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/core/widgets/app_dialog.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class SavedController extends GetxController {
  SavedController(this._repository, this._mealRepository);

  final SavedRecipeRepository _repository;
  final MealRepository _mealRepository;

  final items = <SavedRecipeModel>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  StreamSubscription<List<SavedRecipeModel>>? _subscription;

  String get uid => AuthService.to.currentUid.value;
  String get email => AuthService.to.currentEmail.value;

  @override
  void onInit() {
    super.onInit();
    _subscription = _repository
        .watch(uid)
        .listen(
          (data) {
            items.assignAll(data);
            isLoading.value = false;
          },
          onError: (Object _) {
            errorMessage.value = 'Gagal memuat Rencana Masak. Periksa koneksi internetmu.';
            isLoading.value = false;
          },
        );
  }

  @override
  void onReady() {
    super.onReady();
    // Datang dari tombol "Simpan" di Detail: /saved?mealId=52772
    final mealId = Get.parameters['mealId'];
    if (mealId != null && mealId.isNotEmpty) _openAddDialog(mealId);
  }

  Future<void> _openAddDialog(String mealId) async {
    final result = await _mealRepository.getMealDetail(mealId);
    final meal = switch (result) {
      Success(data: final data) => data,
      Failure() => null,
    };
    if (meal == null) {
      showError('Gagal Menyimpan', 'Data resep tidak bisa dimuat. Coba lagi nanti.');
      return;
    }
    final existing = items.firstWhereOrNull((e) => e.mealId == mealId);
    final note = await showNoteDialog(
      title: existing == null ? 'Simpan "${meal.name}"' : 'Perbarui "${meal.name}"',
      message: 'Tambahkan catatan pribadi (opsional).',
      initial: existing?.note ?? '',
    );
    if (note != null) await save(meal, note);
  }

  Future<void> save(MealModel meal, String note) async {
    try {
      await _repository.save(uid, meal, note);
      showSuccess('Tersimpan', '${meal.name} masuk ke Rencana Masak.');
    } catch (_) {
      showError('Gagal Menyimpan', 'Periksa koneksi internetmu lalu coba lagi.');
    }
  }

  Future<void> editNote(SavedRecipeModel item) async {
    final note = await showNoteDialog(
      title: 'Ubah catatan',
      message: 'Catatan untuk ${item.mealName}.',
      initial: item.note,
    );
    if (note == null) return;
    try {
      await _repository.updateNote(item.id, note);
      showSuccess('Catatan Diperbarui', item.mealName);
    } catch (_) {
      showError('Gagal Memperbarui', 'Periksa koneksi internetmu lalu coba lagi.');
    }
  }

  Future<void> delete(SavedRecipeModel item) async {
    final confirmed = await showConfirmDialog(
      icon: Icons.delete_outline_rounded,
      title: 'Hapus dari rencana?',
      message: '"${item.mealName}" beserta catatannya akan dihapus dari Rencana Masak.',
      confirmLabel: 'Hapus',
      danger: true,
    );
    if (!confirmed) return;
    try {
      await _repository.delete(item.id);
      showSuccess('Dihapus', '${item.mealName} dihapus dari Rencana Masak.');
    } catch (_) {
      showError('Gagal Menghapus', 'Periksa koneksi internetmu lalu coba lagi.');
    }
  }

  Future<void> logout() async {
    final confirmed = await showConfirmDialog(
      icon: Icons.logout_rounded,
      title: 'Keluar dari akun?',
      message: 'Rencana Masak tetap tersimpan dan muncul lagi saat kamu masuk.',
      confirmLabel: 'Keluar',
      danger: true,
    );
    if (!confirmed) return;
    await AuthService.to.logout();
    backToHome();
    showSuccess('Berhasil Keluar', 'Sampai jumpa lagi di dapur!');
  }

  void openDetail(SavedRecipeModel item) => Get.toNamed(Routes.DETAIL, arguments: item.toMeal());

  void openShopping() => Get.toNamed(Routes.SHOPPING);

  void openHome() => backToHome();

  @override
  void onClose() {
    // Wajib dibatalkan agar listener Firestore tidak terus berjalan di latar belakang
    _subscription?.cancel();
    super.onClose();
  }
}
