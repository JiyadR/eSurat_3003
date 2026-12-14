import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../models/surat_model.dart';
import '../services/unduh_surat_service.dart';

/// Halaman lampiran layar penuh.
///
/// Gambar bisa dicubit untuk memperbesar dan digeser. PDF dibuka penuh
/// semua halamannya; pengguna bisa menggulir dan memperbesar halaman.
class LihatLampiranPage extends StatefulWidget {
  final Surat surat;

  const LihatLampiranPage({super.key, required this.surat});

  @override
  State<LihatLampiranPage> createState() => _LihatLampiranPageState();
}

class _LihatLampiranPageState extends State<LihatLampiranPage> {
  final _unduhService = UnduhSuratService();
  Future<Uint8List>? _bytesPdf;

  @override
  void initState() {
    super.initState();
    if (widget.surat.lampiranTipe == 'pdf') {
      _bytesPdf = _unduhService.bytesPdfAsli(widget.surat);
    }
  }

  Widget _gambar() {
    final surat = widget.surat;
    final Widget gambar;
    if (surat.lokal) {
      final berkas = File(surat.lampiranUrl);
      if (!berkas.existsSync()) {
        return const Center(child: Text('File lampiran tidak ditemukan.'));
      }
      gambar = Image.file(berkas, fit: BoxFit.contain);
    } else {
      gambar = Image.network(
        surat.lampiranUrl,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) =>
            const Center(child: Text('Lampiran gagal dimuat.')),
      );
    }
    return InteractiveViewer(
      minScale: 1,
      maxScale: 5,
      child: Center(child: gambar),
    );
  }

  Widget _pdf() {
    return FutureBuilder<Uint8List>(
      future: _bytesPdf,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          final pesan = snapshot.error is FormatException
              ? (snapshot.error! as FormatException).message
              : 'PDF gagal dibuka.';
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(pesan, textAlign: TextAlign.center),
            ),
          );
        }
        final bytes = snapshot.data!;
        return PdfPreview(
          build: (_) async => bytes,
          initialPageFormat: PdfPageFormat.a4,
          canChangePageFormat: false,
          canChangeOrientation: false,
          canDebug: false,
          allowPrinting: false,
          allowSharing: false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pdf = widget.surat.lampiranTipe == 'pdf';
    return Scaffold(
      appBar: AppBar(title: Text(pdf ? 'Lihat PDF' : 'Lampiran Surat')),
      body: pdf ? _pdf() : _gambar(),
    );
  }
}
