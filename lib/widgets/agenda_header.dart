import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/surat_provider.dart';
import '../theme/app_theme.dart';

/// Mengubah jarak scroll daftar menjadi kemajuan menyusut kepala agenda.
///
/// Nilai 0 berarti kepala agenda tampil penuh. Nilai 1 berarti kepala
/// agenda sudah ciut sepenuhnya dan daftar surat mendapat ruang penuh.
double kemajuanCiutKepalaAgenda(double jarakScroll) {
  const jarakUntukCiutPenuh = 180.0;
  if (jarakScroll <= 0) return 0;
  if (jarakScroll >= jarakUntukCiutPenuh) return 1;
  return jarakScroll / jarakUntukCiutPenuh;
}

/// Kepala agenda di atas daftar surat (desain final):
/// logo kecil + tanggal dan sapaan, lonceng, strip kalender seminggu,
/// lalu tiga angka ringkasan yang bisa diketuk sebagai saringan cepat
/// (Surat baru, Segera, Menunggu disposisi).
///
/// Saat daftar surat di-scroll, [kemajuanCiut] bergerak dari 0 ke 1.
/// Kepala agenda memudar dan tingginya menyusut, sedangkan pencarian
/// dan tombol Filter di bawahnya tetap terlihat.
class AgendaHeader extends StatelessWidget {
  const AgendaHeader({super.key, this.kemajuanCiut = 0});

  final double kemajuanCiut;

  String get _sapaan {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final provider = context.watch<SuratProvider>();
    final hariIni = DateTime.now();
    final tanggalTampil =
        DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(hariIni);
    final akunProvider = context.watch<AkunProvider>();
    final namaLengkap = akunProvider.namaAkun?.trim() ?? '';
    final sapaanTampil = namaLengkap.isEmpty
        ? _sapaan
        : '$_sapaan, $namaLengkap';

    final ciut = kemajuanCiut.clamp(0.0, 1.0).toDouble();

    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 1 - ciut,
        child: Opacity(
          opacity: 1 - ciut,
          child: IgnorePointer(
            ignoring: ciut > 0.5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo kecil di kiri sapaan.
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/logo_esurat.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tanggalTampil, style: tema.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(
                      sapaanTampil,
                      style: tema.textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              // Lonceng notifikasi dengan titik emas.
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: tema.colorScheme.outline),
                      color: tema.colorScheme.surface,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none),
                      tooltip: 'Notifikasi',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Belum ada notifikasi baru.'),
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: EsuratColors.gold,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _StripKalender(hariIni: hariIni),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _KartuRingkasan(
                  angka: provider.jumlahBaru,
                  label: 'Surat baru',
                  aktif: provider.filterStatus == 'Baru',
                  onTap: provider.saringCepatBaru,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KartuRingkasan(
                  angka: provider.jumlahSegera,
                  label: 'Segera',
                  aktif: provider.filterSifat == 'Segera',
                  emas: true,
                  onTap: provider.saringCepatSegera,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KartuRingkasan(
                  angka: provider.jumlahMenunggu,
                  label: 'Menunggu disposisi',
                  aktif: provider.filterStatus == 'Diproses',
                  onTap: provider.saringCepatMenunggu,
                ),
              ),
            ],
          ),
              ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Strip tujuh hari minggu ini; hari ini terisi warna primary.
class _StripKalender extends StatelessWidget {
  final DateTime hariIni;
  const _StripKalender({required this.hariIni});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    // Senin minggu ini (weekday: Senin = 1 ... Minggu = 7).
    final senin = DateTime(hariIni.year, hariIni.month, hariIni.day)
        .subtract(Duration(days: hariIni.weekday - 1));
    const namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == 6 ? 0 : 6),
              child: Builder(
                builder: (context) {
                  final tanggal = senin.add(Duration(days: i));
                  final iniHariIni = tanggal.day == hariIni.day &&
                      tanggal.month == hariIni.month &&
                      tanggal.year == hariIni.year;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: iniHariIni
                          ? tema.colorScheme.primary
                          : tema.colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: iniHariIni
                            ? tema.colorScheme.primary
                            : tema.colorScheme.outline,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          namaHari[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: iniHariIni
                                ? tema.colorScheme.onPrimary
                                : tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${tanggal.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: iniHariIni
                                ? tema.colorScheme.onPrimary
                                : tema.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// Satu angka ringkasan yang bisa diketuk untuk menyaring cepat.
class _KartuRingkasan extends StatelessWidget {
  final int angka;
  final String label;
  final bool aktif;
  final bool emas;
  final VoidCallback onTap;

  const _KartuRingkasan({
    required this.angka,
    required this.label,
    required this.aktif,
    required this.onTap,
    this.emas = false,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gelap = tema.brightness == Brightness.dark;
    final warnaLatar = emas
        ? (gelap ? EsuratColors.darkGold : EsuratColors.gold)
        : tema.colorScheme.surface;
    final warnaAngka = emas
        ? EsuratColors.ink
        : tema.colorScheme.primary;
    final warnaLabel = emas
        ? EsuratColors.ink
        : tema.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: aktif,
      label: '$label: $angka surat',
      child: Material(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: aktif
                    ? tema.colorScheme.primary
                    : tema.colorScheme.outline,
                width: aktif ? 1.8 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$angka',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: warnaAngka,
                      ),
                    ),
                    if (aktif) ...[
                      const Spacer(),
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: tema.colorScheme.primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  style: TextStyle(fontSize: 12, color: warnaLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
