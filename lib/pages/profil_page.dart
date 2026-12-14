import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/surat_provider.dart';
import '../providers/tema_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Halaman Profil akun yang sedang login.
///
/// Nama dan email pada kartu utama mengikuti akun Firebase. Identitas
/// mahasiswa pembuat aplikasi tampil sebagai footer global aplikasi.
/// Statistik surat dan sakelar mode gelap ada di halaman ini.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool _sedangKeluar = false;
  bool _sedangMengubahNama = false;

  Future<void> _ubahNama() async {
    final namaAwal = context.read<AkunProvider>().namaAkun ?? '';

    final namaBaru = await showDialog<String>(
      context: context,
      builder: (_) => _DialogUbahNama(namaAwal: namaAwal),
    );

    if (namaBaru == null || !mounted) return;

    setState(() {
      _sedangMengubahNama = true;
    });

    try {
      await context.read<AkunProvider>().ubahNama(namaBaru);
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama akun diperbarui.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(pesanErrorAuth(error))));
    } finally {
      if (mounted) {
        setState(() {
          _sedangMengubahNama = false;
        });
      }
    }
  }

  Future<void> _konfirmasiKeluar() async {
    final email = context.read<AkunProvider>().emailAkun ?? 'akun ini';

    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar dari eSurat?'),
          content: Text(
            'Kamu akan keluar dari $email dan kembali ke halaman Masuk.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (setuju != true || !mounted) return;

    setState(() {
      _sedangKeluar = true;
    });

    try {
      await context.read<AkunProvider>().keluar();
      // Penjaga login di main.dart otomatis menampilkan halaman Masuk.
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(pesanErrorAuth(error))));
    } finally {
      if (mounted) {
        setState(() {
          _sedangKeluar = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final provider = context.watch<SuratProvider>();
    final authProvider = context.watch<AkunProvider>();
    final temaProvider = context.watch<TemaProvider>();
    final emailLogin = authProvider.emailAkun ?? '-';
    final namaLogin = namaTampilPengguna(
      nama: authProvider.namaAkun,
      email: authProvider.emailAkun,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Profil', style: tema.textTheme.headlineMedium),
        const SizedBox(height: 16),
        // Kartu akun: nama, email, dan inisial mengikuti akun yang login.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tema.colorScheme.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: EsuratColors.gold,
                child: Text(
                  inisialNama(namaLogin),
                  style: const TextStyle(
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
                      namaLogin,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: tema.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      emailLogin,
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
                Text('Akun', style: tema.textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(child: Text('Email login')),
                    const SizedBox(width: 16),
                    Flexible(
                      child: Text(
                        emailLogin,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _sedangMengubahNama || _sedangKeluar
                        ? null
                        : _ubahNama,
                    icon: _sedangMengubahNama
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.edit_outlined),
                    label: const Text('Ubah Nama'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _sedangKeluar || _sedangMengubahNama
                        ? null
                        : _konfirmasiKeluar,
                    icon: _sedangKeluar
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.logout_outlined),
                    label: const Text('Keluar'),
                  ),
                ),
              ],
            ),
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
                Text('Statistik surat', style: tema.textTheme.titleMedium),
                const SizedBox(height: 12),
                _barisInfo('Total surat', '${provider.jumlahSemua} surat'),
                _barisInfo('Arsip pusat', '${provider.jumlahPusat} surat'),
                _barisInfo(
                  'Surat saya',
                  '${provider.jumlahSaya} surat',
                ),
                const Divider(height: 24),
                _barisInfo('Baru', '${provider.jumlahBaru} surat'),
                _barisInfo('Diproses', '${provider.jumlahMenunggu} surat'),
                _barisInfo('Selesai', '${provider.jumlahSelesai} surat'),
                _barisInfo('Sifat Segera', '${provider.jumlahSegera} surat'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Icon(
              temaProvider.modeGelap
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: const Text('Mode gelap'),
            subtitle: const Text('Pilihan tersimpan di HP ini'),
            value: temaProvider.modeGelap,
            onChanged: (aktif) {
              context.read<TemaProvider>().ubahModeGelap(aktif);
            },
          ),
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


/// Dialog Ubah Nama sebagai StatefulWidget agar controller dan fokus
/// bidang teks dibersihkan pada waktu yang tepat saat dialog ditutup.
class _DialogUbahNama extends StatefulWidget {
  const _DialogUbahNama({required this.namaAwal});

  final String namaAwal;

  @override
  State<_DialogUbahNama> createState() => _DialogUbahNamaState();
}

class _DialogUbahNamaState extends State<_DialogUbahNama> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.namaAwal);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _batal() {
    FocusScope.of(context).unfocus();
    Navigator.pop(context);
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final namaBaru = _controller.text.trim();
    FocusScope.of(context).unfocus();
    Navigator.pop(context, namaBaru);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ubah Nama'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            hintText: 'Nama pemilik akun',
          ),
          validator: (nilai) {
            if (nilai == null || nilai.trim().isEmpty) {
              return 'Nama lengkap belum diisi.';
            }
            if (nilai.trim().length < 3) {
              return 'Nama lengkap minimal 3 karakter.';
            }
            return null;
          },
          onFieldSubmitted: (_) => _simpan(),
        ),
      ),
      actions: [
        TextButton(onPressed: _batal, child: const Text('Batal')),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
