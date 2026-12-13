import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'pages/home_page.dart';
import 'providers/surat_provider.dart';
import 'services/lampiran_service.dart';
import 'services/surat_api_service.dart';
import 'services/surat_database.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Siapkan format tanggal Bahasa Indonesia (mis. "8 Januari 2026").
  await initializeDateFormatting('id_ID');
  runApp(const ESuratApp());
}

class ESuratApp extends StatelessWidget {
  const ESuratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SuratProvider(
        apiService: SuratApiService(),
        database: SqfliteSuratDatabase(),
        lampiranService: LampiranServiceHp(),
      ),
      child: MaterialApp(
        title: 'eSurat 3003',
        debugShowCheckedModeBanner: false,
        theme: esuratLightTheme(),
        darkTheme: esuratDarkTheme(),
        home: const HomePage(),
      ),
    );
  }
}
