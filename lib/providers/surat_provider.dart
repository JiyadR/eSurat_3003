import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/surat_model.dart';
import '../services/lampiran_service.dart';
import '../services/surat_api_service.dart';
import '../services/surat_database.dart';

/// Satu kelompok surat dalam satu bulan, untuk kepala grup agenda.
class GrupSurat {
  /// Label grup, contoh "November 2026" atau "Hari ini".
  final String label;

  /// Angka tanggal surat terbaru di grup ini (angka besar di kepala grup).
  final int angkaTanggal;

  final List<Surat> surat;

  const GrupSurat({
    required this.label,
    required this.angkaTanggal,
    required this.surat,
  });
}

/// Mengatur daftar surat yang tampil di layar.
///
/// Layanan API, database lokal, dan pengelola lampiran diberikan
/// lewat constructor (bukan dibuat di dalam), supaya saat pengujian
/// bisa diganti data pura-pura tanpa internet dan tanpa SQLite.
///
/// Tahap 3 menambah: filter enam kelompok (sumber, pengirim, penerima,
/// kategori, status, sifat), angka ringkasan kepala agenda, dan
/// pengelompokan daftar per bulan.
///
/// Tahap 4 menambah: surat lokal dari SQLite digabung dengan surat
/// pusat, tambah/edit/hapus surat lokal (dengan urungkan), ubah
/// status surat lokal, dan penolakan nomor surat yang duplikat.
class SuratProvider extends ChangeNotifier {
  final SuratApiService _apiService;
  final SuratDatabase _database;
  final LampiranService _lampiranService;
  final String? Function()? _pemilikUidProvider;

  SuratProvider({
    required SuratApiService apiService,
    required SuratDatabase database,
    required LampiranService lampiranService,
    String? Function()? pemilikUidProvider,
  })  : _apiService = apiService,
        _database = database,
        _lampiranService = lampiranService,
        _pemilikUidProvider = pemilikUidProvider;

  String? _pemilikTerakhir;

  /// UID akun yang sedang login. Pada tes lama tanpa penyedia UID,
  /// dipakai satu pemilik tetap agar perilaku lokal tetap bisa diuji.
  String? get _pemilikUidAktif {
    if (_pemilikUidProvider == null) return 'pengguna-lokal';
    final uid = _pemilikUidProvider()?.trim() ?? '';
    return uid.isEmpty ? null : uid;
  }

  bool _milikAkunAktif(Surat surat) =>
      surat.lokal && surat.pemilikUid == _pemilikUidAktif;

  List<Surat> _suratPusat = [];
  List<Surat> _suratLokal = [];

  /// Semua surat: arsip pusat digabung surat buatan sendiri.
  List<Surat> get _semuaSurat => [..._suratPusat, ..._suratLokal];

  /// Surat lokal yang baru dihapus, disimpan sementara supaya bisa
  /// diurungkan. File lampirannya baru benar-benar dihapus setelah
  /// masa urungkan lewat (lihat [bersihkanLampiranHapus]).
  Surat? _terakhirDihapus;
  bool _sedangMemuat = false;
  String? _pesanError;
  String _kataCari = '';

  // Filter aktif. Nilai null berarti kelompok itu tidak menyaring.
  String _filterSumber = 'Semua'; // Semua | Pusat | Saya
  String? _filterPengirim;
  String? _filterPenerima;
  String? _filterKategori;
  String? _filterStatus;
  String? _filterSifat;

  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;
  String get kataCari => _kataCari;
  String get filterSumber => _filterSumber;
  String? get filterPengirim => _filterPengirim;
  String? get filterPenerima => _filterPenerima;
  String? get filterKategori => _filterKategori;
  String? get filterStatus => _filterStatus;
  String? get filterSifat => _filterSifat;

  /// True bila ada kata cari atau filter yang sedang menyaring daftar.
  bool get adaSaringan =>
      _kataCari.trim().isNotEmpty || jumlahFilterAktif > 0;

  /// Jumlah kelompok filter yang aktif (untuk lencana tombol Filter).
  int get jumlahFilterAktif {
    var jumlah = 0;
    if (_filterSumber != 'Semua') jumlah++;
    if (_filterPengirim != null) jumlah++;
    if (_filterPenerima != null) jumlah++;
    if (_filterKategori != null) jumlah++;
    if (_filterStatus != null) jumlah++;
    if (_filterSifat != null) jumlah++;
    return jumlah;
  }

