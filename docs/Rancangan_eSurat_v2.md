# Rancangan eSurat v2 — Manajemen & Arsip Surat Masuk Instansi

Mata kuliah: Aplikasi Mobile (DIF61144) & Praktikum Aplikasi Mobile (DIF61145)
Versi ini menggantikan rancangan awal. Isinya sama-sama eSurat, tetapi datanya disamakan, alurnya diperjelas, dan ditambah fitur ambil/unduh surat sebagai PNG atau PDF.

## 1. Ide aplikasi dalam bahasa sederhana

eSurat adalah lemari arsip surat digital di HP.

Ada dua tumpukan surat yang digabung menjadi satu daftar:

1. **Surat dari pusat, diambil dari internet.** Datanya berupa file `surat_masuk.json` di GitHub. Aplikasi hanya membaca file ini, tidak bisa mengubahnya dari HP.
2. **Surat yang dimasukkan pegawai sendiri.** Pegawai mengisi data surat, lalu memfoto suratnya atau memilih file PNG/PDF dari HP. Surat ini tersimpan di HP pegawai itu sendiri (SQLite), jadi tetap ada walaupun aplikasi ditutup dan dibuka lagi.

Pegawai bisa mencari surat, menyaring surat, membuka detailnya, mengubah status surat buatannya sendiri, dan mengambil surat dalam bentuk file PNG atau PDF untuk dibagikan atau dicetak.

## 2. Alur pemakaian

1. Pegawai login dengan email dan kata sandi.
2. Halaman utama menampilkan gabungan surat pusat dan surat buatan sendiri. Surat paling baru tampil paling atas.
3. Pegawai mencari surat dengan kata kunci, atau menekan tombol Filter untuk memilih pengirim, penerima, kategori, status, dan sifat.
4. Pegawai menekan satu surat untuk melihat detail dan gambar/PDF lampirannya. Gambar bisa diperbesar.
5. Pegawai menekan tombol **Tambah Surat**, mengisi formulir, lalu memilih lampiran dengan salah satu cara: foto dengan kamera, pilih gambar PNG/JPG dari galeri, atau pilih file PDF dari penyimpanan HP.
6. Di halaman detail, pegawai bisa menekan **Unduh PDF** atau **Unduh PNG**. Aplikasi membuat satu lembar surat digital A4, lalu pegawai bisa menyimpannya atau membagikannya ke aplikasi lain.
7. Surat buatan sendiri bisa diubah statusnya: **Baru → Diproses → Selesai**. Surat dari pusat tidak bisa diubah atau dihapus, karena itu arsip pusat.
8. Pegawai membuka Profil untuk melihat jumlah surat, mengubah mode gelap, lalu keluar (logout).

## 3. Halaman aplikasi

| Halaman | Isi dan tugasnya |
|---|---|
| Login | Masuk dengan email dan kata sandi. Pesan salahnya dalam Bahasa Indonesia. |
| Register | Buat akun baru dengan email dan kata sandi. |
| Home | Daftar surat, kotak pencarian, tombol Filter, tombol Tambah Surat, tarik ke bawah untuk memuat ulang. |
| Tambah / Edit Surat | Formulir surat. Dipakai untuk surat baru dan untuk mengubah surat buatan sendiri. |
| Detail Surat | Data lengkap surat, lampiran yang bisa diperbesar, alur status/disposisi, tombol Unduh PDF, tombol Unduh PNG, tombol ubah status/edit khusus surat lokal. |
| Lihat PDF | Menampilkan PDF lampiran atau PDF hasil unduhan sebelum dibagikan/dicetak. |
| Profil | Email pegawai, jumlah total surat, jumlah surat pusat, jumlah surat sendiri, jumlah per status, sakelar mode gelap, tombol logout. |

Halaman utama hanya bisa dibuka setelah login. Pemeriksaannya memakai aliran status login Firebase (`authStateChanges`).

## 4. Data surat

Semua surat, baik dari pusat maupun buatan sendiri, memakai isi yang sama supaya aplikasi tidak bingung.

