import 'package:esurat_3003/models/surat_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Surat.fromJson membaca 13 field termasuk lampiran_tipe', () {
    final surat = Surat.fromJson({
      'id': 'API-001',
      'nomor_surat': '100/012/Setda/2026',
      'tanggal': '2026-01-08',
      'pengirim': 'Sekretariat Daerah',
      'penerima': 'Badan Kepegawaian dan Pengembangan SDM',
      'perihal': 'Undangan Rapat Koordinasi Awal Tahun Anggaran 2026',
      'kategori': 'Undangan',
      'sifat': 'Segera',
      'status': 'Selesai',
      'disposisi': 'Sekretaris Daerah',
      'kop_surat': 'Sekretariat Daerah Provinsi Sumatera Barat',
      'lampiran_url': 'https://contoh.test/lampiran.jpg',
      'lampiran_tipe': 'gambar',
    });

    expect(surat.id, 'API-001');
    expect(surat.nomorSurat, '100/012/Setda/2026');
    expect(surat.lampiranTipe, 'gambar');
    expect(surat.sumber, 'API');
    expect(surat.tanggalDate, DateTime(2026, 1, 8));
  });
}
