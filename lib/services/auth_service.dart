import 'package:firebase_auth/firebase_auth.dart';

/// Pintu layanan autentikasi eSurat.
///
/// Halaman Login, Daftar, dan Profil berbicara dengan kelas ini, bukan
/// langsung ke Firebase. Dengan begitu alurnya mudah dijelaskan dan
/// pesan error Firebase bisa diterjemahkan di satu tempat.
abstract class AuthService {
  Stream<User?> perubahanStatusLogin();

  User? get penggunaSaatIni;

  Future<void> masuk({required String email, required String kataSandi});

  Future<void> daftar({
    required String nama,
    required String email,
    required String kataSandi,
  });

  Future<void> ubahNama(String nama);

  Future<void> keluar();
}

/// Implementasi AuthService memakai Firebase Authentication.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<User?> perubahanStatusLogin() {
    return _firebaseAuth.authStateChanges();
  }

  @override
  User? get penggunaSaatIni => _firebaseAuth.currentUser;

  @override
  Future<void> masuk({
    required String email,
    required String kataSandi,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: kataSandi,
    );
  }

  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String kataSandi,
  }) async {
    final hasil = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: kataSandi,
    );

    // Simpan nama sebagai displayName Firebase agar halaman Profil bisa
    // menampilkan nama pemilik akun, bukan nama tetap dari kode aplikasi.
    await hasil.user?.updateDisplayName(nama.trim());
    await hasil.user?.reload();
  }

  @override
  Future<void> ubahNama(String nama) async {
    final pengguna = _firebaseAuth.currentUser;
    if (pengguna == null) {
      throw StateError('Belum ada akun yang login.');
    }

    await pengguna.updateDisplayName(nama.trim());
    await pengguna.reload();
  }

  @override
  Future<void> keluar() {
    return _firebaseAuth.signOut();
  }
}

/// Menentukan nama yang ditampilkan di Profil.
///
/// Akun baru memakai nama yang diisi saat daftar. Akun lama yang belum
/// mempunyai nama ditampilkan sebagai "Pengguna eSurat" sampai namanya
/// diisi melalui tombol Ubah Nama.
String namaTampilPengguna({String? nama, String? email}) {
  final namaBersih = nama?.trim() ?? '';
  if (namaBersih.isNotEmpty) {
    return namaBersih;
  }

  final emailBersih = email?.trim() ?? '';
  if (emailBersih.isNotEmpty) {
    return 'Pengguna eSurat';
  }

  return 'Pengguna eSurat';
}

/// Mengambil huruf pertama nama untuk avatar Profil.
String inisialNama(String nama) {
  final bersih = nama.trim();
  if (bersih.isEmpty) {
    return 'P';
  }
  return bersih.substring(0, 1).toUpperCase();
}

/// Memeriksa bentuk email secara sederhana sebelum dikirim ke Firebase.
///
/// Ini hanya pemeriksaan awal di formulir. Firebase tetap menjadi
/// pemeriksa akhir apakah email dan kata sandi cocok.
bool emailTerlihatValid(String email) {
  final bersih = email.trim();
  final pola = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  return pola.hasMatch(bersih);
}

/// Mengubah kode error Firebase menjadi pesan Bahasa Indonesia yang
/// mudah dipahami pengguna.
String pesanErrorAuthDariKode(String kode) {
  switch (kode) {
    case 'invalid-email':
      return 'Format email belum benar. Periksa lagi alamat emailmu.';
    case 'missing-password':
      return 'Kata sandi belum diisi.';
    case 'weak-password':
      return 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.';
    case 'email-already-in-use':
      return 'Email ini sudah terdaftar. Silakan masuk dengan email tersebut.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email atau kata sandi tidak cocok. Periksa lagi, lalu coba masuk kembali.';
    case 'user-disabled':
      return 'Akun ini sedang dinonaktifkan. Hubungi pengelola aplikasi.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Tunggu sebentar, lalu coba lagi.';
    case 'network-request-failed':
      return 'Koneksi internet bermasalah. Periksa koneksimu, lalu coba lagi.';
    case 'operation-not-allowed':
      return 'Login email dan kata sandi belum diaktifkan di Firebase.';
    default:
      return 'Terjadi kendala saat memproses akun. Coba lagi sebentar lagi.';
  }
}

/// Mengambil pesan Bahasa Indonesia dari error Firebase Authentication.
String pesanErrorAuth(Object error) {
  if (error is FirebaseAuthException) {
    return pesanErrorAuthDariKode(error.code);
  }
  return 'Terjadi kendala saat memproses akun. Coba lagi sebentar lagi.';
}
