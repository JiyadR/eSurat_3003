import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/auth_provider.dart';
import 'providers/surat_provider.dart';
import 'providers/tema_provider.dart';
import 'services/auth_service.dart';
import 'services/lampiran_service.dart';
import 'services/surat_api_service.dart';
import 'services/surat_database.dart';
import 'theme/app_theme.dart';
import 'widgets/identitas_footer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Nyalakan Firebase memakai konfigurasi Android yang dibuat FlutterFire.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Siapkan format tanggal Bahasa Indonesia (mis. "8 Januari 2026").
  await initializeDateFormatting('id_ID');

  runApp(ESuratApp());
}

class ESuratApp extends StatelessWidget {
  ESuratApp({super.key, AuthService? authService})
    : authService = authService ?? FirebaseAuthService();

  final AuthService authService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AkunProvider(authService: authService),
        ),
        ChangeNotifierProvider(create: (_) => TemaProvider()),
        ChangeNotifierProvider(
          create: (_) => SuratProvider(
            apiService: SuratApiService(),
            database: SqfliteSuratDatabase(),
            lampiranService: LampiranServiceHp(),
            // Surat lokal diikat ke UID akun Firebase yang sedang login.
            pemilikUidProvider: () => authService.penggunaSaatIni?.uid,
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final temaProvider = context.watch<TemaProvider>();
          return MaterialApp(
            title: 'eSurat 3003',
            debugShowCheckedModeBanner: false,
            theme: esuratLightTheme(),
            darkTheme: esuratDarkTheme(),
            themeMode:
                temaProvider.modeGelap ? ThemeMode.dark : ThemeMode.light,
        // Footer identitas dipasang di sini agar tampil di semua halaman,
        // termasuk halaman yang dibuka dengan Navigator.push.
            builder: (context, child) {
          return Column(
            children: [
              Expanded(child: child ?? const SizedBox.shrink()),
              const IdentitasFooter(),
            ],
          );
        },
            home: const PenjagaLogin(),
          );
        },
      ),
    );
  }
}

/// Menentukan halaman pertama berdasarkan status login Firebase.
///
/// - Sedang memeriksa sesi: tampilkan indikator memuat.
/// - Belum login: tampilkan Login.
/// - Sudah login: tampilkan Home.
///
/// Status dibaca dari AkunProvider yang sama dengan Profil dan sapaan
/// Home, sehingga perubahan nama akun langsung terlihat di semua tempat.
class PenjagaLogin extends StatelessWidget {
  const PenjagaLogin({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AkunProvider>();

    if (authProvider.memeriksaSesi) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (authProvider.errorStatusLogin != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 44),
                const SizedBox(height: 16),
                Text(
                  'Status login belum bisa diperiksa.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Periksa koneksi internet, lalu tutup dan buka lagi aplikasi.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!authProvider.sudahLogin) {
      return const LoginPage();
    }

    return const HomePage();
  }
}
