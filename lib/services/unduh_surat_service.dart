import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/surat_model.dart';

/// Hasil file yang siap disimpan lewat dialog simpan Android.
class HasilUnduhan {
  final Uint8List bytes;
  final String namaFile;

  /// True khusus PNG dari PDF asli yang halamannya lebih dari satu:
  /// PNG hanya memuat halaman pertama.
  final bool hanyaHalamanPertama;

  const HasilUnduhan({
    required this.bytes,
    required this.namaFile,
    this.hanyaHalamanPertama = false,
  });
}

/// Membuat file unduhan surat.
///
/// Aturannya mengikuti rancangan eSurat:
/// - Lampiran gambar dibuat menjadi satu lembar A4 berkop. PDF dan PNG
///   berasal dari lembar yang sama, jadi isinya tidak berbeda.
/// - Lampiran PDF asli diunduh apa adanya sebagai PDF. PNG-nya adalah
///   gambar halaman pertama PDF asli itu.
class UnduhSuratService {
  final http.Client _client;

  UnduhSuratService({http.Client? client}) : _client = client ?? http.Client();

  /// Nama file dari nomor surat, contoh `800/412/BKD/2026` menjadi
  /// `800-412-BKD-2026.pdf`.
  String namaFile(Surat surat, String ekstensi) {
    final bersih = surat.nomorSurat
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final dasar = bersih.isEmpty ? 'surat-${surat.id}' : bersih;
    return '$dasar.$ekstensi';
  }

  Future<HasilUnduhan> buatPdf(Surat surat, {DateTime? sekarang}) async {
    final bytes = await _bytesPdf(surat, sekarang: sekarang);
    return HasilUnduhan(bytes: bytes, namaFile: namaFile(surat, 'pdf'));
  }

  Future<HasilUnduhan> buatPng(Surat surat, {DateTime? sekarang}) async {
    final pdf = await _bytesPdf(surat, sekarang: sekarang);

    // Ambil halaman pertama saja. Jangan meminta halaman kedua dalam
    // panggilan yang sama: PDF template hanya satu halaman, dan
    // permintaan halaman yang tidak ada membuat pembuatan PNG gagal.
    final halamanPertama = await Printing.raster(
      pdf,
      pages: const [0],
      dpi: 180,
    ).first;

    // Khusus PDF asli, cek halaman kedua secara terpisah untuk tahu
    // apakah pengguna perlu diberi tahu bahwa PNG hanya halaman pertama.
    var adaHalamanKedua = false;
    if (surat.lampiranTipe == 'pdf') {
      try {
        await Printing.raster(pdf, pages: const [1], dpi: 72).first;
        adaHalamanKedua = true;
      } catch (_) {
        adaHalamanKedua = false;
      }
    }

    return HasilUnduhan(
      bytes: await halamanPertama.toPng(),
      namaFile: namaFile(surat, 'png'),
      hanyaHalamanPertama: adaHalamanKedua,
    );
  }

  /// Gambar halaman pertama lampiran PDF untuk pratinjau di Detail.
  Future<Uint8List> pratinjauPdf(Surat surat) async {
    final pdf = await _bytesPdfAsli(surat);
    final halaman = await Printing.raster(
      pdf,
      pages: const [0],
      dpi: 140,
    ).first;
    return halaman.toPng();
  }

  /// Isi PDF asli lampiran, dipakai pratinjau dan halaman Lihat PDF.
  Future<Uint8List> bytesPdfAsli(Surat surat) => _bytesPdfAsli(surat);

  /// Membuka dialog simpan bawaan Android. Pengguna sendiri yang
  /// memilih foldernya, misalnya Downloads. Null berarti dibatalkan.
  Future<Uri?> simpan(HasilUnduhan hasil) {
    return FilePicker.saveFile(
      dialogTitle: 'Simpan file surat',
      fileName: hasil.namaFile,
      bytes: hasil.bytes,
    );
  }

  Future<Uint8List> _bytesPdf(Surat surat, {DateTime? sekarang}) async {
    if (surat.lampiranTipe == 'pdf') return _bytesPdfAsli(surat);
    return _buatTemplateA4(surat, sekarang: sekarang);
  }

  Future<Uint8List> _bytesLampiran(Surat surat) async {
    if (surat.lampiranUrl.isEmpty) {
      throw const FormatException('Surat ini tidak memiliki lampiran.');
    }
    if (surat.lokal) {
      final berkas = File(surat.lampiranUrl);
      if (!await berkas.exists()) {
        throw const FormatException(
          'File lampiran tidak ditemukan di HP ini.',
        );
      }
      return berkas.readAsBytes();
    }
    try {
      final respons = await _client
          .get(Uri.parse(surat.lampiranUrl))
          .timeout(const Duration(seconds: 20));
      if (respons.statusCode != 200) {
        throw const FormatException(
          'Lampiran gagal diambil. Coba lagi saat internet menyala.',
        );
      }
      return respons.bodyBytes;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException(
        'Lampiran gagal diambil. Coba lagi saat internet menyala.',
      );
    }
  }

  Future<Uint8List> _bytesPdfAsli(Surat surat) async {
    final bytes = await _bytesLampiran(surat);
    if (bytes.length < 4 || String.fromCharCodes(bytes.take(4)) != '%PDF') {
      throw const FormatException('Lampiran ini bukan file PDF yang valid.');
    }
    return bytes;
  }

  Future<Uint8List> _buatTemplateA4(
    Surat surat, {
    DateTime? sekarang,
  }) async {
    Uint8List? gambar;
    if (surat.lampiranUrl.isNotEmpty) {
      gambar = await _bytesLampiran(surat);
    }
    final tanggalSurat =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(surat.tanggalDate);
    final tanggalUnduh = DateFormat(
      'd MMMM yyyy',
      'id_ID',
    ).format(sekarang ?? DateTime.now());

    pw.Widget baris(String label, String isi) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 3),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: 105,
              child: pw.Text(
                label,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Expanded(child: pw.Text(isi)),
          ],
        ),
      );
    }

    final dokumen = pw.Document(
      title: surat.perihal,
      author: 'eSurat 3003',
    );
    dokumen.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(42, 38, 42, 36),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                surat.kopSurat,
                textAlign: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#0C5B4C'),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Divider(color: PdfColor.fromHex('#C9A227'), thickness: 2),
              pw.SizedBox(height: 10),
              baris('Nomor', surat.nomorSurat),
              baris('Tanggal', tanggalSurat),
              baris('Pengirim', surat.pengirim),
              baris('Penerima', surat.penerima),
              baris('Perihal', surat.perihal),
              baris('Kategori', surat.kategori),
              baris('Sifat', surat.sifat),
              baris('Status', surat.status),
              baris('Disposisi', surat.disposisi),
              pw.SizedBox(height: 14),
              if (gambar != null)
                pw.Container(
                  height: 330,
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(
                      color: PdfColor.fromHex('#E4DFD2'),
                    ),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Image(
                    pw.MemoryImage(gambar),
                    fit: pw.BoxFit.contain,
                  ),
                )
              else
                pw.Text('Surat ini tidak memiliki lampiran gambar.'),
              pw.Spacer(),
              pw.Divider(color: PdfColor.fromHex('#E4DFD2')),
              pw.Text(
                'Diambil dari eSurat pada $tanggalUnduh',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromHex('#5F6B64'),
                ),
              ),
            ],
          );
        },
      ),
    );
    return dokumen.save();
  }
}