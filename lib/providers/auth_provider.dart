import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// Pusat status akun eSurat.
///
/// Provider ini dipasang satu kali di atas MaterialApp. Penjaga login,
/// halaman Login, Daftar, Profil, dan sapaan Home membaca status yang
/// sama dari sini. Setelah nama diubah, provider langsung memberi tahu
/// semua halaman yang mendengarkan.
class AkunProvider extends ChangeNotifier {
  AkunProvider({required AuthService authService})
    : _authService = authService {
    _pengguna = _authService.penggunaSaatIni;
    _namaAkun = _pengguna?.displayName;
    _memeriksaSesi = _pengguna == null;

    _langgananStatusLogin = _authService.perubahanStatusLogin().listen(
      (pengguna) {
        _pengguna = pengguna;
        _namaAkun = pengguna?.displayName;
        _memeriksaSesi = false;
        notifyListeners();
      },
      onError: (Object error) {
        _errorStatusLogin = error;
        _memeriksaSesi = false;
        notifyListeners();
      },
    );
  }

  final AuthService _authService;
  late final StreamSubscription<User?> _langgananStatusLogin;

  User? _pengguna;
  String? _namaAkun;
  bool _memeriksaSesi = true;
  Object? _errorStatusLogin;

  User? get pengguna => _pengguna;

  String? get namaAkun => _namaAkun;

  String? get emailAkun => _pengguna?.email;

  bool get memeriksaSesi => _memeriksaSesi;

  Object? get errorStatusLogin => _errorStatusLogin;

  bool get sudahLogin => _pengguna != null;

  Future<void> masuk({
    required String email,
    required String kataSandi,
  }) async {
    await _authService.masuk(email: email, kataSandi: kataSandi);
    _segarkanDariLayanan();
  }

  Future<void> daftar({
    required String nama,
    required String email,
    required String kataSandi,
  }) async {
    await _authService.daftar(
      nama: nama,
      email: email,
      kataSandi: kataSandi,
    );
    _pengguna = _authService.penggunaSaatIni;
    _namaAkun = nama.trim();
    _memeriksaSesi = false;
    _errorStatusLogin = null;
    notifyListeners();
  }

  Future<void> ubahNama(String nama) async {
    await _authService.ubahNama(nama);
    _pengguna = _authService.penggunaSaatIni;
    _namaAkun = nama.trim();
    notifyListeners();
  }

  Future<void> keluar() async {
    await _authService.keluar();
    _pengguna = null;
    _namaAkun = null;
    _memeriksaSesi = false;
    _errorStatusLogin = null;
    notifyListeners();
  }

  void _segarkanDariLayanan() {
    _pengguna = _authService.penggunaSaatIni;
    _namaAkun = _pengguna?.displayName;
    _memeriksaSesi = false;
    _errorStatusLogin = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _langgananStatusLogin.cancel();
    super.dispose();
  }
}
