import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/surat_model.dart';
import '../providers/surat_provider.dart';
import '../theme/app_theme.dart';

/// Formulir Tambah / Edit Surat, berlangkah 1–3 sesuai desain final:
/// 1 Data Surat, 2 Lampiran, 3 Ringkasan.
///
/// Halaman yang sama dipakai untuk surat baru dan untuk mengubah
/// surat lokal. Bila [suratAwal] diisi, halaman bekerja dalam mode
/// edit: isian terisi data surat itu dan lampiran lama tetap dipakai
/// bila pegawai tidak memilih file baru.
class TambahSuratPage extends StatefulWidget {
  final Surat? suratAwal;

  const TambahSuratPage({super.key, this.suratAwal});

  @override
  State<TambahSuratPage> createState() => _TambahSuratPageState();
}

class _TambahSuratPageState extends State<TambahSuratPage> {
  static const int _maksLampiranByte = 10 * 1024 * 1024; // 10 MB

  final _kontrolNomor = TextEditingController();
  final _kontrolPerihal = TextEditingController();

  int _langkah = 0;
  String? _pengirim;
  String? _penerima;
  String? _kategori;
  String? _disposisi;
  String _sifat = 'Biasa';
  DateTime _tanggal = DateTime.now();

  File? _berkasLampiran;
  String _lampiranTipe = 'gambar';
  String _lampiranNama = '';
  bool _menyimpan = false;

  // Pesan galat per isian, diisi saat tombol Lanjut/Simpan ditekan.
  final Map<String, String> _galat = {};

