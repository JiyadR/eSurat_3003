import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/providers/surat_provider.dart';
import 'package:esurat_3003/services/surat_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Layanan pura-pura: mengembalikan data tetap tanpa internet.
class ApiPuraPura extends SuratApiService {
  @override
  Future<List<Surat>> ambilSuratPusat() async {
    return [
      Surat.fromJson({
        'id': 'API-003',
        'nomor_surat': '027/388/Diskominfo/2026',
        'tanggal': '2026-11-03',
        'pengirim': 'Dinas Komunikasi dan Informatika',
        'penerima': 'Sekretariat Daerah',
        'perihal': 'Laporan Kinerja Layanan Digital Triwulan III 2026',
        'kategori': 'Laporan',
        'sifat': 'Biasa',
        'status': 'Baru',
        'disposisi': 'Sekretaris Daerah',
        'kop_surat': 'Dinas Komunikasi dan Informatika Provinsi Sumatera Barat',
        'lampiran_url': '',
        'lampiran_tipe': 'gambar',
      }),
      Surat.fromJson({
        'id': 'API-002',
        'nomor_surat': '800/412/BKD/2026',
        'tanggal': '2026-01-12',
        'pengirim': 'Badan Kepegawaian dan Pengembangan SDM',
        'penerima': 'Dinas Komunikasi dan Informatika',
        'perihal': 'Permohonan Data Kepegawaian Tahun 2026',
        'kategori': 'Permohonan',
        'sifat': 'Penting',
        'status': 'Diproses',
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
  // Tes tidak menjalankan main() aplikasi, jadi format tanggal
  // Bahasa Indonesia disiapkan di sini (di aplikasi, ini dilakukan
  // initializeDateFormatting di main.dart).
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('daftar terurut tanggal terbaru dulu', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    expect(provider.daftarSurat.first.id, 'API-003');
    expect(provider.daftarSurat.last.id, 'API-001');
  });

  test('pencarian menemukan surat berdasarkan nomor', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    provider.cari('100/012');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
  });

  test('angka ringkasan kepala agenda benar', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    expect(provider.jumlahSemua, 3);
    expect(provider.jumlahBaru, 1);
    expect(provider.jumlahSegera, 1);
    expect(provider.jumlahMenunggu, 1);
  });

  test('filter status dan sifat bekerja', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    provider.aturFilter(sumber: 'Semua', status: 'Baru');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-003');

    provider.aturFilter(sumber: 'Semua', sifat: 'Segera');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
  });

  test('filter pengirim dan kategori bisa digabung', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    provider.aturFilter(
      sumber: 'Semua',
      pengirim: 'Sekretariat Daerah',
      kategori: 'Undangan',
    );
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
    expect(provider.jumlahFilterAktif, 2);
  });

  test('saringan cepat bisa dimatikan lagi dan reset mengembalikan daftar',
      () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    provider.saringCepatBaru();
    expect(provider.daftarSurat.length, 1);
    provider.saringCepatBaru();
    expect(provider.daftarSurat.length, 3);

    provider.aturFilter(sumber: 'Saya');
    expect(provider.daftarSurat.length, 0);
    provider.resetSemua();
    expect(provider.daftarSurat.length, 3);
    expect(provider.adaSaringan, false);
  });

  test('daftar terkelompok per bulan, bulan terbaru dulu', () async {
    final provider = SuratProvider(apiService: ApiPuraPura());
    await provider.muatSurat();
    final grup = provider.daftarBergrup;
    expect(grup.length, 2);
    expect(grup.first.label, 'November 2026');
    expect(grup.first.surat.length, 1);
    expect(grup.last.label, 'Januari 2026');
    expect(grup.last.surat.length, 2);
  });
}
