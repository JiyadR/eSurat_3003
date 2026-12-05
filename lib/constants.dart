// Daftar tetap eSurat, diambil dari isi surat_masuk.json (30 surat pusat).
const List<String> daftarInstansi = [
  'Badan Kepegawaian dan Pengembangan SDM',
  'Badan Perencanaan Pembangunan Daerah',
  'Dinas Kesehatan',
  'Dinas Komunikasi dan Informatika',
  'Dinas Pariwisata',
  'Dinas Pekerjaan Umum dan Penataan Ruang',
  'Dinas Pendidikan',
  'Dinas Perhubungan',
  'Dinas Pertanian',
  'Dinas Sosial',
  'Inspektorat Daerah',
  'Sekretariat Daerah',
];

const List<String> daftarKategori = [
  'Edaran',
  'Laporan',
  'Pemberitahuan',
  'Penugasan',
  'Permohonan',
  'Undangan',
];

const List<String> daftarSifat = ['Biasa', 'Penting', 'Segera'];

const List<String> daftarStatus = ['Baru', 'Diproses', 'Selesai'];

const List<String> daftarDisposisi = [
  'Asisten Perekonomian',
  'Inspektur Daerah',
  'Kepala Badan',
  'Kepala Dinas',
  'Sekretaris Daerah',
];

/// Alamat data surat pusat (arsip bersama, hanya bisa dibaca aplikasi).
const String urlApiSurat =
    'https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json';
