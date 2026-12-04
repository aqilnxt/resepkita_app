import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/widgets/app_button.dart';
import 'package:resepkita_app/app/core/widgets/app_text_field.dart';
import 'package:resepkita_app/app/modules/login/views/widgets/auth_layout.dart';

import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      eyebrow: 'Gratis, cuma 1 menit',
      title: 'Buat Akun Baru',
      subtitle: 'Mulai susun rencana masakmu sendiri.',
      child: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Email',
              controller: controller.emailController,
              validator: controller.validateEmail,
              icon: Icons.mail_outline_rounded,
              hint: 'nama@gmail.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 18),
            Obx(
              () => AppTextField(
                label: 'Kata sandi',
                controller: controller.passwordController,
                validator: controller.validatePassword,
                icon: Icons.lock_outline_rounded,
                hint: 'Minimal 6 karakter',
                obscureText: controller.isPasswordHidden.value,
                textInputAction: TextInputAction.next,
                suffix: IconButton(
                  tooltip: controller.isPasswordHidden.value
                      ? 'Tampilkan kata sandi'
                      : 'Sembunyikan kata sandi',
                  icon: Icon(
                    controller.isPasswordHidden.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Obx(
              () => AppTextField(
                label: 'Konfirmasi kata sandi',
                controller: controller.confirmPasswordController,
                validator: controller.validateConfirmPassword,
                icon: Icons.lock_reset_rounded,
                hint: 'Ulangi kata sandi',
                obscureText: controller.isPasswordHidden.value,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => controller.register(),
                // Email & sandi sudah terisi dari Login: langsung fokus ke konfirmasi
                autofocus: controller.passwordController.text.isNotEmpty,
              ),
            ),
            const SizedBox(height: 28),
            Obx(
              () => AppButton(
                label: 'Daftar',
                isLoading: controller.isLoading.value,
                onPressed: controller.register,
              ),
            ),
            const SizedBox(height: 16),
            AuthFooterLink(question: 'Sudah punya akun?', link: 'Masuk', onTap: Get.back),
          ],
        ),
      ),
    );
  }
}
