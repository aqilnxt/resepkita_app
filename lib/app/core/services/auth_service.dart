import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

/// Sumber kebenaran status login (Firebase Auth) untuk seluruh aplikasi.
class AuthService extends GetxService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  static AuthService get to => Get.find<AuthService>();

  final FirebaseAuth _auth;
  StreamSubscription<User?>? _subscription;

  final isLoggedIn = false.obs;
  final currentEmail = ''.obs;
  final currentUid = ''.obs;

  // Rute yang dicegat AuthMiddleware (termasuk query, misal /saved?mealId=1), dibuka lagi setelah login
  String? redirectRoute;

  AuthService init() {
    _applyUser(_auth.currentUser);
    _subscription = _auth.authStateChanges().listen(_applyUser);
    return this;
  }

  void _applyUser(User? user) {
    isLoggedIn.value = user != null;
    currentEmail.value = user?.email ?? '';
    currentUid.value = user?.uid ?? '';
  }

  Future<void> register(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    _applyUser(credential.user);
  }

  Future<void> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    _applyUser(credential.user);
  }

  /// Kirim email berisi link untuk membuat kata sandi baru.
  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> logout() async {
    await _auth.signOut();
    _applyUser(null);
    redirectRoute = null;
  }

  /// Mengambil (lalu menghapus) rute yang tertunda karena dicegat AuthMiddleware.
  String? takeRedirect() {
    final route = redirectRoute;
    redirectRoute = null;
    return route;
  }

  /// Menerjemahkan kode error Firebase Auth ke pesan Bahasa Indonesia.
  static String mapError(Object error) {
    // Muncul saat Authentication belum diaktifkan sama sekali di Firebase Console
    if (error.toString().contains('CONFIGURATION_NOT_FOUND')) {
      return 'Login Email/Password belum diaktifkan di Firebase Console.';
    }
    if (error is! FirebaseAuthException) {
      return 'Terjadi kesalahan tak terduga. Silakan coba lagi.';
    }
    return switch (error.code) {
      'email-already-in-use' => 'Email ini sudah terdaftar. Silakan masuk.',
      'invalid-email' => 'Format email tidak valid.',
      'weak-password' => 'Kata sandi terlalu lemah, gunakan minimal 6 karakter.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' => 'Email atau kata sandi salah.',
      'user-disabled' => 'Akun ini telah dinonaktifkan.',
      'too-many-requests' => 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.',
      'network-request-failed' => 'Tidak ada koneksi internet. Periksa jaringanmu.',
      'operation-not-allowed' => 'Login Email/Password belum diaktifkan di Firebase Console.',
      _ => error.message ?? 'Autentikasi gagal (${error.code}).',
    };
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
