import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mengatur mode terang/gelap dan menyimpannya di HP.
///
/// Pilihan disimpan dengan shared_preferences, jadi setelah aplikasi
/// ditutup dan dibuka lagi, tampilan tetap mengikuti pilihan terakhir
/// pengguna. Ini bukti penyimpanan lokal ringan untuk pengaturan,
/// berbeda dari SQLite yang menyimpan surat lokal.
class TemaProvider extends ChangeNotifier {
  TemaProvider({bool modeGelapAwal = false}) : _modeGelap = modeGelapAwal {
    _muatPilihan();
  }

  static const String kunciModeGelap = 'mode_gelap';

  bool _modeGelap;
  bool get modeGelap => _modeGelap;

  Future<void> _muatPilihan() async {
    final prefs = await SharedPreferences.getInstance();
    final tersimpan = prefs.getBool(kunciModeGelap) ?? false;
    if (tersimpan == _modeGelap) return;
    _modeGelap = tersimpan;
    notifyListeners();
  }

  Future<void> ubahModeGelap(bool aktif) async {
    if (_modeGelap == aktif) return;
    _modeGelap = aktif;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kunciModeGelap, aktif);
  }
}
