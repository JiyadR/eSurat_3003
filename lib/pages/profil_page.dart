import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/surat_provider.dart';
import '../theme/app_theme.dart';

/// Halaman Profil dasar (Tahap 3): kartu pegawai dan ringkasan data.
///
/// Statistik lengkap dan sakelar mode gelap dibuat pada Tahap 7.
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final provider = context.watch<SuratProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Profil', style: tema.textTheme.headlineMedium),
        const SizedBox(height: 16),
        // Kartu pegawai: pita primary, avatar inisial emas.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tema.colorScheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: EsuratColors.gold,
                child: Text(
                  'J',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: EsuratColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jiyad Rifqi Pasaribu',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIM 2411533003',
                      style: TextStyle(
                        fontSize: 13,
                        color: tema.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tema.colorScheme.onPrimary.withValues(
                          alpha: 0.18,
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'eSurat 3003',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tema.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data surat', style: tema.textTheme.titleMedium),
                const SizedBox(height: 12),
                _barisInfo('Surat termuat', '${provider.jumlahSemua} surat'),
                _barisInfo('Surat baru', '${provider.jumlahBaru} surat'),
                _barisInfo(
                  'Menunggu disposisi',
                  '${provider.jumlahMenunggu} surat',
                ),
                _barisInfo('Sumber data', 'Arsip pusat (API)'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Statistik lengkap dan sakelar mode gelap dibuat pada Tahap 7.',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _barisInfo(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(isi, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
