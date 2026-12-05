import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/surat_model.dart';

/// Satu kartu surat di daftar. Ketuk untuk membuka detail.
class SuratCard extends StatelessWidget {
  final Surat surat;
  final VoidCallback onTap;

  const SuratCard({super.key, required this.surat, required this.onTap});

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Baru':
        return Colors.blue;
      case 'Diproses':
        return Colors.orange;
      case 'Selesai':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tanggalTampil =
        DateFormat('d MMM yyyy', 'id_ID').format(surat.tanggalDate);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _warnaStatus(surat.status),
          child: const Icon(Icons.mail, color: Colors.white),
        ),
        title: Text(
          surat.perihal,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${surat.nomorSurat}\n${surat.pengirim} • $tanggalTampil',
        ),
        trailing: Chip(
          label: Text(surat.status, style: const TextStyle(fontSize: 11)),
          visualDensity: VisualDensity.compact,
        ),
        onTap: onTap,
      ),
    );
  }
}
