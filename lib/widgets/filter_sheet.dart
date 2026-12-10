import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/surat_provider.dart';

/// Membuka lembar filter dari bawah layar.
///
/// Enam kelompok pilihan: sumber, pengirim, penerima, kategori,
/// status, dan sifat. Pilihan baru berlaku setelah tombol Terapkan
/// ditekan, jadi pegawai bisa membatalkan dengan menutup lembarnya.
Future<void> tampilkanFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _FilterSheet(),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _sumber;
  String? _pengirim;
  String? _penerima;
  String? _kategori;
  String? _status;
  String? _sifat;

  @override
  void initState() {
    super.initState();
    final provider = context.read<SuratProvider>();
    _sumber = provider.filterSumber;
    _pengirim = provider.filterPengirim;
    _penerima = provider.filterPenerima;
    _kategori = provider.filterKategori;
    _status = provider.filterStatus;
    _sifat = provider.filterSifat;
  }

  void _reset() {
    setState(() {
      _sumber = 'Semua';
      _pengirim = null;
      _penerima = null;
      _kategori = null;
      _status = null;
      _sifat = null;
    });
  }

  void _terapkan() {
    context.read<SuratProvider>().aturFilter(
          sumber: _sumber,
          pengirim: _pengirim,
          penerima: _penerima,
          kategori: _kategori,
          status: _status,
          sifat: _sifat,
        );
    Navigator.pop(context);
  }

  Widget _judulKelompok(String teks) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        teks,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _chipPilihan({
    required String label,
    required bool terpilih,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: terpilih,
      onSelected: (_) => onTap(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Saring surat',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              _judulKelompok('Sumber surat'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in daftarSumber)
                    _chipPilihan(
                      label: s == 'Pusat'
                          ? 'Surat Pusat'
                          : s == 'Saya'
                              ? 'Surat Saya'
                              : 'Semua',
                      terpilih: _sumber == s,
                      onTap: () => setState(() => _sumber = s),
                    ),
                ],
              ),
              _judulKelompok('Pengirim'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipPilihan(
                    label: 'Semua',
                    terpilih: _pengirim == null,
                    onTap: () => setState(() => _pengirim = null),
                  ),
                  for (final i in daftarInstansi)
                    _chipPilihan(
                      label: singkatInstansi(i),
                      terpilih: _pengirim == i,
                      onTap: () => setState(() => _pengirim = i),
                    ),
                ],
              ),
              _judulKelompok('Penerima'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipPilihan(
                    label: 'Semua',
                    terpilih: _penerima == null,
                    onTap: () => setState(() => _penerima = null),
                  ),
                  for (final i in daftarInstansi)
                    _chipPilihan(
                      label: singkatInstansi(i),
                      terpilih: _penerima == i,
                      onTap: () => setState(() => _penerima = i),
                    ),
                ],
              ),
              _judulKelompok('Kategori'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipPilihan(
                    label: 'Semua',
                    terpilih: _kategori == null,
                    onTap: () => setState(() => _kategori = null),
                  ),
                  for (final k in daftarKategori)
                    _chipPilihan(
                      label: k,
                      terpilih: _kategori == k,
                      onTap: () => setState(() => _kategori = k),
                    ),
                ],
              ),
              _judulKelompok('Status'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipPilihan(
                    label: 'Semua',
                    terpilih: _status == null,
                    onTap: () => setState(() => _status = null),
                  ),
                  for (final s in daftarStatus)
                    _chipPilihan(
                      label: s,
                      terpilih: _status == s,
                      onTap: () => setState(() => _status = s),
                    ),
                ],
              ),
              _judulKelompok('Sifat'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipPilihan(
                    label: 'Semua',
                    terpilih: _sifat == null,
                    onTap: () => setState(() => _sifat = null),
                  ),
                  for (final s in daftarSifat)
                    _chipPilihan(
                      label: s,
                      terpilih: _sifat == s,
                      onTap: () => setState(() => _sifat = s),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _terapkan,
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
