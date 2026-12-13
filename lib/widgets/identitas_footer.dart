import 'package:flutter/material.dart';

/// Footer identitas mahasiswa yang tampil di semua halaman eSurat.
///
/// Widget ini dipasang satu kali di MaterialApp pada main.dart, sehingga
/// Login, Daftar, Home, Detail, Tambah/Edit Surat, dan Profil semuanya
/// mempunyai bilah identitas yang sama di bagian bawah.
class IdentitasFooter extends StatelessWidget {
  const IdentitasFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF111111),
      child: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Text(
            '2411533003 • Jiyad Rifqi Pasaribu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}