  bool get _modeEdit => widget.suratAwal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.suratAwal;
    if (awal != null) {
      _kontrolNomor.text = awal.nomorSurat;
      _kontrolPerihal.text = awal.perihal;
      _pengirim = awal.pengirim;
      _penerima = awal.penerima;
      _kategori = awal.kategori;
      _disposisi = awal.disposisi;
      _sifat = awal.sifat;
      _tanggal = awal.tanggalDate;
      _lampiranTipe = awal.lampiranTipe;
      _lampiranNama = awal.lampiranNama;
    }
  }

  @override
  void dispose() {
    _kontrolNomor.dispose();
    _kontrolPerihal.dispose();
    super.dispose();
  }

  String get _kopOtomatis =>
      _pengirim == null ? '' : '$_pengirim Provinsi Sumatera Barat';

  String get _tanggalSimpan => DateFormat('yyyy-MM-dd').format(_tanggal);

  // ---------- Pemeriksaan isian ----------

  bool _periksaLangkah1() {
    _galat.clear();
    final provider = context.read<SuratProvider>();
    final nomor = _kontrolNomor.text.trim();
    if (nomor.isEmpty) {
      _galat['nomor'] = 'Nomor surat wajib diisi.';
    } else if (provider.nomorSudahDipakai(nomor,
        kecualiId: widget.suratAwal?.id)) {
      _galat['nomor'] = 'Nomor surat ini sudah dipakai.';
    }
    if (_pengirim == null) {
      _galat['pengirim'] = 'Pilih instansi pengirim.';
    }
    if (_penerima == null) {
      _galat['penerima'] = 'Pilih instansi penerima.';
    } else if (_penerima == _pengirim) {
      _galat['penerima'] = 'Penerima tidak boleh sama dengan pengirim.';
    }
    if (_kontrolPerihal.text.trim().length < 10) {
      _galat['perihal'] = 'Perihal minimal 10 huruf.';
    }
    final hariIni = DateTime.now();
    final batas = DateTime(hariIni.year, hariIni.month, hariIni.day);
    // _tanggal awal berisi jam saat formulir dibuka, jadi yang
    // dibandingkan tanggalnya saja. Tanpa ini, tanggal hari ini
    // terbaca "di masa depan" hanya karena jamnya lewat tengah malam.
    final tanggalDipilih =
        DateTime(_tanggal.year, _tanggal.month, _tanggal.day);
    if (tanggalDipilih.isAfter(batas)) {
      _galat['tanggal'] = 'Tanggal tidak boleh di masa depan.';
    }
    if (_kategori == null) {
      _galat['kategori'] = 'Pilih kategori surat.';
    }
    if (_disposisi == null) {
      _galat['disposisi'] = 'Pilih tujuan disposisi.';
    }
    setState(() {});
    return _galat.isEmpty;
  }

  bool _periksaLangkah2() {
    final adaLampiran =
        _berkasLampiran != null || widget.suratAwal?.lampiranUrl.isNotEmpty == true;
    if (!adaLampiran) {
      _tampilPesan('Lampiran wajib dipilih. Foto suratnya atau pilih file.');
      return false;
    }
    return true;
  }

  void _tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  // ---------- Memilih lampiran ----------

  Future<void> _fotoKamera() async {
    final hasil =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (hasil == null) return;
    _terimaBerkas(File(hasil.path), 'gambar', hasil.name);
  }

  Future<void> _pilihGambar() async {
    final hasil =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (hasil == null) return;
    final nama = hasil.name.toLowerCase();
    if (!nama.endsWith('.png') &&
        !nama.endsWith('.jpg') &&
        !nama.endsWith('.jpeg')) {
      _tampilPesan('Gambar harus berformat PNG atau JPG.');
      return;
    }
    _terimaBerkas(File(hasil.path), 'gambar', hasil.name);
  }

  Future<void> _pilihPdf() async {
    final berkas = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (berkas == null) return;
    if (berkas.path == null) {
      _tampilPesan('File PDF tidak bisa dibaca. Coba file lain.');
      return;
    }
    _terimaBerkas(File(berkas.path!), 'pdf', berkas.name);
  }

  void _terimaBerkas(File berkas, String tipe, String nama) {
    final ukuran = berkas.lengthSync();
    if (ukuran > _maksLampiranByte) {
      _tampilPesan('Lampiran terlalu besar. Maksimal 10 MB.');
      return;
    }
    setState(() {
      _berkasLampiran = berkas;
      _lampiranTipe = tipe;
      _lampiranNama = nama;
    });
  }

  String _teksUkuran(int byte) {
    if (byte < 1024 * 1024) return '${(byte / 1024).toStringAsFixed(0)} KB';
    return '${(byte / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // ---------- Simpan ----------

  Future<void> _simpan() async {
    if (!_periksaLangkah1()) {
      setState(() => _langkah = 0);
      return;
    }
    if (!_periksaLangkah2()) {
      setState(() => _langkah = 1);
      return;
    }
    setState(() => _menyimpan = true);
    final provider = context.read<SuratProvider>();
    final awal = widget.suratAwal;
    final surat = Surat(
      id: awal?.id ?? 'LOC-${DateTime.now().millisecondsSinceEpoch}',
      nomorSurat: _kontrolNomor.text.trim(),
      tanggal: _tanggalSimpan,
      pengirim: _pengirim!,
      penerima: _penerima!,
      perihal: _kontrolPerihal.text.trim(),
      kategori: _kategori!,
      sifat: _sifat,
      status: awal?.status ?? 'Baru',
      disposisi: _disposisi!,
      kopSurat: _kopOtomatis,
      lampiranUrl: awal?.lampiranUrl ?? '',
      lampiranTipe: _lampiranTipe,
      sumber: 'Lokal',
      lampiranNama: _lampiranNama,
    );
    try {
      if (_modeEdit) {
        await provider.ubahSurat(surat, berkasBaru: _berkasLampiran);
      } else {
        await provider.tambahSurat(surat, _berkasLampiran!);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _langkah = 0;
        _galat['nomor'] = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      _tampilPesan('Surat gagal disimpan. Coba lagi.');
    }
  }

  // ---------- Tampilan ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeEdit ? 'Edit Surat' : 'Tambah Surat'),
      ),
      body: Column(
        children: [
          _PenandaLangkah(langkahAktif: _langkah),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: switch (_langkah) {
                0 => _isiLangkah1(),
                1 => _isiLangkah2(),
                _ => _isiLangkah3(),
              },
            ),
          ),
          _barisTombol(),
        ],
      ),
    );
  }

  Widget _barisTombol() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            if (_langkah > 0)
              OutlinedButton(
                onPressed: _menyimpan
                    ? null
                    : () => setState(() => _langkah--),
                child: const Text('Kembali'),
              ),
            const Spacer(),
            if (_langkah < 2)
              FilledButton(
                onPressed: () {
                  final lanjut =
                      _langkah == 0 ? _periksaLangkah1() : _periksaLangkah2();
                  if (lanjut) setState(() => _langkah++);
                },
                child: const Text('Lanjut'),
              )
            else
              FilledButton.icon(
                onPressed: _menyimpan ? null : _simpan,
                icon: _menyimpan
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_modeEdit ? 'Simpan Perubahan' : 'Simpan Surat'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _isiLangkah1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _kontrolNomor,
          decoration: InputDecoration(
            labelText: 'Nomor surat',
            hintText: 'Contoh: 800/412/BKD/2026',
            errorText: _galat['nomor'],
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _pengirim,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Pengirim',
            errorText: _galat['pengirim'],
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final nama in daftarInstansi)
              DropdownMenuItem(value: nama, child: Text(nama)),
          ],
          onChanged: (nilai) => setState(() => _pengirim = nilai),
        ),
        if (_kopOtomatis.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Kop surat: $_kopOtomatis',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _penerima,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Penerima',
            errorText: _galat['penerima'],
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final nama in daftarInstansi)
              DropdownMenuItem(value: nama, child: Text(nama)),
          ],
          onChanged: (nilai) => setState(() => _penerima = nilai),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _kontrolPerihal,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'Perihal',
            hintText: 'Ringkasan isi surat, minimal 10 huruf',
            errorText: _galat['perihal'],
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _pilihTanggal,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Tanggal surat',
              errorText: _galat['tanggal'],
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.calendar_month_outlined),
            ),
            child: Text(
              DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_tanggal),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Sifat surat',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final sifat in daftarSifat)
              ChoiceChip(
                label: Text(sifat),
                selected: _sifat == sifat,
                onSelected: (_) => setState(() => _sifat = sifat),
              ),
          ],
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<String>(
          initialValue: _kategori,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Kategori',
            errorText: _galat['kategori'],
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final nama in daftarKategori)
              DropdownMenuItem(value: nama, child: Text(nama)),
          ],
          onChanged: (nilai) => setState(() => _kategori = nilai),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _disposisi,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Disposisi ke',
            errorText: _galat['disposisi'],
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final nama in daftarDisposisi)
              DropdownMenuItem(value: nama, child: Text(nama)),
          ],
          onChanged: (nilai) => setState(() => _disposisi = nilai),
        ),
      ],
    );
  }

  Future<void> _pilihTanggal() async {
    final hariIni = DateTime.now();
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal.isAfter(hariIni) ? hariIni : _tanggal,
      firstDate: DateTime(2020),
      lastDate: hariIni,
      helpText: 'Pilih tanggal surat',
    );
    if (dipilih != null) {
      setState(() => _tanggal = dipilih);
    }
  }

  Widget _isiLangkah2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lampirkan foto atau file suratnya. Ukuran maksimal 10 MB.',
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _fotoKamera,
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Foto dengan Kamera'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pilihGambar,
            icon: const Icon(Icons.image_outlined),
            label: const Text('Pilih Gambar PNG/JPG'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pilihPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Pilih File PDF'),
          ),
        ),
        const SizedBox(height: 20),
        _pratinjauLampiran(),
      ],
    );
  }

  Widget _pratinjauLampiran() {
    final berkas = _berkasLampiran;
    if (berkas != null) {
      if (_lampiranTipe == 'pdf') {
        return _kartuPdf(_lampiranNama, berkas.lengthSync());
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              berkas,
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_lampiranNama · ${_teksUkuran(berkas.lengthSync())}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      );
    }
    final awal = widget.suratAwal;
    if (awal != null && awal.lampiranUrl.isNotEmpty) {
      if (awal.lampiranTipe == 'pdf') {
        return _kartuPdf(
          awal.lampiranNama.isEmpty ? 'Lampiran PDF tersimpan' : awal.lampiranNama,
          null,
        );
      }
      final berkasLama = File(awal.lampiranUrl);
      if (berkasLama.existsSync()) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                berkasLama,
                height: 240,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lampiran lama tetap dipakai bila tidak diganti.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      }
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'Belum ada lampiran dipilih.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _kartuPdf(String nama, int? ukuran) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf, size: 40, color: EsuratColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  ukuran == null
                      ? 'PDF siap dilampirkan. Isi PDF dibuka pada tahap pratinjau.'
                      : 'PDF · ${_teksUkuran(ukuran)} · siap dilampirkan',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _isiLangkah3() {
    final tanggalTampil =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_tanggal);
    final namaLampiran = _berkasLampiran != null
        ? _lampiranNama
        : (widget.suratAwal?.lampiranNama ?? _lampiranNama);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Periksa lagi sebelum disimpan. Surat ini tersimpan di HP ini '
          'dan tetap ada walaupun aplikasi ditutup.',
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _kopOtomatis,
                textAlign: TextAlign.center,
                style: kKopStyle,
              ),
              const SizedBox(height: 8),
              const Divider(color: EsuratColors.gold, thickness: 2),
              const SizedBox(height: 12),
              _barisRingkas('Nomor', _kontrolNomor.text.trim()),
              _barisRingkas('Tanggal', tanggalTampil),
              _barisRingkas('Pengirim', _pengirim ?? '-'),
              _barisRingkas('Penerima', _penerima ?? '-'),
              _barisRingkas('Perihal', _kontrolPerihal.text.trim()),
              _barisRingkas('Kategori', _kategori ?? '-'),
              _barisRingkas('Sifat', _sifat),
              _barisRingkas('Disposisi', _disposisi ?? '-'),
              _barisRingkas(
                'Status',
                _modeEdit ? widget.suratAwal!.status : 'Baru',
              ),
              _barisRingkas(
                'Lampiran',
                namaLampiran.isEmpty
                    ? (_lampiranTipe == 'pdf' ? 'File PDF' : 'Gambar')
                    : namaLampiran,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barisRingkas(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(isi)),
        ],
      ),
    );
  }
}

/// Penanda langkah 1–3 di atas formulir (desain final).
class _PenandaLangkah extends StatelessWidget {
  final int langkahAktif;

  const _PenandaLangkah({required this.langkahAktif});

  static const _label = ['Data Surat', 'Lampiran', 'Ringkasan'];

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          for (var i = 0; i < _label.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  color: i <= langkahAktif ? warna.primary : warna.outlineVariant,
                ),
              ),
            Column(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      i <= langkahAktif ? warna.primary : warna.surfaceContainerHighest,
                  child: Icon(
                    i < langkahAktif ? Icons.check : Icons.circle,
                    size: i < langkahAktif ? 18 : 10,
                    color: i <= langkahAktif ? warna.onPrimary : warna.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _label[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        i == langkahAktif ? FontWeight.w700 : FontWeight.w500,
                    color: i == langkahAktif ? warna.primary : warna.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
