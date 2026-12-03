import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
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
    final note = await _askNote(
      title: existing == null ? 'Simpan "${meal.name}"' : 'Perbarui catatan "${meal.name}"',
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
    final note = await _askNote(title: 'Ubah catatan', initial: item.note);
    if (note == null) return;
    try {
      await _repository.updateNote(item.id, note);
      showSuccess('Catatan Diperbarui', item.mealName);
    } catch (_) {
      showError('Gagal Memperbarui', 'Periksa koneksi internetmu lalu coba lagi.');
    }
  }

  Future<void> delete(SavedRecipeModel item) async {
    final confirmed = await _confirm(
      title: 'Hapus dari Rencana?',
      message: '"${item.mealName}" beserta catatannya akan dihapus.',
      confirmLabel: 'Hapus',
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
    final confirmed = await _confirm(
      title: 'Keluar dari Akun?',
      message: 'Rencana Masak tetap tersimpan di cloud dan muncul lagi saat kamu masuk.',
      confirmLabel: 'Keluar',
    );
    if (!confirmed) return;
    await AuthService.to.logout();
    Get.offAllNamed(Routes.HOME);
    showSuccess('Berhasil Keluar', 'Sampai jumpa lagi di dapur!');
  }

  void openDetail(SavedRecipeModel item) => Get.toNamed(Routes.DETAIL, arguments: item.toMeal());

  Future<String?> _askNote({required String title, required String initial}) async {
    final textController = TextEditingController(text: initial);
    final note = await Get.dialog<String>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textController,
          autofocus: true,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Catatan pribadi (opsional)',
            hintText: 'Misal: masak hari Minggu, kurangi cabai',
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Batal')),
          FilledButton(
            onPressed: () => Get.back(result: textController.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    textController.dispose();
    return note;
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Get.back(result: true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void onClose() {
    // Wajib dibatalkan agar listener Firestore tidak terus berjalan di latar belakang
    _subscription?.cancel();
    super.onClose();
  }
}
