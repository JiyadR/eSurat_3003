import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pintu pengelolaan file lampiran surat lokal.
///
/// File yang dipilih pegawai (foto kamera, gambar, atau PDF) tidak
/// disimpan apa adanya di tempat sementara: file disalin ke folder
/// tetap aplikasi, misalnya `lampiran/LOC-173....jpg`, dan yang
/// disimpan di SQLite adalah alamat hasil salinan itu. Dengan begitu
/// lampiran tetap ada walaupun file aslinya di galeri dihapus.
abstract class LampiranService {
  /// Menyalin [berkas] ke folder tetap aplikasi dengan nama
  /// `<idSurat>.<ekstensi>`, lalu mengembalikan alamat file salinan.
  Future<String> simpan(File berkas, String idSurat, String ekstensi);

  /// Menghapus file lampiran di [alamat] bila masih ada.
  Future<void> hapus(String alamat);
}

class LampiranServiceHp implements LampiranService {
  Future<Directory> get _folderLampiran async {
    final dokumen = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dokumen.path, 'lampiran'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return folder;
  }

  @override
  Future<String> simpan(File berkas, String idSurat, String ekstensi) async {
    final folder = await _folderLampiran;
    final tujuan = File(p.join(folder.path, '$idSurat.$ekstensi'));
    await berkas.copy(tujuan.path);
    return tujuan.path;
  }

  @override
  Future<void> hapus(String alamat) async {
    if (alamat.isEmpty) return;
    final berkas = File(alamat);
    if (await berkas.exists()) {
      await berkas.delete();
    }
  }
}
