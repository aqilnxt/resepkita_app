import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_theme.dart';
import 'package:resepkita_app/app/core/widgets/app_dialog.dart';

void main() {
  testWidgets('tombol X menutup dialog tanpa memilih aksi utama', (tester) async {
    await tester.pumpWidget(GetMaterialApp(theme: AppTheme.lightTheme, home: const Scaffold()));

    final result = showStackedDialog(
      icon: Icons.info_outline_rounded,
      title: 'Belum bisa masuk',
      message: 'Email atau kata sandi tidak cocok.',
      confirmLabel: 'Daftar dengan Email Ini',
      cancelLabel: 'Cek Kata Sandi',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    expect(await result, isFalse);
    expect(find.text('Belum bisa masuk'), findsNothing);
  });
}
