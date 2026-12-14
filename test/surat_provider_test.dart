import 'dart:io';

import 'package:esurat_3003/models/surat_model.dart';
import 'package:esurat_3003/providers/surat_provider.dart';
import 'package:esurat_3003/services/lampiran_service.dart';
import 'package:esurat_3003/services/surat_api_service.dart';
import 'package:esurat_3003/services/surat_database.dart';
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

/// Database pura-pura: menyimpan surat lokal di daftar memori,
/// tanpa SQLite sungguhan.
class DatabasePuraPura implements SuratDatabase {
  final List<Surat> isi = [];

  @override
  Future<List<Surat>> ambilMilik(String pemilikUid) async =>
      isi.where((s) => s.pemilikUid == pemilikUid).toList();

  @override
  Future<void> klaimSuratLama(String pemilikUid) async {
    for (var i = 0; i < isi.length; i++) {
      if (isi[i].pemilikUid.isEmpty) {
        isi[i] = isi[i].copyWith(pemilikUid: pemilikUid);
      }
    }
  }

  @override
  Future<void> tambah(Surat surat) async => isi.add(surat);

  @override
  Future<void> ubah(Surat surat) async {
    final i = isi.indexWhere((s) => s.id == surat.id);
    if (i >= 0) isi[i] = surat;
  }

  @override
  Future<void> hapus(String id) async =>
      isi.removeWhere((s) => s.id == id);
}

/// Pengelola lampiran pura-pura: tidak menyentuh file sungguhan,
/// hanya mencatat alamat salinan dan penghapusan.
class LampiranPuraPura implements LampiranService {
  final List<String> terhapus = [];

  @override
  Future<String> simpan(File berkas, String idSurat, String ekstensi) async =>
      'lampiran/$idSurat.$ekstensi';

  @override
  Future<void> hapus(String alamat) async => terhapus.add(alamat);
}

/// Membuat provider dengan semua layanan pura-pura.
SuratProvider buatProvider({
  DatabasePuraPura? database,
  LampiranPuraPura? lampiran,
  String? Function()? pemilikUidProvider,
}) {
  return SuratProvider(
    apiService: ApiPuraPura(),
    database: database ?? DatabasePuraPura(),
    lampiranService: lampiran ?? LampiranPuraPura(),
    pemilikUidProvider: pemilikUidProvider,
  );
}

/// Surat lokal contoh untuk tes Tahap 4.
Surat suratLokalContoh({
  String id = 'LOC-1',
  String nomor = '900/001/Disdik/2026',
  String perihal = 'Surat keterangan kegiatan sekolah',
}) {
  return Surat(
    id: id,
    nomorSurat: nomor,
    tanggal: '2026-12-10',
    pengirim: 'Dinas Pendidikan',
    penerima: 'Sekretariat Daerah',
    perihal: perihal,
    kategori: 'Pemberitahuan',
    sifat: 'Biasa',
    status: 'Baru',
    disposisi: 'Sekretaris Daerah',
    kopSurat: 'Dinas Pendidikan Provinsi Sumatera Barat',
    lampiranUrl: '',
    lampiranTipe: 'gambar',
    sumber: 'Lokal',
    lampiranNama: 'foto-surat.jpg',
  );
}

