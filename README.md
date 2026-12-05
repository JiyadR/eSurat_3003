# eSurat 3003 — Manajemen & Arsip Surat Masuk Instansi

Aplikasi Flutter untuk Proyek Akhir Aplikasi Mobile (DIF61144) dan Praktikum Aplikasi Mobile (DIF61145).

eSurat adalah aplikasi arsip surat masuk instansi. Aplikasi menggabungkan dua sumber surat menjadi satu daftar:

1. **Surat pusat** yang dibaca dari REST API berupa file JSON di GitHub.
2. **Surat buatan pegawai sendiri** yang dimasukkan lewat formulir, dilengkapi foto atau file PDF suratnya, lalu tersimpan di HP dengan SQLite.

Pegawai dapat mencari dan menyaring surat, membuka detail dan lampirannya, mengubah status surat buatannya sendiri dari Baru ke Diproses lalu Selesai, serta mengambil surat sebagai file PDF atau PNG berkop resmi.

## Identitas

- Nama: Jiyad Rifqi Pasaribu
- NIM: 2411533003
- Nama aplikasi: eSurat 3003
- Nama proyek Flutter: `esurat_3003`
- Application ID: `dev.appmob.jiyad.esurat_3003`

## Sumber data

URL API surat pusat:

```text
https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json
```

Data berisi 30 surat masuk dari 12 instansi pemerintah daerah Provinsi Sumatera Barat, tanggal 8 Januari sampai 3 November 2026.

## Fitur utama

- Login dan register dengan Firebase Authentication.
- Daftar surat gabungan dari API dan SQLite, terurut dari yang paling baru.
- Pencarian dengan jeda pengetikan dan filter berdasarkan sumber, pengirim, penerima, kategori, status, dan sifat.
- Detail surat dengan lampiran yang dapat diperbesar, halaman lihat PDF, dan panel alur disposisi.
- Tambah dan edit surat lokal dengan lampiran dari kamera, gambar PNG/JPG, atau file PDF.
- Ubah status surat lokal: Baru → Diproses → Selesai.
- Unduh surat sebagai PDF atau PNG dalam format lembar A4 berkop.
- Hapus surat lokal dengan geser dan tombol urungkan.
- Profil berisi statistik surat per status dan mode gelap yang tersimpan.

## Dokumentasi

- [Rancangan eSurat v2](docs/Rancangan_eSurat_v2.md)
- [Alur Fitur eSurat](docs/Alur_Fitur_eSurat.md)
- [Checklist M2](docs/Checklist_M2_eSurat.md)
- [Identitas Proyek](docs/Identitas_Proyek_eSurat.md)
- [Panduan Tahap 1–2](docs/README_TAHAP1-2.md)

## Status

Milestone M2 (2 Desember 2026): repositori proyek dan URL API didaftarkan di spreadsheet Pendaftaran Tema Proyek. Pengembangan fitur mengikuti rancangan v2 dengan commit bertahap.

Progres M3:

- Tahap 1–2 (kerangka aplikasi + daftar surat dari API): kode `lib/` dan `test/` sudah ditambahkan ke repositori ini. Kode disusun mengikuti Rancangan v2 dan alamat API di `lib/constants.dart` sama persis dengan URL API final di atas. Pemeriksaan pertama (`flutter analyze` dan `flutter test`) dilakukan di laptop pengembang; hasil screenshot aplikasi menyusul sebagai bukti tahap ini.
- Tahap 3–6 (surat lokal SQLite, kelola surat, unduh PDF/PNG, statistik dan rilis): mengikuti `docs/` dan rancangan v2, dikerjakan bertahap.