| Isi | Contoh | Keterangan |
|---|---|---|
| `id` | `API-001` atau `LOC-173...` | Kode unik. `API` berarti dari pusat, `LOC` berarti buatan sendiri di HP. |
| `nomor_surat` | `800/412/BKD/2026` | Nomor resmi surat. Untuk surat buatan sendiri, nomor tidak boleh sama dengan surat lokal lain. |
| `kop_surat` | Badan Kepegawaian dan Pengembangan SDM Provinsi Sumatera Barat | Nama instansi di kepala surat. Terisi otomatis mengikuti pengirim. |
| `pengirim` | Dinas Pendidikan | Dipilih dari daftar 12 instansi, bukan diketik bebas. |
| `penerima` | Dinas Kesehatan | Dipilih dari daftar 12 instansi, tidak boleh sama dengan pengirim. |
| `perihal` | Undangan Rapat Koordinasi PPDB 2026 | Ringkasan isi surat, minimal 10 huruf. |
| `tanggal` | `2026-02-03` | Dipilih dengan kalender, tidak boleh tanggal di masa depan. Di layar ditampilkan dalam format Indonesia, misalnya 3 Februari 2026. |
| `sifat` | Biasa, Penting, Segera | Segera diberi tanda merah, Penting oranye, Biasa abu-abu. |
| `kategori` | Undangan, Permohonan, Laporan, Pemberitahuan, Edaran, Penugasan | Jenis surat. Dipakai juga untuk filter. |
| `status` | Baru, Diproses, Selesai | Keadaan penanganan surat. Surat baru otomatis berstatus Baru. |
| `disposisi` | Sekretaris Daerah, Kepala Dinas, Kepala Badan, Inspektur Daerah, Asisten Perekonomian | Tujuan tindak lanjut surat. |
| `lampiran_url` | Tautan gambar untuk surat pusat; alamat file di HP untuk surat sendiri | Isi lampirannya. |
| `lampiran_tipe` | `gambar` atau `pdf` | Menentukan cara lampiran ditampilkan. Semua surat pusat saat ini bertipe `gambar`. |

Daftar 12 instansi yang dipakai: Sekretariat Daerah, Badan Kepegawaian dan Pengembangan SDM, Dinas Komunikasi dan Informatika, Dinas Pendidikan, Dinas Kesehatan, Dinas Sosial, Dinas Perhubungan, Badan Perencanaan Pembangunan Daerah, Inspektorat Daerah, Dinas Pekerjaan Umum dan Penataan Ruang, Dinas Pertanian, dan Dinas Pariwisata.

### Data dari pusat (internet)

- File: `surat_masuk.json` di GitHub, dibaca dengan HTTP GET.
- Isi saat ini: 30 surat, 12 instansi, tanggal 8 Januari sampai 3 November 2026.
- Aplikasi memeriksa kode jawaban server dan memberi batas waktu tunggu. Jika internet mati atau server gagal, aplikasi menampilkan pesan gagal dan tombol **Coba Lagi**.
- File ini hanya berubah jika pemiliknya mengedit GitHub secara manual. Menambah surat di aplikasi tidak mengubah file ini.

### Data buatan sendiri (di HP)

Disimpan di SQLite, tabel `surat_lokal`, versi database 1. Kolomnya sama dengan isi surat di atas, ditambah `lampiran_nama` untuk nama file asli lampiran.

Aturan simpan lampiran:
- Lampiran wajib ada untuk surat buatan sendiri.
- Jenis yang diterima: PNG, JPG/JPEG, dan PDF. Ukuran maksimal 10 MB.
- File yang dipilih tidak disimpan apa adanya di tempat sementara. File disalin ke folder tetap aplikasi di HP, misalnya `lampiran/LOC-173....jpg` atau `.pdf`. Yang disimpan di SQLite adalah alamat file hasil salinan itu.
- Jika surat lokal dihapus, file lampirannya ikut dihapus setelah masa batalkan (Undo) lewat.

### Pengaturan yang disimpan

`shared_preferences` menyimpan `is_dark_mode` (mode gelap nyala/mati). Pengaturan ini tetap ada setelah aplikasi ditutup.

## 5. Fitur utama

### Cari dan saring