  // Angka ringkasan kepala agenda, dihitung dari seluruh surat
  // (bukan dari hasil saringan), supaya angkanya tidak berubah-ubah
  // saat pegawai sedang menyaring.
  int get jumlahSemua => _semuaSurat.length;
  int get jumlahPusat => _suratPusat.length;
  int get jumlahSaya => _suratLokal.length;
  int get jumlahBaru => _semuaSurat.where((s) => s.status == 'Baru').length;
  int get jumlahSegera =>
      _semuaSurat.where((s) => s.sifat == 'Segera').length;

  /// Surat berstatus Diproses: sudah diterima, masih menunggu disposisi
  /// selesai.
  int get jumlahMenunggu =>
      _semuaSurat.where((s) => s.status == 'Diproses').length;
  int get jumlahSelesai =>
      _semuaSurat.where((s) => s.status == 'Selesai').length;

  /// Daftar yang tampil: sudah disaring kata cari + filter, lalu
  /// diurutkan tanggal terbaru lebih dulu.
  List<Surat> get daftarSurat {
    final kata = _kataCari.trim().toLowerCase();
    final hasil = _semuaSurat.where((s) {
      if (_filterSumber == 'Pusat' && s.sumber != 'API') return false;
      if (_filterSumber == 'Saya' && s.sumber != 'Lokal') return false;
      if (_filterPengirim != null && s.pengirim != _filterPengirim) {
        return false;
      }
      if (_filterPenerima != null && s.penerima != _filterPenerima) {
        return false;
      }
      if (_filterKategori != null && s.kategori != _filterKategori) {
        return false;
      }
      if (_filterStatus != null && s.status != _filterStatus) return false;
      if (_filterSifat != null && s.sifat != _filterSifat) return false;
      if (kata.isEmpty) return true;
      return s.nomorSurat.toLowerCase().contains(kata) ||
          s.perihal.toLowerCase().contains(kata) ||
          s.pengirim.toLowerCase().contains(kata) ||
          s.penerima.toLowerCase().contains(kata) ||
          s.kategori.toLowerCase().contains(kata) ||
          s.kopSurat.toLowerCase().contains(kata);
    }).toList();
    hasil.sort((a, b) => b.tanggalDate.compareTo(a.tanggalDate));
    return hasil;
  }

  /// Daftar tampil yang dikelompokkan per bulan (bulan terbaru dulu).
  ///
  /// Data arsip pusat membentang Januari–November 2026 dengan tanggal
  /// yang hampir semuanya berbeda, jadi grup per bulan lebih enak
  /// dibaca daripada grup per tanggal. Bila surat terbaru bertanggal
  /// hari ini, label grupnya menjadi "Hari ini" seperti di Figma.
  List<GrupSurat> get daftarBergrup {
    final daftar = daftarSurat;
    final grup = <GrupSurat>[];
    final hariIni = DateTime.now();
    for (final surat in daftar) {
      final t = surat.tanggalDate;
      final label = (t.year == hariIni.year &&
              t.month == hariIni.month &&
              t.day == hariIni.day)
          ? 'Hari ini'
          : DateFormat('MMMM yyyy', 'id_ID').format(t);
      if (grup.isEmpty || grup.last.label != label) {
        grup.add(GrupSurat(label: label, angkaTanggal: t.day, surat: [surat]));
      } else {
        grup.last.surat.add(surat);
      }
    }
    return grup;
  }

