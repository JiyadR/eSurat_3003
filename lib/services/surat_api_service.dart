import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/surat_model.dart';

/// Mengambil daftar surat pusat dari GitHub (file surat_masuk.json).
///
/// File di GitHub hanya bisa dibaca (GET), jadi aplikasi tidak bisa
/// mengubah arsip pusat. Surat tambahan pengguna disimpan lokal.
class SuratApiService {
  final http.Client _client;

  SuratApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Surat>> ambilSuratPusat() async {
    final respons = await _client
        .get(Uri.parse(urlApiSurat))
        .timeout(const Duration(seconds: 15));

    if (respons.statusCode != 200) {
      throw Exception(
          'Gagal mengambil data surat (kode ${respons.statusCode}).');
    }

    final data = jsonDecode(respons.body);
    if (data is! List) {
      throw Exception('Format data surat tidak dikenali.');
    }

    return data
        .map((e) => Surat.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