- Pencarian mencari di nomor surat, kop surat, pengirim, penerima, perihal, dan kategori.
- Pencarian menunggu 400 milidetik setelah pegawai berhenti mengetik, supaya aplikasi tidak menyaring berulang-ulang setiap huruf. Ini adalah fitur bonus debounce.
- Tombol Filter membuka pilihan dari bawah layar: sumber surat (Semua, Surat Pusat, Surat Saya), pengirim, penerima, kategori, status, dan sifat.
- Pilihan dari kelompok yang berbeda digabung dengan aturan DAN. Contoh: pengirim Dinas Pendidikan DAN status Baru berarti hanya surat dari Dinas Pendidikan yang masih Baru.
- Filter yang sedang aktif tampil sebagai tanda kecil yang bisa dihapus satu-satu, dan ada tombol **Reset Filter**.
- Daftar diurutkan dari tanggal paling baru ke paling lama.

### Empat keadaan tampilan

- **Memuat:** lingkaran memuat saat mengambil data dari internet.
- **Ada data:** daftar kartu surat. Setiap kartu berisi gambar kecil lampiran, nomor surat, perihal, pengirim → penerima, tanggal, tanda sifat, tanda status, dan tanda sumber (Pusat atau Saya).
- **Kosong:** pesan yang berbeda untuk hasil pencarian kosong, hasil filter kosong, dan data memang kosong. Ada tombol Reset Filter bila penyebabnya filter/pencarian.
- **Gagal:** pesan gagal memuat, misalnya internet mati, dengan tombol **Coba Lagi**.

### Tambah dan ubah surat

- Tombol tambah berbentuk tombol melayang **+ Tambah Surat**.
- Formulir berisi nomor surat, pengirim, penerima, perihal, tanggal, sifat, kategori, disposisi, dan lampiran. Kop surat terisi otomatis dari pengirim, status surat baru otomatis Baru.
- Lampiran dipilih dengan tiga tombol: **Foto dengan Kamera**, **Pilih Gambar PNG/JPG**, dan **Pilih File PDF**. Setelah dipilih, tampil pratinjau: gambar tampil sebagai gambar, PDF tampil sebagai gambar halaman pertamanya.
- Pemeriksaan isian: nomor surat wajib dan tidak boleh duplikat di surat lokal, pengirim tidak boleh sama dengan penerima, perihal minimal 10 huruf, tanggal tidak boleh di masa depan, lampiran wajib dan maksimal 10 MB. Pesan salahnya spesifik, misalnya "Nomor surat ini sudah dipakai".
- Halaman yang sama dipakai untuk mengedit surat lokal. Saat mengedit, lampiran lama tetap dipakai jika pegawai tidak memilih file baru.

### Detail, status, dan disposisi

- Gambar lampiran bergerak membesar dari kartu ke halaman detail (animasi Hero).
- Lampiran gambar dari pusat dimuat dengan penunjuk proses dan gambar cadangan jika gagal dimuat. Lampiran lokal ditampilkan dari file HP. Lampiran PDF ditampilkan sebagai halaman pertama, lalu ketuk untuk membuka halaman Lihat PDF.
- Lampiran bisa diperbesar dengan cubit/geser (zoom).
- Panel **Alur Disposisi** menampilkan status saat ini dalam tiga langkah (Baru, Diproses, Selesai), tujuan disposisi, sifat, kategori, dan tanggal.
- Khusus surat lokal: tombol **Ubah Status** dan **Edit Surat**. Khusus surat pusat: tampil keterangan "Arsip pusat, tidak bisa diubah".

### Ambil surat sebagai PNG atau PDF

Ini fitur baru yang diminta: pegawai bisa mengambil surat yang tampil di aplikasi menjadi file.

Cara kerjanya dibuat sederhana dan sama untuk semua surat:

1. Aplikasi membuat **satu lembar surat digital ukuran A4**. Isinya: kop surat di atas, nomor dan tanggal, sifat dan status, pengirim → penerima, perihal, kategori dan disposisi, gambar lampiran di tengah, dan catatan kecil di bawah "Diambil dari eSurat pada <tanggal unduh>".
2. Tombol **Unduh PDF** menyimpan lembar itu sebagai PDF, lalu membuka pilihan bagikan/cetak bawaan HP.
3. Tombol **Unduh PNG** mengubah halaman PDF itu menjadi gambar PNG, lalu membuka pilihan bagikan/simpan.

