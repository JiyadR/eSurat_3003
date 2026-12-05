# Checklist M2 eSurat — Rabu, 2 Desember 2026

Sumber: PDF ketentuan Tugas Proyek Akhir Aplikasi Mobile (DIF61144) & Praktikum Aplikasi Mobile (DIF61145), bagian milestone.

## Yang wajib untuk M2

Menurut PDF ketentuan, M2 Progres pada 2 Desember 2026 hanya meminta dua hal, diisi di spreadsheet Pendaftaran Tema Proyek yang sama dengan pendaftaran tema M1:

1. **Link repositori** — alamat repositori Git proyekmu.
2. **URL API** — alamat data JSON yang akan dibaca aplikasi.

Tidak ada pengumpulan APK, laporan, atau kode lengkap untuk M2. Itu semua untuk M3 Final nanti. Jadi pekerjaan M2 pada dasarnya: pastikan repositorinya ada, pastikan URL API-nya hidup, lalu tempel dua link itu ke spreadsheet.

## Status persiapan kita

Sudah siap dan terverifikasi pada 1 Desember 2026 malam:

- Tema eSurat sudah dirancang, termasuk rancangan v2.
- File data `surat_masuk.json` sudah jadi: 30 surat, 12 instansi, 13 isi per surat, dan sudah dicek tidak rusak.
- Penjelasan alur fitur dan bahan jawaban ujian lisan sudah ditulis.
- Identitas proyek sudah terisi: Jiyad Rifqi Pasaribu, NIM 2411533003 (4 digit terakhir 3003), nama panggilan `jiyad`, username GitHub `JiyadR`.
- Repositori proyek sudah dibuat: `https://github.com/JiyadR/eSurat_AplikasiMobile_Jiyad_2411533003`. Saat dicek, repositori ini masih kosong, belum ada commit.
- URL API sudah hidup dan terverifikasi: `https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json` menampilkan 30 surat API-001 sampai API-030, masing-masing 13 isi termasuk `lampiran_tipe: "gambar"`, tanggal 8 Januari sampai 3 November 2026. Isinya sama dengan file lokal terakhir.

Belum siap:

- Link repositori dan URL API belum diisi ke spreadsheet M2.
- Repositori proyek masih kosong. Secara aturan M2 link-nya sudah bisa diisi, tetapi sebagai bukti progres sebaiknya malam ini juga diisi commit awal: README, dokumen rancangan, lalu proyek Flutter awal.

## Langkah malam ini, berurutan

### 1. Identitas proyek (sudah terisi)

- Nama lengkap: Jiyad Rifqi Pasaribu.
- NIM: 2411533003, empat digit terakhir **3003**.
- Nama panggilan: `jiyad`.
- Nama proyek Flutter: `esurat_3003`.
- Nama aplikasi di HP: `eSurat 3003`.
- Perintah buat proyek nanti: `flutter create --org dev.appmob.jiyad esurat_3003`.
- Alamat aplikasi: `dev.appmob.jiyad.esurat_3003`.

### 2. Repositori proyek (sudah dibuat, masih kosong)

Repositori proyeknya adalah:

```text
https://github.com/JiyadR/eSurat_AplikasiMobile_Jiyad_2411533003
```

Saat dicek pada 1 Desember 2026 malam, repositori ini tampil kosong. Artinya belum ada file dan belum ada commit di dalamnya. Link-nya sudah sah untuk diisi ke spreadsheet M2, tetapi malam ini sebaiknya repositori ini diisi commit awal supaya terlihat sebagai progres sungguhan. Paket awalnya sudah disiapkan terpisah: README, dokumen rancangan, dan langkah membuat proyek Flutter di dalam repositori ini.

File JSON-nya berada di repositori API terpisah, `JiyadR/esurat-api`, dan alamat raw-nya bisa dibuka tanpa login. Itu syarat penting supaya aplikasi bisa membaca datanya. Isi JSON hanya surat contoh, bukan data pribadi, jadi aman dibuka publik.

### 3. URL API (sudah hidup dan terverifikasi)

URL API finalnya adalah:

```text
https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json
```

Hasil pengecekan: alamat ini menampilkan JSON berisi 30 surat, API-001 sampai API-030, masing-masing 13 isi termasuk `lampiran_tipe`, dengan tanggal 8 Januari sampai 3 November 2026. Alamat yang sama persis ini yang dipakai di spreadsheet M2 dan nanti di kode aplikasi.

### 4. Isi spreadsheet M2

Di spreadsheet Pendaftaran Tema Proyek yang sama, isi:

| Kolom | Isi |
|---|---|
| Link repositori | `https://github.com/JiyadR/eSurat_AplikasiMobile_Jiyad_2411533003` |
| URL API | `https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json` |

Setelah mengisi, klik dua link itu sekali lagi dari spreadsheet untuk memastikan tidak ada salah ketik.

### 5. Mulai catatan perubahan Git

Ketentuan keseluruhan proyek meminta minimal 15 commit yang tersebar dalam minimal 3 minggu berbeda. Itu bukan syarat khusus M2, tetapi repositori M2 adalah awal buktinya. Karena repositori proyek saat ini masih kosong, commit awal malam ini sebaiknya:

```text
docs: tambah README dan rancangan eSurat v2
```

lalu commit berikutnya:

```text
init: setup proyek esurat_3003 dan aset font logo
```

Commit setelahnya mengikuti urutan di rancangan v2: model data, login, layanan API, daftar surat, dan seterusnya. Jangan menumpuk semua commit di akhir.

## Yang tidak perlu dikejar untuk M2

- APK rilis: untuk M3.
- Laporan PDF maksimal 10 halaman: untuk M3.
- Video demo: untuk M3.
- Semua fitur selesai: tidak dituntut di M2. M2 hanya meminta link repositori dan URL API sebagai bukti progres.

## Ringkasan satu kalimat

M2 selesai kalau spreadsheet sudah berisi link repositori yang bisa dibuka dan URL API yang menampilkan 30 surat saat dibuka di browser.
