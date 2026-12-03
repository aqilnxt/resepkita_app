import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:resepkita_app/app/core/services/auth_service.dart';
import 'package:resepkita_app/app/core/utils/validators.dart';

void main() {
  test('validasi email', () {
    expect(Validators.email(''), 'Email wajib diisi');
    expect(Validators.email('budi@'), contains('tidak valid'));
    expect(Validators.email(' budi@gmail.com '), isNull);
  });

  test('validasi kata sandi minimal 6 karakter dan konfirmasi harus sama', () {
    expect(Validators.password(''), 'Kata sandi wajib diisi');
    expect(Validators.password('abc'), 'Kata sandi minimal 6 karakter');
    expect(Validators.password('abcdef'), isNull);
    expect(Validators.confirmPassword('abcdeg', 'abcdef'), 'Konfirmasi kata sandi tidak cocok');
    expect(Validators.confirmPassword('abcdef', 'abcdef'), isNull);
  });

  test('error Firebase diterjemahkan ke Bahasa Indonesia', () {
    expect(
      AuthService.mapError(FirebaseAuthException(code: 'email-already-in-use')),
      'Email ini sudah terdaftar. Silakan masuk.',
    );
    expect(
      AuthService.mapError(FirebaseAuthException(code: 'invalid-credential')),
      'Email atau kata sandi salah.',
    );
    expect(AuthService.mapError(Exception('x')), contains('tak terduga'));
  });
}