Aturan khusus:
- Jika lampiran surat lokal adalah PDF asli, **Unduh PDF** mengambil file PDF aslinya apa adanya, dan **Unduh PNG** mengambil gambar halaman pertama PDF itu. Jika PDF lebih dari satu halaman, PNG hanya halaman pertama dan aplikasi memberi tahu hal itu.
- Jika lampiran adalah gambar, gambar itu dimasukkan ke lembar A4 di atas.
- Jika surat dari pusat dan internet mati saat mengunduh, aplikasi menampilkan pesan gagal mengunduh lampiran dan menyarankan mencoba lagi saat internet menyala. Data suratnya sendiri tetap bisa dibaca dari daftar yang sudah tampil.
- Nama file hasil unduhan memakai nomor surat yang dibersihkan dari garis miring, misalnya `800-412-BKD-2026.pdf` dan `800-412-BKD-2026.png`.
- Fitur ini tidak mengirim surat ke server mana pun. File dibuat di HP, lalu pegawai sendiri yang memilih mau menyimpannya ke mana atau membagikannya ke siapa.

### Gerakan dan animasi

- Tarik daftar ke bawah untuk memuat ulang data pusat.
- Geser kartu surat lokal ke samping untuk menghapus, lalu muncul tombol **Urungkan** selama beberapa detik.
- Animasi Hero pada lampiran dari daftar ke detail.
- Panel Alur Disposisi membuka dan menutup dengan animasi perpindahan halus.

### Mode gelap

Sakelar mode gelap ada di Profil dan tersimpan, jadi pilihan pegawai tetap dipakai saat aplikasi dibuka lagi.

## 6. Paket yang dipakai

| Paket | Gunanya dalam bahasa sederhana |
|---|---|
| `provider` | Mengatur data bersama supaya daftar, filter, dan statistik selalu sama di semua halaman. |
| `http` | Mengambil file JSON dari GitHub. |
| `sqflite` + `path` | Menyimpan surat buatan sendiri di HP. |
| `path_provider` | Menemukan folder tetap di HP untuk menyimpan file lampiran dan hasil unduhan. |
| `shared_preferences` | Menyimpan pilihan mode gelap. |
| `firebase_core` + `firebase_auth` | Login dan daftar akun. |
| `image_picker` | Memfoto surat dengan kamera dan memilih gambar dari galeri. |
| `file_picker` | Memilih file PDF atau PNG/JPG dari penyimpanan HP. |
| `pdf` | Membuat lembar surat digital A4. |
| `printing` | Menampilkan PDF, membagikan/mencetak PDF, dan mengubah halaman PDF menjadi PNG. |
| `share_plus` | Membagikan file PNG hasil unduhan ke aplikasi lain. |
| `intl` | Menampilkan tanggal dalam format Indonesia. |

Aset wajib tetap ada: logo aplikasi di `assets/images/logo_esurat.png` dan huruf kustom Plus Jakarta Sans (keputusan desain final 5 Des 2026; syarat W2 hanya mewajibkan satu font kustom, nama font bebas). Serif untuk kop surat dan mono untuk nomor surat adalah tambahan di atas syarat minimal.

## 7. Susunan file kode

```text
lib/
  main.dart                  # mulai Firebase, pasang Provider, penjaga login
  constants.dart             # daftar 12 instansi, kategori, status, sifat, disposisi
  models/
    surat_model.dart         # bentuk data surat, dari JSON dan dari SQLite
  services/
    auth_service.dart        # login, daftar, keluar, pesan salah Bahasa Indonesia
    surat_api_service.dart   # ambil JSON dari GitHub, periksa jawaban, batas waktu
    database_helper.dart     # simpan, baca, ubah, hapus surat lokal
    lampiran_service.dart    # salin file lampiran ke folder tetap, hapus file
    surat_export_service.dart# buat PDF A4, ubah PDF jadi PNG, bagikan file
  providers/
    surat_provider.dart      # gabung surat pusat + lokal, cari, saring, urut, ubah status
    theme_provider.dart      # mode gelap
  pages/
    login_page.dart
    register_page.dart
    home_page.dart
    upload_surat_page.dart   # tambah dan edit surat
    detail_surat_page.dart
    pdf_preview_page.dart    # lihat PDF
    profile_page.dart
  widgets/
    surat_card.dart
    state_views.dart         # tampilan memuat, kosong, gagal
    filter_sheet.dart        # pilihan filter dari bawah layar
test/
  surat_model_test.dart
  surat_provider_test.dart
  surat_export_test.dart     # PDF hasil buat tidak kosong dan diawali tanda PDF
  home_page_test.dart
```

