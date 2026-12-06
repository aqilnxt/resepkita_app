import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/core/theme/app_theme.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';
import 'package:resepkita_app/app/core/widgets/app_text_field.dart';

void main() {
  testWidgets('error hanya muncul di kolom yang diisi, sisanya setelah submit', (tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Form(
            key: formKey,
            child: Column(
              children: [
                AppTextField(
                  label: 'Email',
                  controller: TextEditingController(),
                  icon: Icons.mail_outline,
                  validator: Validators.email,
                ),
                AppTextField(
                  label: 'Kata sandi',
                  controller: TextEditingController(),
                  icon: Icons.lock_outline,
                  validator: Validators.password,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'salah');
    await tester.pump();
    expect(find.text(Validators.email('salah')!), findsOneWidget); // realtime
    expect(find.text(Validators.password('')!), findsNothing); // belum disentuh

    formKey.currentState!.validate(); // tombol submit
    await tester.pump();
    expect(find.text(Validators.password('')!), findsOneWidget);
  });
}
