import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';

/// Snackbar seragam untuk pesan sukses dan gagal.
void showSuccess(String title, String message) => _show(title, message, AppColors.success);

void showError(String title, String message) => _show(title, message, AppColors.danger);

void _show(String title, String message, Color color) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: color,
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
    duration: const Duration(seconds: 3),
  );
}