`SuratProvider` menerima layanan API dan database lewat pintu masuknya (constructor), bukan membuat sendiri di dalam. Dengan begitu, saat pengujian, layanan aslinya bisa diganti data pura-pura tanpa internet.

## 8. Pengujian

Minimal tiga pengujian yang lulus, semuanya tanpa internet asli:

1. **Uji model:** data JSON dan data SQLite berubah menjadi surat dengan isi yang benar, termasuk `lampiran_tipe`.
2. **Uji provider:** dengan data pura-pura, pencarian menemukan surat berdasarkan nomor dan kop, filter pengirim/penerima/kategori/status bekerja, dan urutan tanggal terbaru dulu benar.
3. **Uji buat PDF:** hasil buat PDF tidak kosong dan diawali tanda file PDF.
4. **Uji tampilan Home:** daftar surat tampil saat ada data, dan tombol Coba Lagi tampil saat gagal memuat.

Selain itu, `flutter analyze` harus bersih tanpa error.

## 9. Identitas proyek

- Judul tema M1: Manajemen & Arsip Surat Masuk Instansi.
- Nama lengkap: Jiyad Rifqi Pasaribu.
- NIM: 2411533003. Empat digit terakhirnya: **3003**.
- Nama panggilan untuk alamat aplikasi: `jiyad`.
- Nama aplikasi di HP: `eSurat 3003`.
- Nama proyek Flutter: `esurat_3003`.
- Perintah buat proyek: `flutter create --org dev.appmob.jiyad esurat_3003`.
- Alamat aplikasi (applicationId): `dev.appmob.jiyad.esurat_3003`.
- Repositori proyek GitHub: `JiyadR/eSurat_AplikasiMobile_Jiyad_2411533003` (sudah dibuat, terverifikasi 1 Des 2026; saat dicek masih kosong dan perlu commit awal).
- Repositori API GitHub: `JiyadR/esurat-api`, berisi `surat_masuk.json` yang bisa dibaca aplikasi tanpa login.
- Link repositori untuk M2: `https://github.com/JiyadR/eSurat_AplikasiMobile_Jiyad_2411533003`.
- URL API untuk M2: `https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json`.
- Nama file pengumpulan M3 nanti: `AppMob-UAS-2411533003-JiyadRifqiPasaribu.apk`, `AppMob-UAS-2411533003-JiyadRifqiPasaribu-source.zip`, dan `AppMob-UAS-2411533003-JiyadRifqiPasaribu.pdf`.

## 10. Jadwal dan catatan perubahan Git

M2 jatuh 2 Desember 2026 dan hanya meminta link repositori serta URL API. Pekerjaan malam ini: buat repositori Public, unggah `surat_masuk.json`, tes URL raw-nya, isi spreadsheet M2, lalu buat proyek Flutter dengan nama final.

Urutan commit yang direncanakan, masing-masing kecil dan jelas:

1. `init: setup proyek esurat dan aset font logo`
2. `docs(api): tambah dataset surat_masuk.json`
3. `feat(model): buat Surat dan konstanta instansi`
4. `feat(auth): tambah login register dan penjaga login`
5. `feat(api): buat layanan ambil surat dari GitHub`
6. `feat(provider): gabung surat pusat dan lokal, cari dan saring`
7. `feat(ui): bangun Home dengan empat keadaan tampilan`
8. `feat(detail): tambah detail, Hero, dan alur disposisi`
9. `feat(db): buat database surat lokal`
10. `feat(upload): tambah formulir surat dan pilih lampiran kamera galeri PDF`
11. `feat(lampiran): salin lampiran ke folder tetap aplikasi`
12. `feat(export): tambah unduh surat sebagai PDF dan PNG`
13. `feat(status): ubah status disposisi dan edit surat lokal`
14. `feat(profile): tambah statistik dan mode gelap`
15. `test: tambah uji model provider export dan Home`
16. `fix: rapikan hasil flutter analyze`
17. `chore(release): ikon, tanda tangan APK, dan izin internet`

