import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/surat_model.dart';

/// Pintu penyimpanan surat buatan sendiri (surat lokal).
///
/// Provider hanya mengenal pintu ini, bukan SQLite-nya langsung.
/// Dengan begitu saat pengujian, pintunya bisa diganti penyimpanan
/// pura-pura di memori tanpa perlu database sungguhan.
abstract class SuratDatabase {
  /// Hanya surat lokal milik akun [pemilikUid] yang sedang login.
  Future<List<Surat>> ambilMilik(String pemilikUid);

  /// Surat lama sebelum ada kolom pemilik diberikan ke akun yang
  /// pertama membuka aplikasi setelah pembaruan ini.
  Future<void> klaimSuratLama(String pemilikUid);
  Future<void> tambah(Surat surat);
  Future<void> ubah(Surat surat);
  Future<void> hapus(String id);
}

/// Penyimpanan surat lokal memakai SQLite (sqflite), tabel
/// `surat_lokal`, versi database 2.
///
/// Kolomnya sama dengan field surat di JSON pusat, ditambah
/// `lampiran_nama` dan `pemilik_uid`. Kolom pemilik berisi UID
/// Firebase, sehingga surat unggahan satu akun tidak tampil di akun lain. Kolom `lampiran_url` berisi alamat file lampiran
/// di folder tetap aplikasi (bukan tautan internet).
class SqfliteSuratDatabase implements SuratDatabase {
  Database? _db;

  Future<Database> get _database async {
    _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'esurat.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE surat_lokal (
            id TEXT PRIMARY KEY,
            nomor_surat TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            pengirim TEXT NOT NULL,
            penerima TEXT NOT NULL,
            perihal TEXT NOT NULL,
            kategori TEXT NOT NULL,
            sifat TEXT NOT NULL,
            status TEXT NOT NULL,
            disposisi TEXT NOT NULL,
            kop_surat TEXT NOT NULL,
            lampiran_url TEXT NOT NULL,
            lampiran_tipe TEXT NOT NULL,
            lampiran_nama TEXT NOT NULL DEFAULT '',
            pemilik_uid TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE surat_lokal ADD COLUMN pemilik_uid TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
    return _db!;
  }

  @override
  Future<List<Surat>> ambilMilik(String pemilikUid) async {
    final db = await _database;
    final baris = await db.query(
      'surat_lokal',
      where: 'pemilik_uid = ?',
      whereArgs: [pemilikUid],
      orderBy: 'tanggal DESC',
    );
    return baris.map(Surat.fromMap).toList();
  }

  @override
  Future<void> klaimSuratLama(String pemilikUid) async {
    final db = await _database;
    await db.update(
      'surat_lokal',
      {'pemilik_uid': pemilikUid},
      where: "pemilik_uid = ''",
    );
  }

  @override
  Future<void> tambah(Surat surat) async {
    final db = await _database;
    await db.insert('surat_lokal', surat.toMap());
  }

  @override
  Future<void> ubah(Surat surat) async {
    final db = await _database;
    await db.update(
      'surat_lokal',
      surat.toMap(),
      where: 'id = ?',
      whereArgs: [surat.id],
    );
  }

  @override
  Future<void> hapus(String id) async {
    final db = await _database;
    await db.delete('surat_lokal', where: 'id = ?', whereArgs: [id]);
  }
}
