import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../models/surat_model.dart';
import '../theme/app_theme.dart';

/// Kartu surat bergaya map kantor (desain final campuran v1 + v2):
/// tab kategori menjorok di kiri atas, garis prioritas di tepi kiri
/// menurut sifat surat, avatar inisial instansi pengirim, pill status
/// di kanan atas, nomor surat huruf mono, dan badge sifat.
///
/// Ketuk kartu untuk membuka detail.
class SuratCard extends StatelessWidget {
  final Surat surat;
  final VoidCallback onTap;

  const SuratCard({super.key, required this.surat, required this.onTap});

  /// Inisial instansi pengirim, contoh "Dinas Kesehatan" -> "DK",
  /// "Sekretariat Daerah" -> "SD". Kata sambung dilewati.
  String get _inisial {
    final kata = surat.pengirim
        .split(' ')
        .where((k) => k.isNotEmpty && k.toLowerCase() != 'dan')
        .toList();
    if (kata.isEmpty) return '?';
    if (kata.length == 1) return kata.first.substring(0, 1).toUpperCase();
    return (kata[0].substring(0, 1) + kata[1].substring(0, 1)).toUpperCase();
  }

  /// Warna avatar: khas per instansi bila dikenal, selain itu dipilih
  /// tetap dari nama pengirim supaya instansi yang sama selalu
  /// berwarna sama.
  Color get _warnaAvatar {
    for (final entri in kAvatarColors.entries) {
      if (surat.pengirim.contains(entri.key)) return entri.value;
    }
    const palet = [
      Color(0xFF0C5B4C),
      Color(0xFF0E7490),
      Color(0xFF15803D),
      Color(0xFF7C3AED),
      Color(0xFFB45309),
      Color(0xFF0369A1),
      Color(0xFF9A3412),
      Color(0xFF3F6212),
    ];
    var hash = 0;
    for (final unit in surat.pengirim.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palet[hash % palet.length];
  }

  Color get _warnaPrioritas {
    switch (surat.sifat) {
      case 'Segera':
        return EsuratColors.prioSegera;
      case 'Penting':
        return EsuratColors.prioPenting;
      default:
        return EsuratColors.prioBiasa;
    }
  }

  (Color, Color) get _warnaStatus {
    switch (surat.status) {
      case 'Baru':
        return (EsuratColors.statusBaruBg, EsuratColors.statusBaruFg);
      case 'Diproses':
        return (EsuratColors.statusDiprosesBg, EsuratColors.statusDiprosesFg);
      case 'Selesai':
        return (EsuratColors.statusSelesaiBg, EsuratColors.statusSelesaiFg);
      default:
        return (EsuratColors.sifatBiasaBg, EsuratColors.sifatBiasaFg);
    }
  }

  (Color, Color) get _warnaSifat {
    switch (surat.sifat) {
      case 'Segera':
        return (EsuratColors.sifatSegeraBg, EsuratColors.sifatSegeraFg);
      case 'Penting':
        return (EsuratColors.sifatPentingBg, EsuratColors.sifatPentingFg);
      default:
        return (EsuratColors.sifatBiasaBg, EsuratColors.sifatBiasaFg);
    }
  }

  Widget _badge(String teks, Color latar, Color teksWarna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: teksWarna,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gelap = tema.brightness == Brightness.dark;
    final tanggalTampil =
        DateFormat('d MMM yyyy', 'id_ID').format(surat.tanggalDate);
    final (statusBg, statusFg) = _warnaStatus;
    final (sifatBg, sifatFg) = _warnaSifat;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab kategori map, menjorok di kiri atas kartu.
          Container(
            margin: const EdgeInsets.only(left: 12),
            padding: const EdgeInsets.fromLTRB(10, 4, 12, 5),
            decoration: BoxDecoration(
              color: gelap
                  ? EsuratColors.darkPrimaryContainer
                  : EsuratColors.primaryContainer,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
            ),
            child: Text(
              surat.kategori,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: gelap
                    ? EsuratColors.darkPrimary
                    : EsuratColors.primaryDark,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Garis prioritas menurut sifat surat.
                    Container(
                      width: 4,
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _warnaPrioritas,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: _warnaAvatar,
                                  child: Text(
                                    _inisial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    surat.perihal,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: tema.textTheme.titleMedium,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _badge(surat.status, statusBg, statusFg),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${singkatInstansi(surat.pengirim)} → '
                              '${singkatInstansi(surat.penerima)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  surat.nomorSurat,
                                  style: kNomorStyle.copyWith(
                                    color: tema.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _badge(surat.sifat, sifatBg, sifatFg),
                                const Spacer(),
                                Text(
                                  tanggalTampil,
                                  style: tema.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
