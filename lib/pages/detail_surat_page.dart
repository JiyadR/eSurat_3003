import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/surat_model.dart';
import '../providers/surat_provider.dart';
import '../theme/app_theme.dart';
import 'tambah_surat_page.dart';

/// Halaman detail satu surat: isi surat dan lampirannya.
///
/// Surat lokal bisa diubah statusnya dan diedit dari halaman ini.
/// Surat pusat hanya bisa dibaca: tampil keterangan
/// "Arsip pusat, tidak bisa diubah".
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

  Future<void> _pilihStatus(BuildContext context, Surat surat) async {
    final dipilih = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('Ubah status surat',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              for (final status in daftarStatus)
                ListTile(
                  leading: Icon(
                    status == surat.status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(status),
                  onTap: () => Navigator.pop(context, status),
                ),
            ],
          ),
        );
      },
    );
    if (dipilih == null || !context.mounted) return;
    await context
        .read<SuratProvider>()
        .ubahStatusSuratLokal(surat.id, dipilih);
  }

  Widget _lampiran(BuildContext context, Surat surat) {
    if (surat.lampiranTipe == 'pdf') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.picture_as_pdf,
                size: 40, color: EsuratColors.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                surat.lampiranNama.isEmpty
                    ? 'Lampiran PDF. Isi PDF dibuka pada tahap pratinjau.'
                    : '${surat.lampiranNama}\nIsi PDF dibuka pada tahap pratinjau.',
              ),
            ),
          ],
        ),
      );
    }
    if (surat.lokal) {
      final berkas = File(surat.lampiranUrl);
      if (!berkas.existsSync()) {
        return const Text('File lampiran tidak ditemukan di HP ini.');
      }
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.file(berkas, fit: BoxFit.cover),
      );
    }
    if (surat.lampiranUrl.isEmpty) {
      return const Text('Surat ini tidak memiliki lampiran gambar.');
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        surat.lampiranUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Lampiran gagal dimuat.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil versi terbaru surat ini dari provider, supaya perubahan
    // status/edit langsung terlihat tanpa membuka ulang halaman.
    final suratTampil =
        context.watch<SuratProvider>().suratById(surat.id) ?? surat;
    final tanggalTampil = DateFormat('EEEE, d MMMM yyyy', 'id_ID')
        .format(suratTampil.tanggalDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Surat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            suratTampil.kopSurat,
            textAlign: TextAlign.center,
            style: kKopStyle,
          ),
          const SizedBox(height: 8),
          const Divider(color: EsuratColors.gold, thickness: 2, height: 24),
          _baris('Nomor', suratTampil.nomorSurat),
          _baris('Tanggal', tanggalTampil),
          _baris('Pengirim', suratTampil.pengirim),
          _baris('Penerima', suratTampil.penerima),
          _baris('Perihal', suratTampil.perihal),
          _baris('Kategori', suratTampil.kategori),
          _baris('Sifat', suratTampil.sifat),
          _baris('Status', suratTampil.status),
          _baris('Disposisi', suratTampil.disposisi),
          _baris(
            'Sumber',
            suratTampil.lokal ? 'Surat Saya (HP ini)' : 'Arsip pusat',
          ),
          const SizedBox(height: 16),
          const Text('Lampiran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _lampiran(context, suratTampil),
          const SizedBox(height: 24),
          if (suratTampil.lokal) ...[
            FilledButton.icon(
              onPressed: () => _pilihStatus(context, suratTampil),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Ubah Status'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TambahSuratPage(suratAwal: suratTampil),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Surat'),
            ),
          ] else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Arsip pusat, tidak bisa diubah dari aplikasi.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}
