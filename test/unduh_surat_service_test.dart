import 'dart:convert';
import 'dart:io';

import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/services/unduh_surat_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Surat buatSurat({
  String lampiranUrl = '',
  String lampiranTipe = 'gambar',
  String sumber = 'API',
}) {
  return Surat(
    id: 'API-001',
    nomorSurat: '800/412/BKD/2026',
    tanggal: '2026-01-12',
    pengirim: 'Badan Kepegawaian dan Pengembangan SDM',
    penerima: 'Dinas Komunikasi dan Informatika',
    perihal: 'Permohonan Data Kepegawaian Tahun 2026',
    kategori: 'Permohonan',
    sifat: 'Penting',
    status: 'Diproses',
    disposisi: 'Sekretaris Daerah',
    kopSurat: 'Badan Kepegawaian dan Pengembangan SDM',
    lampiranUrl: lampiranUrl,
    lampiranTipe: lampiranTipe,
    sumber: sumber,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('nama file unduhan memakai nomor surat yang dibersihkan', () {
    final service = UnduhSuratService();
    expect(service.namaFile(buatSurat(), 'pdf'), '800-412-BKD-2026.pdf');
    expect(service.namaFile(buatSurat(), 'png'), '800-412-BKD-2026.png');
  });

  test('template A4 menghasilkan file PDF', () async {
    final hasil = await UnduhSuratService().buatPdf(
      buatSurat(),
      sekarang: DateTime(2026, 12, 14),
    );
    expect(hasil.namaFile, '800-412-BKD-2026.pdf');
    expect(ascii.decode(hasil.bytes.take(4).toList()), '%PDF');
    expect(hasil.bytes.length, greaterThan(1000));
  });

  test('PDF asli lokal diunduh apa adanya', () async {
    final folder = await Directory.systemTemp.createTemp('esurat-test-');
    addTearDown(() => folder.delete(recursive: true));
    final berkas = File('${folder.path}/asli.pdf');
    final isiAsli = ascii.encode('%PDF-1.4 isi asli');
    await berkas.writeAsBytes(isiAsli);

    final hasil = await UnduhSuratService().buatPdf(
      buatSurat(
        lampiranUrl: berkas.path,
        lampiranTipe: 'pdf',
        sumber: 'Lokal',
      ),
    );
    expect(hasil.bytes, isiAsli);
  });
}
