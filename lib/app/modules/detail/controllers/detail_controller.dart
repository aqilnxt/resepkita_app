import 'dart:async';

import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:resepkita_app/app/core/network/result.dart';
import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/core/widgets/app_dialog.dart';
import 'package:resepkita_app/app/data/models/meal_model.dart';
import 'package:resepkita_app/app/data/models/saved_recipe_model.dart';
import 'package:resepkita_app/app/data/repository/meal_repository.dart';
import 'package:resepkita_app/app/data/repository/saved_recipe_repository.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class DetailController extends GetxController {
  DetailController(this._repository, this._savedRepository);

  final MealRepository _repository;
  final SavedRecipeRepository _savedRepository;

  late final Rx<MealModel> meal;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Bahan & langkah yang sudah dicentang pengguna selama membuka resep ini
  final checkedIngredients = <int>{}.obs;
  final completedSteps = <int>{}.obs;

  // Resep ini di Rencana Masak milik pengguna (null jika belum disimpan / belum login)
  final saved = Rxn<SavedRecipeModel>();
  StreamSubscription<SavedRecipeModel?>? _savedSubscription;
  Worker? _authWorker;

  bool get isSaved => saved.value != null;

  @override
  void onInit() {
    super.onInit();
    // Data awal dari kartu Home (Get.toNamed(..., arguments: meal))
    meal = (Get.arguments as MealModel).obs;
    // Kartu hasil filter kategori / Rencana Masak belum memuat bahan & langkah
    if (meal.value.isPartial) loadDetail();
    _watchSaved(AuthService.to.currentUid.value);
    _authWorker = ever<String>(AuthService.to.currentUid, _watchSaved);
  }

  void _watchSaved(String uid) {
    _savedSubscription?.cancel();
    saved.value = null;
    if (uid.isEmpty) return;
    _savedSubscription = _savedRepository
        .watchOne(uid, meal.value.id)
        .listen((data) => saved.value = data, onError: (Object _) => saved.value = null);
  }

  Future<void> loadDetail() async {
    isLoading.value = true;
    errorMessage.value = '';
    final result = await _repository.getMealDetail(meal.value.id);
    switch (result) {
      case Success(data: final data):
        if (data != null) {
          meal.value = data;
        } else {
          errorMessage.value = 'Resep ini sudah tidak tersedia di server.';
        }
      case Failure(error: final error):
        errorMessage.value = error;
    }
    isLoading.value = false;
  }

  void toggleIngredient(int index) {
    if (!checkedIngredients.remove(index)) checkedIngredients.add(index);
  }

  void toggleStep(int index) {
    if (!completedSteps.remove(index)) completedSteps.add(index);
  }

  /// Langkah pertama yang belum selesai, ditandai sebagai langkah "sekarang".
  int get currentStep {
    for (var i = 0; i < meal.value.steps.length; i++) {
      if (!completedSteps.contains(i)) return i;
    }
    return -1;
  }

  Future<void> openYoutube() async {
    final uri = Uri.tryParse(meal.value.youtubeUrl);
    final opened = uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) showError('Video Tidak Bisa Dibuka', 'Coba lagi nanti.');
  }

  /// Tombol utama: simpan (rute dijaga AuthMiddleware) atau buka Rencana Masak.
  void onPrimaryAction() {
    if (isSaved) {
      Get.toNamed(Routes.SAVED);
    } else {
      Get.toNamed('${Routes.SAVED}?mealId=${meal.value.id}');
    }
  }

  Future<void> editNote() async {
    final item = saved.value;
    if (item == null) return;
    final note = await showNoteDialog(
      title: 'Ubah catatan',
      message: 'Catatan untuk ${item.mealName}.',
      initial: item.note,
    );
    if (note == null) return;
    try {
      await _savedRepository.updateNote(item.id, note);
      showSuccess('Catatan Diperbarui', item.mealName);
    } catch (_) {
      showError('Gagal Memperbarui', 'Periksa koneksi internetmu lalu coba lagi.');
    }
  }

  @override
  void onClose() {
    _savedSubscription?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }
}
