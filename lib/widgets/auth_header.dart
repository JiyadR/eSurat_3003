import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';

/// Kepala hijau pada halaman Login dan Daftar.
///
/// Bentuknya mengikuti desain final eSurat: nama aplikasi, tanggal hari
/// ini, lalu kalimat penjelasan singkat.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.penjelasan});

  final String penjelasan;

  @override
  Widget build(BuildContext context) {
    final hariIni = DateTime.now();
    final bulanTahun = DateFormat('MMMM yyyy', 'id_ID').format(hariIni);
    final namaHari = DateFormat('EEEE', 'id_ID').format(hariIni);

    return Container(
      width: double.infinity,
      color: EsuratColors.primary,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 34),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: EsuratColors.onPrimary,
                  size: 24,
                ),
                SizedBox(width: 10),
                Text(
                  'eSurat',
                  style: TextStyle(
                    color: EsuratColors.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${hariIni.day}',
                  style: const TextStyle(
                    color: EsuratColors.onPrimary,
                    fontSize: 42,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bulanTahun,
                          style: const TextStyle(
                            color: EsuratColors.onPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$namaHari · agenda surat masuk instansi',
                          style: TextStyle(
                            color: EsuratColors.onPrimary.withValues(
                              alpha: 0.86,
                            ),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              penjelasan,
              style: TextStyle(
                color: EsuratColors.onPrimary.withValues(alpha: 0.94),
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
