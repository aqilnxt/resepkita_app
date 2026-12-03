import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) => Validators.email(value);
  String? validatePassword(String? value) => Validators.password(value);

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  Future<void> login() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await AuthService.to.login(emailController.text, passwordController.text);
      showSuccess('Berhasil Masuk', 'Selamat datang, ${AuthService.to.currentEmail.value}!');
      continueAfterAuth();
    } catch (e) {
      showError('Gagal Masuk', AuthService.mapError(e));
    } finally {
      isLoading.value = false;
    }
  }

  void openRegister() => Get.toNamed(Routes.REGISTER);

  /// Kembali ke rute yang tadi dicegat AuthMiddleware, atau ke Home jika tidak ada.
  static void continueAfterAuth() {
    final redirect = AuthService.to.takeRedirect();
    if (redirect == null) {
      Get.offAllNamed(Routes.HOME);
      return;
    }
    // Buang halaman Login/Register dari tumpukan, lalu buka tujuan semula
    Get.until(
      (route) =>
          route.isFirst ||
          (route.settings.name != Routes.LOGIN && route.settings.name != Routes.REGISTER),
    );
    Get.toNamed(redirect.$1, arguments: redirect.$2);
  }
}
