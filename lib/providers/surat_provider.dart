import 'package:flutter/foundation.dart';

import '../models/surat_model.dart';
import '../services/surat_api_service.dart';

/// Mengatur daftar surat yang tampil di layar.
///
/// Layanan API diberikan lewat constructor (bukan dibuat di dalam),
/// supaya saat pengujian bisa diganti data pura-pura tanpa internet.
class SuratProvider extends ChangeNotifier {
  final SuratApiService _apiService;

  SuratProvider({required SuratApiService apiService})
      : _apiService = apiService;

  List<Surat> _semuaSurat = [];
  bool _sedangMemuat = false;
  String? _pesanError;
  String _kataCari = '';

  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;

  /// Daftar yang tampil: sudah disaring kata cari dan diurutkan
  /// tanggal terbaru lebih dulu.
  List<Surat> get daftarSurat {
    final kata = _kataCari.trim().toLowerCase();
    final hasil = _semuaSurat.where((s) {
      if (kata.isEmpty) return true;
      return s.nomorSurat.toLowerCase().contains(kata) ||
          s.perihal.toLowerCase().contains(kata) ||
          s.pengirim.toLowerCase().contains(kata) ||
          s.kopSurat.toLowerCase().contains(kata);
    }).toList();
    hasil.sort((a, b) => b.tanggalDate.compareTo(a.tanggalDate));
    return hasil;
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
}
