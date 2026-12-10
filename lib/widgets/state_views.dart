import 'package:flutter/material.dart';

/// Tampilan saat data sedang diambil dari internet.
class MemuatView extends StatelessWidget {
  const MemuatView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Memuat surat...'),
        ],
      ),
    );
  }
}

/// Tampilan saat daftar kosong.
///
/// Pesannya dibedakan menurut penyebabnya (data memang kosong,
/// hasil pencarian kosong, atau hasil filter kosong). Bila kosongnya
/// karena saringan, [onReset] menampilkan tombol Reset Filter.
class KosongView extends StatelessWidget {
  final String pesan;
  final VoidCallback? onReset;

  const KosongView({super.key, this.pesan = 'Belum ada surat.', this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(pesan, textAlign: TextAlign.center),
            if (onReset != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onReset,
                child: const Text('Reset Filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tampilan saat gagal memuat, dengan tombol Coba Lagi.
class GagalView extends StatelessWidget {
  final String pesan;
  final VoidCallback onCobaLagi;
  const GagalView({super.key, required this.pesan, required this.onCobaLagi});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 16),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCobaLagi,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
