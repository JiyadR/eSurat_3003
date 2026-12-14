import 'dart:io';

import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/pages/detail_surat_page.dart';
import 'package:esurat_3003/providers/surat_provider.dart';
import 'package:esurat_3003/services/lampiran_service.dart';
import 'package:esurat_3003/services/surat_api_service.dart';
import 'package:esurat_3003/services/surat_database.dart';
import 'package:esurat_3003/widgets/surat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

class _ApiKosong extends SuratApiService {
  @override
  Future<List<Surat>> ambilSuratPusat() async => [];
}

class _DatabaseKosong implements SuratDatabase {
  @override
  Future<List<Surat>> ambilMilik(String pemilikUid) async => [];

  @override
  Future<void> klaimSuratLama(String pemilikUid) async {}

  @override
  Future<void> tambah(Surat surat) async {}

  @override
  Future<void> ubah(Surat surat) async {}

  @override
  Future<void> hapus(String id) async {}
}

class _LampiranKosong implements LampiranService {
  @override
  Future<String> simpan(File berkas, String idSurat, String ekstensi) async =>
      berkas.path;

  @override
  Future<void> hapus(String alamat) async {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  const surat = Surat(
    id: 'API-001',
    nomorSurat: '800/412/BKD/2026',
    tanggal: '2026-01-12',
    pengirim: 'Dinas Pendidikan',
    penerima: 'Sekretariat Daerah',
    perihal: 'Undangan Rapat Koordinasi',
    kategori: 'Undangan',
    sifat: 'Penting',
    status: 'Diproses',
    disposisi: 'Kepala Dinas',
    kopSurat: 'Dinas Pendidikan',
    lampiranUrl: '',
    lampiranTipe: 'gambar',
  );

  testWidgets('kartu dan Detail memakai tag Hero yang sama', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: SuratCard(surat: surat, onTap: () {}))),
    );
    final heroKartu = tester.widget<Hero>(find.byType(Hero));
    expect(heroKartu.tag, 'avatar-surat-API-001');
  });

  testWidgets('Detail menampilkan alur disposisi dan tombol unduh', (
    tester,
  ) async {
    final provider = SuratProvider(
      apiService: _ApiKosong(),
      database: _DatabaseKosong(),
      lampiranService: _LampiranKosong(),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: DetailSuratPage(surat: surat)),
      ),
    );
    await tester.pump();

    final heroDetail = tester.widget<Hero>(find.byType(Hero));
    expect(heroDetail.tag, 'avatar-surat-API-001');
    expect(find.text('Alur Disposisi'), findsOneWidget);
    expect(find.text('Baru'), findsWidgets);
    expect(find.text('Diproses'), findsWidgets);
    expect(find.text('Selesai'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Unduh PDF'), 300);
    expect(find.text('Unduh PDF'), findsOneWidget);
    expect(find.text('Unduh PNG'), findsOneWidget);
  });
}