Commit dibuat bertahap pada minimal tiga minggu berbeda sesuai ketentuan, bukan satu commit besar di akhir.

## 11. Skenario demo ujian lisan

1. Login dengan akun uji.
2. Daftar surat dari pusat tampil. Cari nomor surat, lalu saring berdasarkan pengirim dan status.
3. Buka satu surat: tunjukkan animasi Hero, lampiran, dan alur disposisi.
4. Tekan Unduh PDF, tunjukkan lembar surat A4 yang terbentuk. Tekan Unduh PNG, tunjukkan gambarnya.
5. Tambah satu surat baru: isi data, foto suratnya atau pilih file PDF, simpan. Ubah statusnya menjadi Diproses.
6. Tutup paksa aplikasi, buka lagi: surat baru tetap ada.
7. Matikan internet, tarik daftar ke bawah: tampil pesan gagal dan tombol Coba Lagi.
8. Buka Profil, tunjukkan statistik dan mode gelap, lalu logout.

Siapkan juga video demo cadangan maksimal 3 menit mengikuti urutan yang sama untuk pengumpulan final.

## 12. Pemenuhan ketentuan dosen

| Kode | Cara eSurat memenuhinya |
|---|---|
| W1 Navigasi | Login, Home, Tambah/Edit, Detail, Lihat PDF, Profil. Data surat dikirim ke Detail sebagai objek. |
| W2 Daftar dan gambar | `ListView.builder`, gambar internet dengan penunjuk proses dan cadangan gagal, logo lokal, huruf kustom Plus Jakarta Sans. Lampiran PDF ditampilkan sebagai gambar halaman pertama. |
| W3 Provider | `SuratProvider` dipakai di Home, Detail, dan Profil. |
| W4 REST API | Model `fromJson`, layanan HTTP terpisah, periksa kode jawaban, batas waktu, empat keadaan tampilan. |
| W5 Simpan lokal | Mode gelap di `shared_preferences`; surat lokal di SQLite dengan tambah, tampil, ubah, hapus, dan bertahan setelah aplikasi ditutup. |
| W6 Animasi dan gerakan | Hero lampiran, animasi panel alur disposisi, tarik untuk memuat ulang, geser untuk menghapus. |
| W7 Firebase Auth | Daftar, login, keluar, pesan salah Bahasa Indonesia, halaman utama hanya setelah login. |
| W8 Pengujian | Uji model, provider, buat PDF, dan tampilan Home memakai data pura-pura. |
| W9 APK rilis | APK ditandatangani kunci sendiri, nama dan ikon sendiri, izin internet, diuji terpasang di HP. |
| W10 Identitas | Nama proyek, alamat aplikasi, dan nama tampil memakai nama panggilan dan 4 digit NIM. |
| Bonus | Pencarian dengan jeda 400 milidetik. Unduh PNG/PDF bukan bonus resmi dosen, tetapi menambah kegunaan dan kualitas tampilan. |

## 13. Batasan yang disadari

- Surat buatan sendiri hanya ada di HP itu. Menghapus aplikasi akan menghapus surat lokal dan lampirannya.
- Surat pusat tidak bisa diubah dari aplikasi. Mengubahnya berarti mengedit file JSON di GitHub.
- PNG dari PDF hanya mengambil halaman pertama. PDF banyak halaman tetap bisa diambil utuh sebagai PDF.
- Gambar surat pusat saat ini adalah foto ilustrasi dokumen, bukan scan isi suratnya. Jika nanti ingin lebih meyakinkan, gambar scan buatan sendiri bisa ditaruh di repositori yang sama dan alamat gambarnya diganti, tanpa mengubah kode aplikasi.
