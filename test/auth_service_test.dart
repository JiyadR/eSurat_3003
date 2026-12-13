import 'package:esurat_3003/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('emailTerlihatValid', () {
    test('menerima email dengan bentuk yang benar', () {
      expect(emailTerlihatValid('pegawai@instansi.go.id'), isTrue);
      expect(emailTerlihatValid('  jiyad@example.com  '), isTrue);
    });

    test('menolak email yang bentuknya belum benar', () {
      expect(emailTerlihatValid(''), isFalse);
      expect(emailTerlihatValid('pegawai'), isFalse);
      expect(emailTerlihatValid('pegawai@instansi'), isFalse);
      expect(emailTerlihatValid('pegawai @instansi.go.id'), isFalse);
    });
  });

  group('namaTampilPengguna', () {
    test('memakai nama akun yang tersimpan di Firebase', () {
      expect(
        namaTampilPengguna(nama: '  Tina  ', email: 'tina@example.com'),
        'Tina',
      );
    });

    test('memakai nama umum untuk akun lama yang belum punya nama', () {
      expect(
        namaTampilPengguna(nama: null, email: 'tina@example.com'),
        'Pengguna eSurat',
      );
      expect(namaTampilPengguna(nama: '   ', email: null), 'Pengguna eSurat');
    });

    test('mengambil inisial nama untuk avatar', () {
      expect(inisialNama('tina'), 'T');
      expect(inisialNama('  Jiyad'), 'J');
      expect(inisialNama(''), 'P');
    });
  });

  group('pesanErrorAuthDariKode', () {
    test('menerjemahkan email yang sudah terdaftar', () {
      expect(
        pesanErrorAuthDariKode('email-already-in-use'),
        contains('sudah terdaftar'),
      );
    });

    test('menerjemahkan kata sandi yang terlalu lemah', () {
      expect(
        pesanErrorAuthDariKode('weak-password'),
        contains('minimal 6 karakter'),
      );
    });

    test('menerjemahkan email atau kata sandi yang tidak cocok', () {
      expect(
        pesanErrorAuthDariKode('invalid-credential'),
        contains('tidak cocok'),
      );
    });

    test('memberi pesan umum untuk kode yang tidak dikenal', () {
      expect(
        pesanErrorAuthDariKode('kode-baru'),
        contains('Terjadi kendala'),
      );
    });
  });
}
