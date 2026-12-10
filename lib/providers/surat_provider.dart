import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/surat_model.dart';
import '../services/surat_api_service.dart';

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
/// Layanan API diberikan lewat constructor (bukan dibuat di dalam),
/// supaya saat pengujian bisa diganti data pura-pura tanpa internet.
///
/// Tahap 3 menambah: filter enam kelompok (sumber, pengirim, penerima,
/// kategori, status, sifat), angka ringkasan kepala agenda, dan
/// pengelompokan daftar per bulan.
class SuratProvider extends ChangeNotifier {
  final SuratApiService _apiService;

  SuratProvider({required SuratApiService apiService})
      : _apiService = apiService;

  List<Surat> _semuaSurat = [];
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
  int get jumlahBaru => _semuaSurat.where((s) => s.status == 'Baru').length;
  int get jumlahSegera =>
      _semuaSurat.where((s) => s.sifat == 'Segera').length;

  /// Surat berstatus Diproses: sudah diterima, masih menunggu disposisi
  /// selesai.
  int get jumlahMenunggu =>
      _semuaSurat.where((s) => s.status == 'Diproses').length;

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

  Future<void> muatSurat() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();
    try {
      _semuaSurat = await _apiService.ambilSuratPusat();
    } catch (e) {
      _pesanError =
          'Data surat gagal dimuat. Periksa koneksi internet, lalu coba lagi.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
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
