import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/snackbars.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';
import 'package:resepkita_app/app/modules/login/controllers/login_controller.dart';

class RegisterController extends GetxController {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController emailController;
  late final TextEditingController passwordController;
  late final TextEditingController confirmPasswordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    emailController = TextEditingController();
    passwordController = TextEditingController();
    confirmPasswordController = TextEditingController();

    // Datang dari dialog "Daftar dengan Email Ini" di halaman Login
    final prefill = Get.arguments;
    if (prefill is Map) {
      emailController.text = prefill['email'] as String? ?? '';
      passwordController.text = prefill['password'] as String? ?? '';
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  String? validateEmail(String? value) => Validators.email(value);
  String? validatePassword(String? value) => Validators.password(value);
  String? validateConfirmPassword(String? value) =>
      Validators.confirmPassword(value, passwordController.text);

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  Future<void> register() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await AuthService.to.register(emailController.text, passwordController.text);
      showSuccess('Pendaftaran Berhasil', 'Akunmu sudah aktif dan langsung masuk.');
      LoginController.continueAfterAuth();
    } catch (e) {
      showError('Gagal Mendaftar', AuthService.mapError(e));
    } finally {
      isLoading.value = false;
    }
  }
}
