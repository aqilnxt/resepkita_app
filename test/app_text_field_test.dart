import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/core/theme/app_theme.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';
import 'package:resepkita_app/app/core/widgets/app_text_field.dart';

void main() {
  testWidgets('error baru muncul setelah submit, lalu hilang realtime saat diperbaiki', (tester) async {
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

    final email = find.byType(TextFormField).first;
    await tester.enterText(email, 'salah');
    await tester.pump();
    expect(find.text(Validators.email('salah')!), findsNothing); // belum submit

    formKey.currentState!.validate(); // tombol submit
    await tester.pump();
    expect(find.text(Validators.email('salah')!), findsOneWidget);
    expect(find.text(Validators.password('')!), findsOneWidget);

    await tester.enterText(email, 'koki@gmail.com');
    await tester.pump();
    expect(find.text(Validators.email('salah')!), findsNothing); // hilang realtime
  });
}
