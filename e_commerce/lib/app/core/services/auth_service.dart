import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final isLoggedIn = false.obs;
  final currentUserEmail = ''.obs;
  final currentUserName = ''.obs;
  final currentUserId = ''.obs;

  String? redirectRoute;

  StreamSubscription<User?>? _authSubscription;

  String get displayName {
    if (currentUserName.value.isNotEmpty) return currentUserName.value;
    return currentUserEmail.value.split('@').first;
  }

  Future<AuthService> init() async {
    _syncUser(_auth.currentUser);
    _authSubscription = _auth.authStateChanges().listen(_syncUser);
    return this;
  }

  void _syncUser(User? user) {
    isLoggedIn.value = user != null;
    currentUserEmail.value = user?.email ?? '';
    currentUserName.value = user?.displayName ?? '';
    currentUserId.value = user?.uid ?? '';
  }

  Future<void> register(String email, String password, {String? name}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (name != null && name.trim().isNotEmpty) {
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
    }
    _syncUser(_auth.currentUser);
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    _syncUser(_auth.currentUser);
  }

  Future<void> logout() async {
    await _auth.signOut();
    redirectRoute = null;
    _syncUser(null);
  }

  static String mapFirebaseAuthError(Object error) {
    if (error is! FirebaseAuthException) {
      return 'Terjadi kesalahan tidak terduga. Silakan coba lagi.';
    }
    switch (error.code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan login.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah, minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'operation-not-allowed':
        return 'Metode login Email/Password belum diaktifkan di Firebase Console.';
      default:
        return error.message ?? 'Autentikasi gagal.';
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
