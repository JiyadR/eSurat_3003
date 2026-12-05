import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/providers/surat_provider.dart';
import 'package:esurat_3003/services/surat_api_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layanan pura-pura: mengembalikan data tetap tanpa internet.
class ApiPuraPura extends SuratApiService {
  @override
  Future<List<Surat>> ambilSuratPusat() async {
    return [
      Surat.fromJson({
        'id': 'API-002',
        'nomor_surat': '800/412/BKD/2026',
        'tanggal': '2026-01-12',
        'pengirim': 'Badan Kepegawaian dan Pengembangan SDM',
        'penerima': 'Dinas Komunikasi dan Informatika',
        'perihal': 'Permohonan Data Kepegawaian Tahun 2026',
        'kategori': 'Permohonan',
        'sifat': 'Penting',
        'status': 'Selesai',
        'disposisi': 'Sekretaris Daerah',
        'kop_surat': 'Badan Kepegawaian dan Pengembangan SDM Provinsi Sumatera Barat',
        'lampiran_url': '',
        'lampiran_tipe': 'gambar',
      }),
      Surat.fromJson({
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
        'lampiran_url': '',
        'lampiran_tipe': 'gambar',
      }),
    ];
  }
}

void main() {
  test('daftar terurut tanggal terbaru dulu', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    expect(provider.daftarSurat.first.id, 'API-002');
    expect(provider.daftarSurat.last.id, 'API-001');
  });

  test('pencarian menemukan surat berdasarkan nomor', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    provider.cari('100/012');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
  });
}
