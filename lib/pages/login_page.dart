import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_header.dart';
import 'register_page.dart';

/// Halaman masuk eSurat memakai email dan kata sandi Firebase.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _kataSandiController = TextEditingController();

  bool _sedangMemproses = false;
  bool _kataSandiTerlihat = false;
  String? _pesanError;

  @override
  void dispose() {
    _emailController.dispose();
    _kataSandiController.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _sedangMemproses = true;
      _pesanError = null;
    });

    try {
      await context.read<AkunProvider>().masuk(
        email: _emailController.text,
        kataSandi: _kataSandiController.text,
      );
      // Tidak perlu Navigator.push ke Home. Penjaga login di main.dart
      // membaca AkunProvider dan otomatis membuka Home.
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

  void _bukaDaftar() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RegisterPage(),
      ),
    );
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
                'Masuk untuk melihat surat yang menunggu perhatianmu hari ini.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    enabled: !_sedangMemproses,
                    onFieldSubmitted: (_) {
                      if (!_sedangMemproses) _masuk();
                    },
                    decoration: InputDecoration(
                      hintText: 'Masukkan kata sandi',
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
                    onPressed: _sedangMemproses ? null : _masuk,
                    child: _sedangMemproses
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Masuk'),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _sedangMemproses ? null : _bukaDaftar,
                        child: const Text('Daftar'),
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
