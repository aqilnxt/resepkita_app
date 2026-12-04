import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/widgets/app_button.dart';
import 'package:resepkita_app/app/core/widgets/app_text_field.dart';

import '../controllers/login_controller.dart';
import 'widgets/auth_layout.dart';
import 'widgets/forgot_password_sheet.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      eyebrow: 'Selamat datang!',
      title: 'Masuk ke ResepKita',
      subtitle: 'Simpan resep favorit dan rencana masakmu.',
      child: Form(
        key: controller.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AutofillGroup(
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
                autofillHints: const [AutofillHints.email],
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
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => controller.login(),
                  autofillHints: const [AutofillHints.password],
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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    controller.prepareForgotPassword();
                    Get.bottomSheet(const ForgotPasswordSheet(), isScrollControlled: true);
                  },
                  child: Text('Lupa sandi?', style: Theme.of(context).textTheme.labelMedium),
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => AppButton(
                  label: 'Masuk',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.login,
                ),
              ),
              const SizedBox(height: 16),
              AuthFooterLink(
                question: 'Belum punya akun?',
                link: 'Daftar Sekarang',
                onTap: controller.openRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
