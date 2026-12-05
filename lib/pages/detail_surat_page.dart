import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/surat_model.dart';

/// Halaman detail satu surat: isi surat dan lampirannya.
class DetailSuratPage extends StatelessWidget {
  final Surat surat;

  const DetailSuratPage({super.key, required this.surat});

  Widget _baris(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(isi)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanggalTampil =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(surat.tanggalDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Surat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            surat.kopSurat,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 32),
          _baris('Nomor', surat.nomorSurat),
          _baris('Tanggal', tanggalTampil),
          _baris('Pengirim', surat.pengirim),
          _baris('Penerima', surat.penerima),
          _baris('Perihal', surat.perihal),
          _baris('Kategori', surat.kategori),
          _baris('Sifat', surat.sifat),
          _baris('Status', surat.status),
          _baris('Disposisi', surat.disposisi),
          _baris('Sumber', surat.sumber == 'API' ? 'Arsip pusat' : 'Lokal'),
          const SizedBox(height: 16),
          const Text('Lampiran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (surat.lampiranTipe == 'gambar' && surat.lampiranUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                surat.lampiranUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Lampiran gagal dimuat.'),
                ),
              ),
            )
          else
            const Text('Lampiran PDF dibuka pada tahap unduh/pratinjau.'),
        ],
      ),
    );
  }
}
