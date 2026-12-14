import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/surat_model.dart';
import '../providers/surat_provider.dart';
import '../services/unduh_surat_service.dart';
import '../theme/app_theme.dart';
import '../widgets/surat_card.dart';
import 'lihat_lampiran_page.dart';
import 'tambah_surat_page.dart';

/// Halaman detail satu surat: data lengkap, lampiran, alur disposisi,
/// dan tombol unduh PDF/PNG.
///
/// Surat lokal bisa diubah statusnya dan diedit dari halaman ini.
/// Surat pusat hanya bisa dibaca: tampil keterangan
/// "Arsip pusat, tidak bisa diubah".
class DetailSuratPage extends StatefulWidget {
  final Surat surat;

  const DetailSuratPage({super.key, required this.surat});

  @override
  State<DetailSuratPage> createState() => _DetailSuratPageState();
}

class _DetailSuratPageState extends State<DetailSuratPage> {
  final _unduhService = UnduhSuratService();
  bool _alurTerbuka = true;
  String? _sedangUnduh;

  Widget _baris(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(isi)),
        ],
      ),
    );
  }

  Future<void> _pilihStatus(Surat surat) async {
    final dipilih = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Ubah status surat',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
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
    if (dipilih == null || !mounted) return;
    await context.read<SuratProvider>().ubahStatusSuratLokal(
      surat.id,
      dipilih,
    );
  }

  void _bukaLampiran(Surat surat) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LihatLampiranPage(surat: surat)),
    );
  }

  Widget _bingkaiLampiran({
    required Surat surat,
    required Widget isi,
    required String petunjuk,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _bukaLampiran(surat),
            child: isi,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.zoom_in, size: 16),
            const SizedBox(width: 6),
            Expanded(child: Text(petunjuk)),
          ],
        ),
      ],
    );
  }

  Widget _lampiran(Surat surat) {
    if (surat.lampiranTipe == 'pdf') {
      return _bingkaiLampiran(
        surat: surat,
        petunjuk: 'Ketuk pratinjau untuk membuka PDF penuh.',
        isi: _PratinjauPdf(surat: surat, service: _unduhService),
      );
    }
    if (surat.lokal) {
      final berkas = File(surat.lampiranUrl);
      if (!berkas.existsSync()) {
        return const Text('File lampiran tidak ditemukan di HP ini.');
      }
      return _bingkaiLampiran(
        surat: surat,
        petunjuk: 'Ketuk gambar, lalu cubit untuk memperbesar.',
        isi: Image.file(berkas, fit: BoxFit.cover),
      );
    }
    if (surat.lampiranUrl.isEmpty) {
      return const Text('Surat ini tidak memiliki lampiran gambar.');
    }
    return _bingkaiLampiran(
      surat: surat,
      petunjuk: 'Ketuk gambar, lalu cubit untuk memperbesar.',
      isi: Image.network(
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

  Widget _alurDisposisi(Surat surat) {
    final posisi = daftarStatus.indexOf(surat.status);
    final tema = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => setState(() => _alurTerbuka = !_alurTerbuka),
              borderRadius: BorderRadius.circular(8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Alur Disposisi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _alurTerbuka ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              sizeCurve: Curves.easeInOut,
              firstCurve: Curves.easeOut,
              secondCurve: Curves.easeIn,
              crossFadeState: _alurTerbuka
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < daftarStatus.length; i++) ...[
                          if (i > 0)
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                height: 3,
                                color: i <= posisi
                                    ? EsuratColors.primary
                                    : tema.colorScheme.outline,
                              ),
                            ),
                          Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i <= posisi
                                      ? EsuratColors.primary
                                      : tema.colorScheme.surfaceContainerHighest,
                                  border: Border.all(
                                    color: i <= posisi
                                        ? EsuratColors.primary
                                        : tema.colorScheme.outline,
                                  ),
                                ),
                                child: Icon(
                                  i < posisi
                                      ? Icons.check
                                      : i == posisi
                                      ? Icons.flag
                                      : Icons.circle_outlined,
                                  size: 18,
                                  color: i <= posisi
                                      ? Colors.white
                                      : tema.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                daftarStatus[i],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: i == posisi
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    _baris('Disposisi ke', surat.disposisi),
                    _baris('Sifat', surat.sifat),
                    _baris('Kategori', surat.kategori),
                  ],
                ),
              ),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${surat.status} • Disposisi ke ${surat.disposisi}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _unduh(Surat surat, String format) async {
    if (_sedangUnduh != null) return;
    setState(() => _sedangUnduh = format);
    try {
      final hasil = format == 'pdf'
          ? await _unduhService.buatPdf(surat)
          : await _unduhService.buatPng(surat);
      final tujuan = await _unduhService.simpan(hasil);
      if (!mounted) return;
      final pesan = tujuan == null
          ? 'Penyimpanan dibatalkan.'
          : hasil.hanyaHalamanPertama
          ? '${hasil.namaFile} tersimpan. PNG hanya memuat halaman pertama PDF.'
          : '${hasil.namaFile} tersimpan.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(pesan)));
    } on FormatException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File gagal dibuat. Coba lagi sebentar lagi.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _sedangUnduh = null);
    }
  }

  Widget _tombolUnduh(Surat surat) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _sedangUnduh == null
                ? () => _unduh(surat, 'pdf')
                : null,
            icon: _sedangUnduh == 'pdf'
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.picture_as_pdf),
            label: const Text('Unduh PDF'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _sedangUnduh == null
                ? () => _unduh(surat, 'png')
                : null,
            icon: _sedangUnduh == 'png'
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.image_outlined),
            label: const Text('Unduh PNG'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil versi terbaru surat ini dari provider, supaya perubahan
    // status/edit langsung terlihat tanpa membuka ulang halaman.
    final suratTampil =
        context.watch<SuratProvider>().suratById(widget.surat.id) ??
        widget.surat;
    final tanggalTampil = DateFormat(
      'EEEE, d MMMM yyyy',
      'id_ID',
    ).format(suratTampil.tanggalDate);
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Surat')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Hero(
                tag: 'avatar-surat-${suratTampil.id}',
                child: AvatarSurat(surat: suratTampil, radius: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suratTampil.perihal,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      suratTampil.nomorSurat,
                      style: kNomorStyle.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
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
          _alurDisposisi(suratTampil),
          const SizedBox(height: 20),
          const Text(
            'Lampiran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _lampiran(suratTampil),
          const SizedBox(height: 20),
          _tombolUnduh(suratTampil),
          const SizedBox(height: 14),
          if (suratTampil.lokal) ...[
            FilledButton.icon(
              onPressed: () => _pilihStatus(suratTampil),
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

/// Pratinjau halaman pertama PDF. Hasil gambarnya disimpan di state
/// supaya tidak dibuat ulang setiap halaman Detail digambar ulang.
class _PratinjauPdf extends StatefulWidget {
  final Surat surat;
  final UnduhSuratService service;

  const _PratinjauPdf({required this.surat, required this.service});

  @override
  State<_PratinjauPdf> createState() => _PratinjauPdfState();
}

class _PratinjauPdfState extends State<_PratinjauPdf> {
  late Future<Uint8List> _gambar;

  @override
  void initState() {
    super.initState();
    _gambar = widget.service.pratinjauPdf(widget.surat);
  }

  @override
  void didUpdateWidget(covariant _PratinjauPdf oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surat.lampiranUrl != widget.surat.lampiranUrl) {
      _gambar = widget.service.pratinjauPdf(widget.surat);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _gambar,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(36),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          final pesan = snapshot.error is FormatException
              ? (snapshot.error! as FormatException).message
              : 'Pratinjau PDF gagal dibuat.';
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.picture_as_pdf,
                  size: 40,
                  color: EsuratColors.error,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(pesan)),
              ],
            ),
          );
        }
        return Stack(
          children: [
            Image.memory(snapshot.data!, fit: BoxFit.cover),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: EsuratColors.error,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'PDF',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
