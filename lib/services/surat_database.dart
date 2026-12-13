import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/surat_model.dart';

/// Pintu penyimpanan surat buatan sendiri (surat lokal).
///
/// Provider hanya mengenal pintu ini, bukan SQLite-nya langsung.
/// Dengan begitu saat pengujian, pintunya bisa diganti penyimpanan
/// pura-pura di memori tanpa perlu database sungguhan.
abstract class SuratDatabase {
  Future<List<Surat>> ambilSemua();
  Future<void> tambah(Surat surat);
  Future<void> ubah(Surat surat);
  Future<void> hapus(String id);
}

/// Penyimpanan surat lokal memakai SQLite (sqflite), tabel
/// `surat_lokal`, versi database 1.
///
/// Kolomnya sama dengan field surat di JSON pusat, ditambah
/// `lampiran_nama`. Kolom `lampiran_url` berisi alamat file lampiran
/// di folder tetap aplikasi (bukan tautan internet).
class SqfliteSuratDatabase implements SuratDatabase {
  Database? _db;

  Future<Database> get _database async {
    _db ??= await openDatabase(
      p.join(await getDatabasesPath(), 'esurat.db'),
      version: 1,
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
            lampiran_nama TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<List<Surat>> ambilSemua() async {
    final db = await _database;
    final baris = await db.query('surat_lokal', orderBy: 'tanggal DESC');
    return baris.map(Surat.fromMap).toList();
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
