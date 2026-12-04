import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/navigation.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';
import 'package:resepkita_app/app/core/widgets/app_dialog.dart';
import 'package:resepkita_app/app/routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  // Lupa sandi (bottom sheet)
  final resetFormKey = GlobalKey<FormState>();
  late final TextEditingController resetEmailController;
  final isSendingReset = false.obs;
  final resetSent = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    resetEmailController = TextEditingController();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    resetEmailController.dispose();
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
    } on FirebaseAuthException catch (e) {
      // Firebase sengaja tidak membedakan "email belum terdaftar" dan "sandi salah"
      // (email enumeration protection), jadi tawarkan dua jalan sekaligus.
      // Snackbar "Email atau kata sandi salah." selalu tampil (Get.snackbar sesuai rubrik)
      showError('Gagal Masuk', AuthService.mapError(e));
      if (const {'invalid-credential', 'user-not-found', 'wrong-password'}.contains(e.code)) {
        await _offerRegister();
      }
    } catch (e) {
      showError('Gagal Masuk', AuthService.mapError(e));
    } finally {
      isLoading.value = false;
    }
  }

  void openRegister() => Get.toNamed(Routes.REGISTER);

  Future<void> _offerRegister() async {
    final email = emailController.text.trim();
    final wantsRegister = await showStackedDialog(
      icon: Icons.info_outline_rounded,
      title: 'Belum bisa masuk',
      message: 'Email atau kata sandi tidak cocok. Belum punya akun? Daftar sekarang pakai $email.',
      confirmLabel: 'Daftar dengan Email Ini',
      cancelLabel: 'Cek Kata Sandi',
    );
    if (wantsRegister) {
      // Isian dibawa ke Register supaya pengguna cukup mengetik konfirmasi sandi
      Get.toNamed(
        Routes.REGISTER,
        arguments: {'email': email, 'password': passwordController.text},
      );
    }
  }

  /// Isi awal sheet "Lupa sandi" dengan email yang sudah diketik di form login.
  void prepareForgotPassword() {
    resetEmailController.text = emailController.text.trim();
    resetSent.value = false;
  }

  Future<void> sendPasswordReset() async {
    if (!(resetFormKey.currentState?.validate() ?? false)) return;
    isSendingReset.value = true;
    try {
      await AuthService.to.sendPasswordReset(resetEmailController.text);
      resetSent.value = true;
    } catch (e) {
      showError('Gagal Mengirim', AuthService.mapError(e));
    } finally {
      isSendingReset.value = false;
    }
  }

  /// Kembali ke rute yang tadi dicegat AuthMiddleware, atau ke Home jika tidak ada.
  static void continueAfterAuth() {
    final redirect = AuthService.to.takeRedirect();
    if (redirect == null) {
      backToHome();
      return;
    }
    // Buang halaman Login/Register dari tumpukan, lalu buka tujuan semula
    Get.until(
      (route) =>
          route.isFirst ||
          (route.settings.name != Routes.LOGIN && route.settings.name != Routes.REGISTER),
    );
    Get.toNamed(redirect);
  }
}