  /// Mengambil surat lokal dari SQLite lalu surat pusat dari internet.
  ///
  /// Surat lokal dimuat lebih dulu dan tetap tampil walaupun internet
  /// mati: pesan gagal hanya menjadi keadaan gagal penuh bila tidak
  /// ada surat apa pun yang bisa ditampilkan.
  Future<void> muatSurat() async {
    final pemilikUid = _pemilikUidAktif;
    if (_pemilikTerakhir != pemilikUid) {
      // Akun berganti: kosongkan surat lokal akun sebelumnya lebih dulu
      // agar tidak sempat terlihat oleh akun yang baru login.
      _suratLokal = [];
      _terakhirDihapus = null;
      _pemilikTerakhir = pemilikUid;
    }
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();
    try {
      if (pemilikUid == null) {
        _suratLokal = [];
      } else {
        await _database.klaimSuratLama(pemilikUid);
        _suratLokal = await _database.ambilMilik(pemilikUid);
      }
    } catch (e) {
      _suratLokal = [];
    }
    try {
      _suratPusat = await _apiService.ambilSuratPusat();
    } catch (e) {
      _pesanError =
          'Data surat pusat gagal dimuat. Periksa koneksi internet, lalu coba lagi.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Mencari satu surat berdasarkan id (dipakai halaman Detail supaya
  /// isinya selalu mengikuti data terbaru, misalnya setelah status
  /// diubah). Mengembalikan null bila tidak ditemukan.
  Surat? suratById(String id) {
    for (final s in _semuaSurat) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// True bila nomor surat sudah dipakai surat lain (pusat atau lokal).
  /// [kecualiId] dipakai saat mengedit: nomor surat itu sendiri tidak
  /// dihitung duplikat.
  bool nomorSudahDipakai(String nomor, {String? kecualiId}) {
    final dicari = nomor.trim().toLowerCase();
    return _semuaSurat.any(
      (s) => s.id != kecualiId && s.nomorSurat.trim().toLowerCase() == dicari,
    );
  }

  /// Menambah surat lokal baru. [berkasLampiran] adalah file pilihan
  /// pegawai (foto/gambar/PDF); file itu disalin ke folder tetap
  /// aplikasi dan alamat salinannya yang disimpan.
  ///
  /// Melempar [FormatException] berbahasa Indonesia bila nomor surat
  /// duplikat, supaya formulir bisa menampilkan pesannya.
  Future<void> tambahSurat(Surat surat, File berkasLampiran) async {
    final pemilikUid = _pemilikUidAktif;
    if (pemilikUid == null) {
      throw const FormatException(
        'Silakan masuk dulu sebelum menambah surat.',
      );
    }
    if (nomorSudahDipakai(surat.nomorSurat)) {
      throw const FormatException(
          'Nomor surat ini sudah dipakai. Periksa lagi nomornya.');
    }
    final ekstensi = surat.lampiranTipe == 'pdf'
        ? 'pdf'
        : _ekstensiGambar(berkasLampiran.path);
    final alamat = await _lampiranService.simpan(
      berkasLampiran,
      surat.id,
      ekstensi,
    );
    final tersimpan = surat.copyWith(
      lampiranUrl: alamat,
      pemilikUid: pemilikUid,
    );
    await _database.tambah(tersimpan);
    _suratLokal = [tersimpan, ..._suratLokal];
    notifyListeners();
  }

  /// Mengubah surat lokal. Bila [berkasBaru] diisi, lampiran diganti
  /// dan file lama dihapus; bila kosong, lampiran lama tetap dipakai.
  Future<void> ubahSurat(Surat surat, {File? berkasBaru}) async {
    if (!_milikAkunAktif(surat)) {
      throw const FormatException(
        'Surat ini bukan milik akun yang sedang login.',
      );
    }
    if (nomorSudahDipakai(surat.nomorSurat, kecualiId: surat.id)) {
      throw const FormatException(
          'Nomor surat ini sudah dipakai. Periksa lagi nomornya.');
    }
    var hasil = surat;
    if (berkasBaru != null) {
      final ekstensi = surat.lampiranTipe == 'pdf'
          ? 'pdf'
          : _ekstensiGambar(berkasBaru.path);
      final alamatBaru =
          await _lampiranService.simpan(berkasBaru, surat.id, ekstensi);
      final alamatLama = suratById(surat.id)?.lampiranUrl ?? '';
      hasil = surat.copyWith(lampiranUrl: alamatBaru);
      if (alamatLama.isNotEmpty && alamatLama != alamatBaru) {
        await _lampiranService.hapus(alamatLama);
      }
    }
    await _database.ubah(hasil);
    _suratLokal = [
      for (final s in _suratLokal) s.id == hasil.id ? hasil : s,
    ];
    notifyListeners();
  }

  /// Menghapus surat lokal (dari geseran kartu di Home). Suratnya
  /// hilang dari daftar dan database, tetapi file lampirannya baru
  /// dihapus setelah masa urungkan lewat.
  Future<void> hapusSuratLokal(Surat surat) async {
    if (!_milikAkunAktif(surat)) return;
    await _database.hapus(surat.id);
    _suratLokal = _suratLokal.where((s) => s.id != surat.id).toList();
    _terakhirDihapus = surat;
    notifyListeners();
  }

  /// Mengembalikan surat lokal yang baru dihapus (tombol Urungkan).
  Future<void> urungkanHapus() async {
    final surat = _terakhirDihapus;
    if (surat == null || !_milikAkunAktif(surat)) return;
    await _database.tambah(surat);
    _suratLokal = [surat, ..._suratLokal];
    _terakhirDihapus = null;
    notifyListeners();
  }

  /// Menghapus file lampiran surat yang penghapusannya sudah tidak
  /// bisa diurungkan lagi. Dipanggil Home saat pemberitahuan
  /// "Surat dihapus" tertutup tanpa menekan Urungkan.
  Future<void> bersihkanLampiranHapus() async {
    final surat = _terakhirDihapus;
    if (surat == null || !_milikAkunAktif(surat)) return;
    _terakhirDihapus = null;
    await _lampiranService.hapus(surat.lampiranUrl);
  }

  /// Mengubah status surat lokal: Baru → Diproses → Selesai.
  /// Surat pusat tidak bisa diubah statusnya dari aplikasi.
  Future<void> ubahStatusSuratLokal(String id, String statusBaru) async {
    final surat = suratById(id);
    if (surat == null || !_milikAkunAktif(surat)) return;
    final hasil = surat.copyWith(status: statusBaru);
    await _database.ubah(hasil);
    _suratLokal = [
      for (final s in _suratLokal) s.id == id ? hasil : s,
    ];
    notifyListeners();
  }

  /// Ekstensi gambar dari alamat file: 'png' tetap png, selain itu jpg.
  String _ekstensiGambar(String alamat) {
    return alamat.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
  }

  void cari(String kata) {
    _kataCari = kata;
    notifyListeners();
  }

  /// Menerapkan pilihan dari lembar filter sekaligus.
  void aturFilter({
    required String sumber,
    String? pengirim,
    String? penerima,
    String? kategori,
    String? status,
    String? sifat,
  }) {
    _filterSumber = sumber;
    _filterPengirim = pengirim;
    _filterPenerima = penerima;
    _filterKategori = kategori;
    _filterStatus = status;
    _filterSifat = sifat;
    notifyListeners();
  }

  /// Menghapus satu kelompok filter (dipakai chip filter aktif).
  void hapusFilter(String kelompok) {
    switch (kelompok) {
      case 'sumber':
        _filterSumber = 'Semua';
        break;
      case 'pengirim':
        _filterPengirim = null;
        break;
      case 'penerima':
        _filterPenerima = null;
        break;
      case 'kategori':
        _filterKategori = null;
        break;
      case 'status':
        _filterStatus = null;
        break;
      case 'sifat':
        _filterSifat = null;
        break;
    }
    notifyListeners();
  }

  /// Menghapus semua filter, kata cari tetap.
  void resetFilter() {
    _filterSumber = 'Semua';
    _filterPengirim = null;
    _filterPenerima = null;
    _filterKategori = null;
    _filterStatus = null;
    _filterSifat = null;
    notifyListeners();
  }

  /// Menghapus filter dan kata cari sekaligus (tombol pada keadaan kosong).
  void resetSemua() {
    _kataCari = '';
    resetFilter();
  }

  // Saringan cepat dari tiga angka ringkasan kepala agenda.
  // Mengetuk angka yang sama sekali lagi mematikan saringannya.

  void saringCepatBaru() {
    _filterStatus = _filterStatus == 'Baru' ? null : 'Baru';
    notifyListeners();
  }

  void saringCepatSegera() {
    _filterSifat = _filterSifat == 'Segera' ? null : 'Segera';
    notifyListeners();
  }

  void saringCepatMenunggu() {
    _filterStatus = _filterStatus == 'Diproses' ? null : 'Diproses';
    notifyListeners();
  }
}