void main() {
  // Tes tidak menjalankan main() aplikasi, jadi format tanggal
  // Bahasa Indonesia disiapkan di sini (di aplikasi, ini dilakukan
  // initializeDateFormatting di main.dart).
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('daftar terurut tanggal terbaru dulu', () async {
    final provider = buatProvider();
    await provider.muatSurat();
    expect(provider.daftarSurat.first.id, 'API-003');
    expect(provider.daftarSurat.last.id, 'API-001');
  });

  test('pencarian menemukan surat berdasarkan nomor', () async {
    final provider = buatProvider();
    await provider.muatSurat();
    provider.cari('100/012');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
  });

  test('angka ringkasan kepala agenda benar', () async {
    final provider = buatProvider();
    await provider.muatSurat();
    expect(provider.jumlahSemua, 3);
    expect(provider.jumlahBaru, 1);
    expect(provider.jumlahSegera, 1);
    expect(provider.jumlahMenunggu, 1);
  });

  test('filter status dan sifat bekerja', () async {
    final provider = buatProvider();
    await provider.muatSurat();
    provider.aturFilter(sumber: 'Semua', status: 'Baru');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-003');

    provider.aturFilter(sumber: 'Semua', sifat: 'Segera');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.id, 'API-001');
  });

  test('filter pengirim dan kategori bisa digabung', () async {
    final provider = buatProvider();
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
    final provider = buatProvider();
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
    final provider = buatProvider();
    await provider.muatSurat();
    final grup = provider.daftarBergrup;
    expect(grup.length, 2);
    expect(grup.first.label, 'November 2026');
    expect(grup.first.surat.length, 1);
    expect(grup.last.label, 'Januari 2026');
    expect(grup.last.surat.length, 2);
  });

  // ---------- Tes Tahap 4: surat lokal ----------

  test('surat lokal baru muncul di daftar dan filter Saya', () async {
    final database = DatabasePuraPura();
    final provider = buatProvider(database: database);
    await provider.muatSurat();

    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));

    expect(provider.jumlahSemua, 4);
    expect(provider.jumlahSaya, 1);
    expect(provider.jumlahPusat, 3);
    expect(provider.daftarSurat.first.id, 'LOC-1'); // tanggal terbaru
    expect(
      provider.daftarSurat.first.lampiranUrl,
      'lampiran/LOC-1.jpg',
    );
    expect(database.isi.length, 1);

    provider.aturFilter(sumber: 'Saya');
    expect(provider.daftarSurat.length, 1);
    expect(provider.daftarSurat.first.sumber, 'Lokal');
  });

  test('nomor surat duplikat ditolak, pusat maupun lokal', () async {
    final provider = buatProvider();
    await provider.muatSurat();

    // Sama dengan nomor surat pusat API-003.
    expect(
      () => provider.tambahSurat(
        suratLokalContoh(nomor: '027/388/Diskominfo/2026'),
        File('foto.jpg'),
      ),
      throwsA(isA<FormatException>()),
    );

    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));
    // Sama dengan nomor surat lokal yang baru ditambah.
    expect(
      () => provider.tambahSurat(
        suratLokalContoh(id: 'LOC-2'),
        File('foto.jpg'),
      ),
      throwsA(isA<FormatException>()),
    );
    expect(provider.jumlahSaya, 1);
  });

  test('hapus surat lokal lalu urungkan mengembalikan', () async {
    final database = DatabasePuraPura();
    final lampiran = LampiranPuraPura();
    final provider = buatProvider(database: database, lampiran: lampiran);
    await provider.muatSurat();
    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));

    await provider.hapusSuratLokal(provider.suratById('LOC-1')!);
    expect(provider.jumlahSaya, 0);
    expect(database.isi.length, 0);
    // File lampiran belum dihapus selama masih bisa diurungkan.
    expect(lampiran.terhapus, isEmpty);

    await provider.urungkanHapus();
    expect(provider.jumlahSaya, 1);
    expect(database.isi.length, 1);
    expect(lampiran.terhapus, isEmpty);

    // Hapus lagi, lalu masa urungkan lewat: file ikut dihapus.
    await provider.hapusSuratLokal(provider.suratById('LOC-1')!);
    await provider.bersihkanLampiranHapus();
    expect(lampiran.terhapus, ['lampiran/LOC-1.jpg']);
  });

  test('edit surat lokal mengubah data, nomor sendiri tidak duplikat',
      () async {
    final provider = buatProvider();
    await provider.muatSurat();
    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));

    final hasil = suratLokalContoh(
      perihal: 'Surat keterangan kegiatan sekolah yang diperbarui',
    ).copyWith(
      lampiranUrl: 'lampiran/LOC-1.jpg',
      pemilikUid: 'pengguna-lokal',
    );
    await provider.ubahSurat(hasil);

    expect(
      provider.suratById('LOC-1')!.perihal,
      'Surat keterangan kegiatan sekolah yang diperbarui',
    );
    expect(provider.jumlahSaya, 1);
  });

  test('ubah status surat lokal tersimpan', () async {
    final database = DatabasePuraPura();
    final provider = buatProvider(database: database);
    await provider.muatSurat();
    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));

    await provider.ubahStatusSuratLokal('LOC-1', 'Diproses');
    expect(provider.suratById('LOC-1')!.status, 'Diproses');
    expect(database.isi.first.status, 'Diproses');
    expect(provider.jumlahMenunggu, 2); // 1 pusat + 1 lokal
  });
  test('surat lokal akun satu tidak terlihat oleh akun dua', () async {
    final database = DatabasePuraPura();
    var uidAktif = 'uid-akun-satu';
    final provider = buatProvider(
      database: database,
      pemilikUidProvider: () => uidAktif,
    );

    await provider.muatSurat();
    await provider.tambahSurat(suratLokalContoh(), File('foto.jpg'));
    expect(provider.jumlahSaya, 1);
    expect(database.isi.first.pemilikUid, 'uid-akun-satu');

    uidAktif = 'uid-akun-dua';
    await provider.muatSurat();
    expect(provider.jumlahSaya, 0);
    expect(provider.suratById('LOC-1'), isNull);

    uidAktif = 'uid-akun-satu';
    await provider.muatSurat();
    expect(provider.jumlahSaya, 1);
    expect(provider.suratById('LOC-1'), isNotNull);
  });
}
