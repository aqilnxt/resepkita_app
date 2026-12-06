import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';
import 'app_button.dart';
import 'app_icon_button.dart';
import 'app_text_field.dart';

/// Component "Dialog": ikon dalam lingkaran, judul, pesan, dua tombol.
/// Mengembalikan true jika tombol konfirmasi ditekan.
Future<bool> showConfirmDialog({
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool danger = false,
}) async {
  final result = await Get.dialog<bool>(
    _AppDialog(
      icon: icon,
      title: title,
      message: message,
      danger: danger,
      actions: [
        Expanded(
          child: AppButton(
            label: cancelLabel,
            variant: AppButtonVariant.neutral,
            onPressed: () => Get.back(result: false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            label: confirmLabel,
            variant: danger ? AppButtonVariant.danger : AppButtonVariant.primary,
            onPressed: () => Get.back(result: true),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Dialog dengan tombol bertumpuk, dipakai saat label konfirmasi panjang.
Future<bool> showStackedDialog({
  required IconData icon,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final result = await Get.dialog<bool>(
    _AppDialog(
      icon: icon,
      title: title,
      message: message,
      stacked: true,
      actions: [
        AppButton(label: confirmLabel, onPressed: () => Get.back(result: true)),
        const SizedBox(height: 8),
        AppButton(
          label: cancelLabel,
          variant: AppButtonVariant.outline,
          onPressed: () => Get.back(result: false),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Dialog catatan pribadi (simpan / ubah). Mengembalikan null jika dibatalkan.
Future<String?> showNoteDialog({
  required String title,
  required String message,
  String initial = '',
}) async {
  final controller = TextEditingController(text: initial);
  final note = await Get.dialog<String>(
    _AppDialog(
      icon: Icons.sticky_note_2_outlined,
      title: title,
      message: message,
      content: AppTextField(
        label: 'Catatan pribadi',
        controller: controller,
        icon: null,
        hint: 'Misal: masak hari Minggu',
        autofocus: true,
        maxLines: 3,
        maxLength: 200,
      ),
      actions: [
        Expanded(
          child: AppButton(
            label: 'Batal',
            variant: AppButtonVariant.neutral,
            onPressed: () => Get.back(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            label: 'Simpan',
            onPressed: () => Get.back(result: controller.text),
          ),
        ),
      ],
    ),
  );
  controller.dispose();
  return note;
}

class _AppDialog extends StatelessWidget {
  const _AppDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.danger = false,
    this.stacked = false,
    this.content,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final bool danger;
  final bool stacked;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: danger ? t.errorSoft : t.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: danger ? t.error : t.textPrimary),
          ),
          const SizedBox(height: 16),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: t.textMuted, fontSize: 14),
          ),
          if (content != null) ...[const SizedBox(height: 16), content!],
          const SizedBox(height: 20),
          stacked ? Column(children: actions) : Row(children: actions),
        ],
      ),
    );
    return Dialog(
      backgroundColor: t.background,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      // Dialog bertumpuk tidak punya tombol "Batal", jadi beri jalan keluar yang jelas
      child: stacked
          ? Stack(
              children: [
                body,
                Positioned(
                  top: 12,
                  right: 12,
                  child: AppIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Tutup',
                    size: 36,
                    onPressed: () => Get.back(result: false),
                  ),
                ),
              ],
            )
          : body,
    );
  }
}
