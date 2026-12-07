import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  static bool _isFirebaseReady = false;

  static bool get isFirebaseReady => _isFirebaseReady;

  /// Inisialisasi Firebase dengan aman.
  /// Jika file google-services.json / firebase_options belum dipasang,
  /// aplikasi tidak akan crash dan otomatis menyediakan fallback autentikasi.
  static Future<void> initFirebase() async {
    try {
      await Firebase.initializeApp();
      _isFirebaseReady = true;
    } catch (_) {
      _isFirebaseReady = false;
    }
  }

  /// Mendapatkan user Firebase yang sedang aktif (jika ada)
  static User? get currentUser {
    if (!_isFirebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Login dengan Email & Password menggunakan Firebase Auth
  static Future<String> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().contains('@')
        ? email.trim()
        : '${email.trim().toLowerCase().replaceAll(' ', '')}@sportify.id';

    if (_isFirebaseReady) {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password.trim(),
      );
      final user = credential.user;
      if (user?.displayName != null && user!.displayName!.trim().isNotEmpty) {
        return user.displayName!;
      }
      return cleanEmail.split('@').first;
    } else {
      // Fallback jika google-services.json belum ditaruh di android/app/
      await Future.delayed(const Duration(milliseconds: 600));
      return cleanEmail.split('@').first;
    }
  }

  /// Registrasi / Daftar Akun Baru ke Firebase Auth
  static Future<String> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().contains('@')
        ? email.trim()
        : '${email.trim().toLowerCase().replaceAll(' ', '')}@sportify.id';

    if (_isFirebaseReady) {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password.trim(),
      );
      if (name.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(name.trim());
      }
      return name.trim().isNotEmpty
          ? name.trim()
          : cleanEmail.split('@').first;
    } else {
      // Fallback jika google-services.json belum ditaruh di android/app/
      await Future.delayed(const Duration(milliseconds: 600));
      return name.trim().isNotEmpty
          ? name.trim()
          : cleanEmail.split('@').first;
    }
  }

  /// Logout dari Firebase Auth
  static Future<void> signOut() async {
    if (_isFirebaseReady) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
  }

  /// Menerjemahkan kode error Firebase Auth ke Bahasa Indonesia
  static String getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
          return 'Akun belum terdaftar. Silakan pilih tab "Daftar Akun" terlebih dahulu.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau kata sandi salah. Silakan periksa kembali.';
        case 'email-already-in-use':
          return 'Email ini sudah terdaftar. Silakan langsung masuk.';
        case 'weak-password':
          return 'Kata sandi terlalu lemah (minimal 6 karakter untuk Firebase).';
        case 'invalid-email':
          return 'Format alamat email tidak valid.';
        case 'network-request-failed':
          return 'Gagal terhubung ke server Firebase. Periksa koneksi internetmu.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan login. Coba lagi beberapa saat.';
        default:
          return error.message ?? 'Terjadi kesalahan autentikasi (${error.code}).';
      }
    }
    return 'Terjadi kesalahan saat memproses akun.';
  }
}
