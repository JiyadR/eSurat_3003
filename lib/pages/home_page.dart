import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/surat_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/surat_card.dart';
import 'detail_surat_page.dart';

/// Halaman utama: daftar surat masuk dari arsip pusat.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Ambil data begitu halaman pertama kali tampil.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SuratProvider>().muatSurat();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SuratProvider>();

    Widget isi;
    if (provider.sedangMemuat) {
      isi = const MemuatView();
    } else if (provider.pesanError != null) {
      isi = GagalView(
        pesan: provider.pesanError!,
        onCobaLagi: provider.muatSurat,
      );
    } else if (provider.daftarSurat.isEmpty) {
      isi = const KosongView(pesan: 'Tidak ada surat yang cocok.');
    } else {
      isi = RefreshIndicator(
        onRefresh: provider.muatSurat,
        child: ListView.builder(
          itemCount: provider.daftarSurat.length,
          itemBuilder: (context, index) {
            final surat = provider.daftarSurat[index];
            return SuratCard(
              surat: surat,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailSuratPage(surat: surat),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('eSurat 3003')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: provider.cari,
              decoration: const InputDecoration(
                hintText: 'Cari nomor, perihal, pengirim, atau kop surat',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: isi),
        ],
      ),
    );
  }
}
