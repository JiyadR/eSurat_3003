import 'dart:io';

import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/pages/profil_page.dart';
import 'package:esurat_3003/providers/auth_provider.dart';
import 'package:esurat_3003/providers/surat_provider.dart';
import 'package:esurat_3003/providers/tema_provider.dart';
import 'package:esurat_3003/services/auth_service.dart';
import 'package:esurat_3003/services/lampiran_service.dart';
import 'package:esurat_3003/services/surat_api_service.dart';
import 'package:esurat_3003/services/surat_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Surat _surat({
  required String id,
  required String status,
  String sumber = 'API',
  String sifat = 'Biasa',
}) {
  return Surat(
    id: id,
    nomorSurat: '800/$id/2026',
    tanggal: '2026-12-10',
    pengirim: 'Diskominfo',
    penerima: 'Sekretariat Daerah',
    perihal: 'Perihal $id',
    kategori: 'Undangan',
    sifat: sifat,
    status: status,
    disposisi: 'Sekretaris Daerah',
    kopSurat: 'Diskominfo',
    lampiranUrl: '',
    lampiranTipe: 'gambar',
    sumber: sumber,
    pemilikUid: sumber == 'Lokal' ? 'uid-saya' : '',
  );
}

class _ApiPuraPura extends SuratApiService {
  @override
  Future<List<Surat>> ambilSuratPusat() async => [
        _surat(id: 'API-1', status: 'Baru', sifat: 'Segera'),
        _surat(id: 'API-2', status: 'Selesai'),
      ];
}

class _DatabasePuraPura implements SuratDatabase {
  final List<Surat> isi = [
    _surat(id: 'LOC-1', status: 'Diproses', sumber: 'Lokal'),
  ];

  @override
  Future<List<Surat>> ambilMilik(String pemilikUid) async =>
      isi.where((s) => s.pemilikUid == pemilikUid).toList();

  @override
  Future<void> klaimSuratLama(String pemilikUid) async {}

  @override
  Future<void> tambah(Surat surat) async => isi.add(surat);

  @override
  Future<void> ubah(Surat surat) async {}

  @override
  Future<void> hapus(String id) async {}
}

class _LampiranPuraPura implements LampiranService {
  @override
  Future<String> simpan(File berkas, String idSurat, String ekstensi) async =>
      'lampiran/$idSurat.$ekstensi';

  @override
  Future<void> hapus(String alamat) async {}
}

class _AuthPuraPura implements AuthService {
  @override
  Stream<User?> perubahanStatusLogin() => const Stream.empty();

  @override
  User? get penggunaSaatIni => null;

  @override
  Future<void> masuk({required String email, required String kataSandi}) async {}

  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String kataSandi,
  }) async {}

  @override
  Future<void> ubahNama(String nama) async {}

  @override
  Future<void> keluar() async {}
}

void main() {
  testWidgets('Profil menampilkan statistik dan sakelar mode gelap',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final suratProvider = SuratProvider(
      apiService: _ApiPuraPura(),
      database: _DatabasePuraPura(),
      lampiranService: _LampiranPuraPura(),
      pemilikUidProvider: () => 'uid-saya',
    );
    await suratProvider.muatSurat();
    final temaProvider = TemaProvider();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AkunProvider(authService: _AuthPuraPura()),
          ),
          ChangeNotifierProvider.value(value: suratProvider),
          ChangeNotifierProvider.value(value: temaProvider),
        ],
        child: const MaterialApp(home: Scaffold(body: ProfilPage())),
      ),
    );
    await tester.pump();

    expect(find.text('Statistik surat'), findsOneWidget);
    expect(find.text('Total surat'), findsOneWidget);
    expect(find.text('3 surat'), findsOneWidget);
    expect(find.text('Arsip pusat'), findsOneWidget);
    expect(find.text('2 surat'), findsOneWidget);
    expect(find.text('Surat saya'), findsOneWidget);
    expect(find.text('Diproses'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);

    // Sakelar berada di bawah layar awal ListView, jadi tes harus
    // menggulir dulu sebelum mencari tulisan Mode gelap.
    await tester.scrollUntilVisible(find.byType(Switch), 200);
    expect(find.text('Mode gelap'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(temaProvider.modeGelap, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(TemaProvider.kunciModeGelap), isTrue);
  });
}