/// Bentuk data satu surat masuk.
///
/// Field-nya mengikuti surat_masuk.json (13 field). Field [sumber]
/// membedakan surat dari arsip pusat (API) dan surat unggahan sendiri
/// (Lokal, disimpan di SQLite pada tahap berikutnya).
class Surat {
  final String id;
  final String nomorSurat;
  final String tanggal; // format yyyy-MM-dd dari JSON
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
  });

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

  /// Tanggal sebagai DateTime untuk pengurutan dan tampilan.
  DateTime get tanggalDate =>
      DateTime.tryParse(tanggal) ?? DateTime.fromMillisecondsSinceEpoch(0);
}
