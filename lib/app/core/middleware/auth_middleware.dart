import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

/// Mencegat rute yang butuh akun (Rencana Masak) saat pengguna belum login.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (AuthService.to.isLoggedIn.value) return null;

    // Simpan tujuan lengkap dengan query-nya agar bisa dilanjutkan setelah login
    AuthService.to.redirectRoute = route;

    // Ditunda satu frame: snackbar yang dibuat di tengah perpindahan rute tidak tampil
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Get.snackbar(
        'Masuk Dulu, Yuk',
        'Rencana Masak tersimpan di akunmu. Silakan masuk atau daftar terlebih dahulu.',
        snackPosition: SnackPosition.TOP,
        icon: const Icon(Icons.lock_outline_rounded),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      ),
    );
    return const RouteSettings(name: Routes.LOGIN);
  }
}
