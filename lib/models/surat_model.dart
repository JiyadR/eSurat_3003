/// Bentuk data satu surat masuk.
///
/// Field-nya mengikuti surat_masuk.json (13 field). Field [sumber]
/// membedakan surat dari arsip pusat (API) dan surat unggahan sendiri
/// (Lokal, disimpan di SQLite). [lampiranNama] hanya dipakai surat
/// lokal: nama file asli lampiran sebelum disalin ke folder aplikasi.
class Surat {
  final String id;
  final String nomorSurat;
  final String tanggal; // format yyyy-MM-dd
  final String pengirim;
  final String penerima;
  final String perihal;
  final String kategori;
  final String sifat;
  final String status;
  final String disposisi;
  final String kopSurat;
  final String lampiranUrl;
  final String lampiranTipe; // 'gambar' atau 'pdf'
  final String sumber; // 'API' atau 'Lokal'
  final String lampiranNama; // nama file asli, khusus surat lokal
  final String pemilikUid; // UID Firebase pemilik surat lokal

  const Surat({
    required this.id,
    required this.nomorSurat,
    required this.tanggal,
    required this.pengirim,
    required this.penerima,
    required this.perihal,
    required this.kategori,
    required this.sifat,
    required this.status,
    required this.disposisi,
    required this.kopSurat,
    required this.lampiranUrl,
    required this.lampiranTipe,
    this.sumber = 'API',
    this.lampiranNama = '',
    this.pemilikUid = '',
  });

  /// True bila surat ini buatan sendiri (tersimpan di SQLite HP).
  bool get lokal => sumber == 'Lokal';

  /// Membuat Surat dari satu baris JSON surat_masuk.json.
  factory Surat.fromJson(Map<String, dynamic> json) {
    return Surat(
      id: json['id'] as String? ?? '',
      nomorSurat: json['nomor_surat'] as String? ?? '',
      tanggal: json['tanggal'] as String? ?? '',
      pengirim: json['pengirim'] as String? ?? '',
      penerima: json['penerima'] as String? ?? '',
      perihal: json['perihal'] as String? ?? '',
      kategori: json['kategori'] as String? ?? '',
      sifat: json['sifat'] as String? ?? '',
      status: json['status'] as String? ?? '',
      disposisi: json['disposisi'] as String? ?? '',
      kopSurat: json['kop_surat'] as String? ?? '',
      lampiranUrl: json['lampiran_url'] as String? ?? '',
      lampiranTipe: json['lampiran_tipe'] as String? ?? 'gambar',
      sumber: 'API',
    );
  }

  /// Membuat Surat dari satu baris tabel SQLite `surat_lokal`.
  /// Nama kolomnya sama dengan nama field JSON, ditambah lampiran_nama.
  factory Surat.fromMap(Map<String, dynamic> map) {
    return Surat(
      id: map['id'] as String? ?? '',
      nomorSurat: map['nomor_surat'] as String? ?? '',
      tanggal: map['tanggal'] as String? ?? '',
      pengirim: map['pengirim'] as String? ?? '',
      penerima: map['penerima'] as String? ?? '',
      perihal: map['perihal'] as String? ?? '',
      kategori: map['kategori'] as String? ?? '',
      sifat: map['sifat'] as String? ?? '',
      status: map['status'] as String? ?? '',
      disposisi: map['disposisi'] as String? ?? '',
      kopSurat: map['kop_surat'] as String? ?? '',
      lampiranUrl: map['lampiran_url'] as String? ?? '',
      lampiranTipe: map['lampiran_tipe'] as String? ?? 'gambar',
      sumber: 'Lokal',
      lampiranNama: map['lampiran_nama'] as String? ?? '',
      pemilikUid: map['pemilik_uid'] as String? ?? '',
    );
  }

  /// Mengubah Surat menjadi baris tabel SQLite `surat_lokal`.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nomor_surat': nomorSurat,
      'tanggal': tanggal,
      'pengirim': pengirim,
      'penerima': penerima,
      'perihal': perihal,
      'kategori': kategori,
      'sifat': sifat,
      'status': status,
      'disposisi': disposisi,
      'kop_surat': kopSurat,
      'lampiran_url': lampiranUrl,
      'lampiran_tipe': lampiranTipe,
      'lampiran_nama': lampiranNama,
      'pemilik_uid': pemilikUid,
    };
  }

  /// Salinan surat dengan sebagian field diganti (dipakai saat edit
  /// dan saat status berubah).
  Surat copyWith({
    String? nomorSurat,
    String? tanggal,
    String? pengirim,
    String? penerima,
    String? perihal,
    String? kategori,
    String? sifat,
    String? status,
    String? disposisi,
    String? kopSurat,
    String? lampiranUrl,
    String? lampiranTipe,
    String? lampiranNama,
    String? pemilikUid,
  }) {
    return Surat(
      id: id,
      nomorSurat: nomorSurat ?? this.nomorSurat,
      tanggal: tanggal ?? this.tanggal,
      pengirim: pengirim ?? this.pengirim,
      penerima: penerima ?? this.penerima,
      perihal: perihal ?? this.perihal,
      kategori: kategori ?? this.kategori,
      sifat: sifat ?? this.sifat,
      status: status ?? this.status,
      disposisi: disposisi ?? this.disposisi,
      kopSurat: kopSurat ?? this.kopSurat,
      lampiranUrl: lampiranUrl ?? this.lampiranUrl,
      lampiranTipe: lampiranTipe ?? this.lampiranTipe,
      sumber: sumber,
      lampiranNama: lampiranNama ?? this.lampiranNama,
      pemilikUid: pemilikUid ?? this.pemilikUid,
    );
  }

  /// Tanggal sebagai DateTime untuk pengurutan dan tampilan.
  DateTime get tanggalDate =>
      DateTime.tryParse(tanggal) ?? DateTime.fromMillisecondsSinceEpoch(0);
}
