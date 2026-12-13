import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';

/// Halaman membuat akun eSurat memakai email dan kata sandi Firebase.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _kataSandiController = TextEditingController();
  final _ulangiKataSandiController = TextEditingController();

  bool _sedangMemproses = false;
  bool _kataSandiTerlihat = false;
  bool _ulangiKataSandiTerlihat = false;
  String? _pesanError;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _kataSandiController.dispose();
    _ulangiKataSandiController.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _sedangMemproses = true;
      _pesanError = null;
    });

    try {
      await context.read<AkunProvider>().daftar(
        nama: _namaController.text,
        email: _emailController.text,
        kataSandi: _kataSandiController.text,
      );

      if (!mounted) return;

      // Setelah akun dibuat, Firebase langsung menganggap pengguna login.
      // Halaman Daftar ditutup agar penjaga login di main.dart menampilkan
      // Home yang berada di bawah halaman ini.
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _pesanError = pesanErrorAuth(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _sedangMemproses = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const AuthHeader(
            penjelasan:
                'Buat akun untuk mulai mengelola dan mengarsipkan surat masuk.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Nama Lengkap', style: tema.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _namaController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    enabled: !_sedangMemproses,
                    decoration: const InputDecoration(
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
                  ),
                  const SizedBox(height: 20),
                  Text('Email', style: tema.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    enabled: !_sedangMemproses,
                    decoration: const InputDecoration(
                      hintText: 'pegawai@instansi.go.id',
                    ),
                    validator: (nilai) {
                      if (nilai == null || nilai.trim().isEmpty) {
                        return 'Email belum diisi.';
                      }
                      if (!emailTerlihatValid(nilai)) {
                        return 'Format email belum benar.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Kata Sandi', style: tema.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _kataSandiController,
                    obscureText: !_kataSandiTerlihat,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    enabled: !_sedangMemproses,
                    decoration: InputDecoration(
                      hintText: 'Minimal 6 karakter',
                      suffixIcon: IconButton(
                        tooltip: _kataSandiTerlihat
                            ? 'Sembunyikan kata sandi'
                            : 'Lihat kata sandi',
                        onPressed: _sedangMemproses
                            ? null
                            : () {
                                setState(() {
                                  _kataSandiTerlihat = !_kataSandiTerlihat;
                                });
                              },
                        icon: Icon(
                          _kataSandiTerlihat
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (nilai) {
                      if (nilai == null || nilai.isEmpty) {
                        return 'Kata sandi belum diisi.';
                      }
                      if (nilai.length < 6) {
                        return 'Kata sandi minimal 6 karakter.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Ulangi Kata Sandi', style: tema.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _ulangiKataSandiController,
                    obscureText: !_ulangiKataSandiTerlihat,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    enabled: !_sedangMemproses,
                    onFieldSubmitted: (_) {
                      if (!_sedangMemproses) _daftar();
                    },
                    decoration: InputDecoration(
                      hintText: 'Ketik ulang kata sandi',
                      suffixIcon: IconButton(
                        tooltip: _ulangiKataSandiTerlihat
                            ? 'Sembunyikan kata sandi'
                            : 'Lihat kata sandi',
                        onPressed: _sedangMemproses
                            ? null
                            : () {
                                setState(() {
                                  _ulangiKataSandiTerlihat =
                                      !_ulangiKataSandiTerlihat;
                                });
                              },
                        icon: Icon(
                          _ulangiKataSandiTerlihat
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (nilai) {
                      if (nilai == null || nilai.isEmpty) {
                        return 'Ulangi kata sandi belum diisi.';
                      }
                      if (nilai != _kataSandiController.text) {
                        return 'Kata sandi yang diulangi belum sama.';
                      }
                      return null;
                    },
                  ),
                  if (_pesanError != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: EsuratColors.sifatSegeraBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: EsuratColors.error.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: EsuratColors.sifatSegeraFg,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _pesanError!,
                              style: const TextStyle(
                                color: EsuratColors.sifatSegeraFg,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _sedangMemproses ? null : _daftar,
                    child: _sedangMemproses
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Buat Akun'),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _sedangMemproses
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text('Masuk'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
