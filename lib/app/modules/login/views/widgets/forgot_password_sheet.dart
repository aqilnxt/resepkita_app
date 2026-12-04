import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_button.dart';
import 'package:resepkita_app/app/core/widgets/app_text_field.dart';

import '../../controllers/login_controller.dart';

/// Bottom sheet "Lupa kata sandi?" dua tahap: isi email, lalu konfirmasi terkirim.
class ForgotPasswordSheet extends GetView<LoginController> {
  const ForgotPasswordSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: t.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(color: t.line, borderRadius: BorderRadius.circular(3)),
                ),
              ),
              const SizedBox(height: 24),
              if (controller.resetSent.value) ...[
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
                    child: Icon(Icons.mark_email_read_outlined, size: 40, color: t.textPrimary),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Cek email kamu', style: text.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(
                  'Link reset sudah dikirim ke ${controller.resetEmailController.text.trim()}. '
                  'Cek juga folder spam.',
                  textAlign: TextAlign.center,
                  style: text.bodyMedium?.copyWith(color: t.textMuted, fontSize: 14),
                ),
                const SizedBox(height: 24),
                AppButton(label: 'Kembali ke Login', onPressed: Get.back),
              ] else
                Form(
                  key: controller.resetFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Lupa kata sandi?', style: text.headlineSmall),
                      const SizedBox(height: 6),
                      Text(
                        'Masukkan email akunmu. Kami kirim link untuk membuat kata sandi baru.',
                        style: text.bodyMedium?.copyWith(color: t.textMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      AppTextField(
                        label: 'Email',
                        controller: controller.resetEmailController,
                        validator: controller.validateEmail,
                        icon: Icons.mail_outline_rounded,
                        hint: 'nama@gmail.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => controller.sendPasswordReset(),
                      ),
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Kirim Link Reset',
                        isLoading: controller.isSendingReset.value,
                        onPressed: controller.sendPasswordReset,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: Get.back,
                        child: Text('Batal', style: text.labelLarge),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
