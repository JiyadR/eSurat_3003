import 'dart:async';

import 'package:esurat_3003/providers/auth_provider.dart';
import 'package:esurat_3003/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthService implements AuthService {
  final StreamController<User?> _statusLogin =
      StreamController<User?>.broadcast();

  String? namaTerakhir;
  bool sudahKeluar = false;

  @override
  Stream<User?> perubahanStatusLogin() => _statusLogin.stream;

  @override
  User? get penggunaSaatIni => null;

  @override
  Future<void> masuk({
    required String email,
    required String kataSandi,
  }) async {}

  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String kataSandi,
  }) async {
    namaTerakhir = nama;
  }

  @override
  Future<void> ubahNama(String nama) async {
    namaTerakhir = nama;
  }

  @override
  Future<void> keluar() async {
    sudahKeluar = true;
  }

  Future<void> tutup() => _statusLogin.close();
}

void main() {
  group('AkunProvider', () {
    test('nama akun langsung berubah setelah ubahNama', () async {
      final service = _FakeAuthService();
      final provider = AkunProvider(authService: service);
      var jumlahNotifikasi = 0;
      provider.addListener(() => jumlahNotifikasi++);

      await provider.ubahNama('Tina Amelia');

      expect(service.namaTerakhir, 'Tina Amelia');
      expect(provider.namaAkun, 'Tina Amelia');
      expect(jumlahNotifikasi, 1);

      provider.dispose();
      await service.tutup();
    });

    test('nama akun terisi setelah daftar dan kosong setelah keluar',
        () async {
      final service = _FakeAuthService();
      final provider = AkunProvider(authService: service);

      await provider.daftar(
        nama: 'Tina Amelia',
        email: 'tina@example.com',
        kataSandi: 'rahasia',
      );
      expect(provider.namaAkun, 'Tina Amelia');

      await provider.keluar();
      expect(service.sudahKeluar, isTrue);
      expect(provider.namaAkun, isNull);
      expect(provider.sudahLogin, isFalse);

      provider.dispose();
      await service.tutup();
    });
  });
}
