import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/surat_model.dart';
import '../providers/surat_provider.dart';
import '../widgets/agenda_header.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/state_views.dart';
import '../widgets/surat_card.dart';
import 'detail_surat_page.dart';
import 'profil_page.dart';
import 'tambah_surat_page.dart';

/// Halaman utama eSurat (Tahap 3): kepala agenda, pencarian dengan
/// jeda ketik (debounce), filter, daftar surat berkelompok per bulan,
/// dan navigasi bawah Beranda — tombol tambah — Profil.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _kontrolCari = TextEditingController();
  final _kontrolDaftar = ScrollController();
  Timer? _timerCari;
  int _tabAktif = 0; // 0 Beranda, 1 Profil
  // Nilai ciut kepala agenda dipisah dari setState halaman. Saat daftar
  // di-scroll, hanya kepala agenda yang digambar ulang; search bar dan
  // daftar surat tidak ikut dibangun ulang setiap gerakan scroll.
  final _kemajuanCiutKepala = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _kontrolDaftar.addListener(_saatDaftarDiScroll);
    // Ambil data begitu halaman pertama kali tampil.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuratProvider>().muatSurat();
    });
  }

  @override
  void dispose() {
    _timerCari?.cancel();
    _kontrolCari.dispose();
    _kontrolDaftar
      ..removeListener(_saatDaftarDiScroll)
      ..dispose();
    _kemajuanCiutKepala.dispose();
    super.dispose();
  }

  /// Kepala agenda menyusut mengikuti scroll daftar surat.
  ///
  /// Pencarian dan tombol Filter tetap tinggal di atas daftar, jadi
  /// pengguna tetap bisa mencari tanpa kembali ke posisi paling atas.
  void _saatDaftarDiScroll() {
    if (!_kontrolDaftar.hasClients) return;

    final kemajuanBaru = kemajuanCiutKepalaAgenda(
      _kontrolDaftar.offset,
    );
    if ((kemajuanBaru - _kemajuanCiutKepala.value).abs() < 0.005) return;

    _kemajuanCiutKepala.value = kemajuanBaru;
  }

  /// Pencarian menunggu 400 milidetik setelah pegawai berhenti
  /// mengetik, supaya daftar tidak disaring ulang setiap huruf.
  void _saatMengetik(String kata) {
    _timerCari?.cancel();
    _timerCari = Timer(const Duration(milliseconds: 400), () {
      context.read<SuratProvider>().cari(kata);
    });
    setState(() {}); // tampilkan/sembunyikan tombol hapus kata
  }

  void _hapusKataCari() {
    _timerCari?.cancel();
    _kontrolCari.clear();
    context.read<SuratProvider>().cari('');
    setState(() {});
  }

  void _resetSemua() {
    _timerCari?.cancel();
    _kontrolCari.clear();
    context.read<SuratProvider>().resetSemua();
    setState(() {});
  }

  Future<void> _bukaTambahSurat() async {
    final tersimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TambahSuratPage()),
    );
    if (!mounted || tersimpan != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Surat tersimpan di HP ini.')),
    );
  }

  /// Menghapus surat lokal dari geseran kartu, dengan kesempatan
  /// urungkan. File lampiran baru dihapus setelah pemberitahuan
  /// tertutup tanpa menekan Urungkan.
  void _hapusSuratLokal(Surat surat) {
    final provider = context.read<SuratProvider>();
    provider.hapusSuratLokal(surat);
    final pemberitahuan = ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Surat dihapus.'),
        action: SnackBarAction(
          label: 'Urungkan',
          onPressed: provider.urungkanHapus,
        ),
      ),
    );
    pemberitahuan.closed.then((alasan) {
      if (alasan != SnackBarClosedReason.action) {
        provider.bersihkanLampiranHapus();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SuratProvider>();

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tabAktif,
          children: [
            _isiBeranda(provider),
            const ProfilPage(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaTambahSurat,
        tooltip: 'Tambah Surat',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        notchMargin: 8,
        child: Row(
          children: [
            Expanded(
              child: _TombolNav(
                ikon: Icons.home_outlined,
                ikonAktif: Icons.home,
                label: 'Beranda',
                aktif: _tabAktif == 0,
                onTap: () => setState(() => _tabAktif = 0),
              ),
            ),
            const SizedBox(width: 72), // ruang tombol tambah di tengah
            Expanded(
              child: _TombolNav(
                ikon: Icons.person_outline,
                ikonAktif: Icons.person,
                label: 'Profil',
                aktif: _tabAktif == 1,
                onTap: () => setState(() => _tabAktif = 1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _isiBeranda(SuratProvider provider) {
    return Column(
      children: [
        ValueListenableBuilder<double>(
          valueListenable: _kemajuanCiutKepala,
          builder: (context, kemajuanCiut, child) {
            return RepaintBoundary(
              child: AgendaHeader(kemajuanCiut: kemajuanCiut),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _kontrolCari,
                  onChanged: _saatMengetik,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari nomor, kop, pengirim, perihal...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _kontrolCari.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Hapus kata cari',
                            onPressed: _hapusKataCari,
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Badge(
                isLabelVisible: provider.jumlahFilterAktif > 0,
                label: Text('${provider.jumlahFilterAktif}'),
                child: FilledButton.icon(
                  onPressed: () => tampilkanFilterSheet(context),
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('Filter'),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (provider.adaSaringan) _barisChipAktif(provider),
        Expanded(child: _isiDaftar(provider)),
      ],
    );
  }

  /// Chip saringan yang sedang aktif; bisa dihapus satu per satu.
  Widget _barisChipAktif(SuratProvider provider) {
    final chip = <Widget>[];
    if (provider.kataCari.trim().isNotEmpty) {
      chip.add(
        InputChip(
          label: Text('“${provider.kataCari.trim()}”'),
          onDeleted: _hapusKataCari,
        ),
      );
    }
    if (provider.filterSumber != 'Semua') {
      chip.add(
        InputChip(
          label: Text(
            provider.filterSumber == 'Pusat' ? 'Surat Pusat' : 'Surat Saya',
          ),
          onDeleted: () => provider.hapusFilter('sumber'),
        ),
      );
    }
    if (provider.filterPengirim != null) {
      chip.add(
        InputChip(
          label: Text('Dari ${singkatInstansi(provider.filterPengirim!)}'),
          onDeleted: () => provider.hapusFilter('pengirim'),
        ),
      );
    }
    if (provider.filterPenerima != null) {
      chip.add(
        InputChip(
          label: Text('Untuk ${singkatInstansi(provider.filterPenerima!)}'),
          onDeleted: () => provider.hapusFilter('penerima'),
        ),
      );
    }
    if (provider.filterKategori != null) {
      chip.add(
        InputChip(
          label: Text(provider.filterKategori!),
          onDeleted: () => provider.hapusFilter('kategori'),
        ),
      );
    }
    if (provider.filterStatus != null) {
      chip.add(
        InputChip(
          label: Text(provider.filterStatus!),
          onDeleted: () => provider.hapusFilter('status'),
        ),
      );
    }
    if (provider.filterSifat != null) {
      chip.add(
        InputChip(
          label: Text(provider.filterSifat!),
          onDeleted: () => provider.hapusFilter('sifat'),
        ),
      );
    }
    chip.add(
      TextButton(
        onPressed: _resetSemua,
        child: const Text('Reset Filter'),
      ),
    );

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final c in chip)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(child: c),
            ),
        ],
      ),
    );
  }

  Widget _isiDaftar(SuratProvider provider) {
    if (provider.sedangMemuat) {
      return const MemuatView();
    }
    if (provider.pesanError != null && provider.jumlahSemua == 0) {
      return GagalView(
        pesan: provider.pesanError!,
        onCobaLagi: provider.muatSurat,
      );
    }
    if (provider.jumlahSemua == 0) {
      return const KosongView(pesan: 'Belum ada surat masuk.');
    }
    if (provider.daftarSurat.isEmpty) {
      final pesan = provider.kataCari.trim().isNotEmpty
          ? 'Tidak ada surat yang cocok dengan kata cari itu.'
          : 'Tidak ada surat yang cocok dengan filter itu.';
      return KosongView(pesan: pesan, onReset: _resetSemua);
    }

    final grup = provider.daftarBergrup;
    // Ratakan grup menjadi daftar baris: kepala grup (GrupSurat),
    // lalu kartu-kartunya (Surat). ListView.builder tetap dipakai
    // untuk data utama sesuai syarat W2.
    final baris = <Object>[];
    for (final g in grup) {
      baris.add(g);
      baris.addAll(g.surat);
    }

    return RefreshIndicator(
      onRefresh: provider.muatSurat,
      child: ListView.builder(
        controller: _kontrolDaftar,
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: baris.length,
        itemBuilder: (context, index) {
          final item = baris[index];
          if (item is GrupSurat) {
            return _KepalaGrup(grup: item);
          }
          final surat = item as Surat;
          final kartu = SuratCard(
            surat: surat,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailSuratPage(surat: surat),
                ),
              );
            },
          );
          // Hanya surat lokal yang bisa digeser untuk dihapus.
          // Surat pusat adalah arsip bersama, tidak bisa dihapus.
          if (!surat.lokal) return kartu;
          return Dismissible(
            key: ValueKey(surat.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.error,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.white),
            ),
            onDismissed: (_) => _hapusSuratLokal(surat),
            child: kartu,
          );
        },
      ),
    );
  }
}

/// Kepala grup agenda: angka tanggal besar + label grup + jumlah surat.
class _KepalaGrup extends StatelessWidget {
  final GrupSurat grup;
  const _KepalaGrup({required this.grup});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${grup.angkaTanggal}',
            style: TextStyle(
              fontSize: 30,
              height: 1,
              fontWeight: FontWeight.w800,
              color: tema.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grup.label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${grup.surat.length} surat masuk',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu tombol pada navigasi bawah.
class _TombolNav extends StatelessWidget {
  final IconData ikon;
  final IconData ikonAktif;
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  const _TombolNav({
    required this.ikon,
    required this.ikonAktif,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final warna = aktif
        ? tema.colorScheme.primary
        : tema.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(aktif ? ikonAktif : ikon, color: warna),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                color: warna,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
