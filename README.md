# eSurat 3003

eSurat 3003 adalah aplikasi Flutter untuk mengelola dan mengarsipkan surat
masuk instansi. Aplikasi ini menggabungkan dua sumber surat dalam satu daftar:

- **Surat pusat** yang diambil dari REST API JSON dan bersifat hanya-baca.
- **Surat lokal** yang dibuat pengguna, disimpan di SQLite pada perangkat,
  dan hanya terlihat oleh akun Firebase yang membuatnya.

Aplikasi ini dibuat sebagai Tugas Besar/Proyek Akhir Aplikasi Mobile
(DIF61144) dan Praktikum Aplikasi Mobile (DIF61145).

- Nama aplikasi: **eSurat 3003**
- Nama proyek Flutter: `esurat_3003`
- Application ID Android: `dev.appmob.jiyad.esurat_3003`
- Mahasiswa: Jiyad Rifqi Pasaribu
- NIM: 2411533003
- Repositori: https://github.com/JiyadR/eSurat_3003
- API surat pusat: https://raw.githubusercontent.com/JiyadR/esurat-api/refs/heads/main/surat_masuk.json

## Kegunaan

eSurat membantu pengguna melihat arsip surat masuk secara terpusat tanpa
harus membuka berkas satu per satu. Surat dari pusat dapat dicari, disaring,
dibaca detailnya, dilihat lampirannya, dan diunduh sebagai PDF atau PNG.
Pengguna juga dapat menambahkan suratnya sendiri dari kamera atau berkas,
lalu mengubah status dan mengelolanya secara lokal di perangkat.

Analogi sederhananya: surat pusat seperti arsip resmi kantor yang dapat
dibaca semua pengguna, sedangkan surat lokal seperti laci pribadi pemilik
akun di HP-nya.

## Fitur

### Akun

- Daftar dan masuk menggunakan Firebase Authentication email dan kata sandi.
- Nama lengkap akun disimpan sebagai nama tampilan Firebase.
- Sapaan di Beranda dan halaman Profil mengikuti akun yang sedang masuk.
- Sesi masuk tersimpan setelah aplikasi ditutup dan dibuka kembali.
- Pesan kesalahan autentikasi ditampilkan dalam Bahasa Indonesia.
- Keluar akun dari halaman Profil.

### Daftar surat

- Menggabungkan 30 surat pusat dari REST API dengan surat lokal pengguna.
- Kepala agenda berisi sapaan akun, tanggal, strip kalender, dan ringkasan
  jumlah surat.
- Kepala agenda menyusut saat daftar digulir, sedangkan pencarian dan
  tombol filter tetap terlihat.
- Pencarian surat dengan debounce.
- Filter berdasarkan kategori, sifat, status, sumber, dan rentang tanggal.
- Chip filter aktif yang dapat dihapus satu per satu.
- Tarik daftar ke bawah untuk menyegarkan data.
- Keadaan memuat, data tersedia, data kosong, dan gagal memuat dilengkapi
  tombol Coba Lagi.

### Detail dan lampiran

- Animasi Hero avatar instansi dari kartu surat ke halaman Detail.
- Informasi lengkap surat, termasuk nomor, pengirim, penerima, perihal,
  tanggal, kategori, sifat, status, dan kop surat.
- Panel Alur Disposisi yang dapat dibuka dan ditutup dengan animasi:
  Baru, Diproses, lalu Selesai.
- Lampiran gambar dapat dibuka layar penuh, diperbesar, dan digeser.
- Lampiran PDF menampilkan pratinjau halaman pertama dan dapat dibuka
  secara penuh.
- Surat dapat disimpan sebagai PDF atau PNG dengan nama berkas mengikuti
  nomor surat.
- PDF asli diunduh apa adanya. PNG dari PDF asli berisi halaman pertama.

### Surat lokal

- Tambah dan edit surat melalui formulir tiga langkah: Data Surat,
  Lampiran, dan Ringkasan.
- Lampiran dapat berasal dari kamera, gambar PNG/JPG/JPEG, atau PDF,
  dengan ukuran maksimal 10 MB.
- Validasi isian, termasuk penolakan nomor surat yang sudah digunakan.
- Surat lokal disimpan persisten di SQLite dan tetap tampil saat internet
  mati.
- Surat lokal terikat pada UID akun Firebase pemiliknya, sehingga tidak
  terlihat oleh akun lain yang masuk di perangkat yang sama.
- Status surat lokal dapat diubah dari halaman Detail.
- Geser kartu surat lokal untuk menghapus, dilengkapi tombol Urungkan.

### Profil dan pengaturan

- Kartu akun menampilkan nama, email, dan inisial akun yang masuk.
- Nama akun dapat diubah dari halaman Profil.
- Statistik total surat, arsip pusat, surat saya, status Baru, Diproses,
  Selesai, dan sifat Segera.
- Mode gelap yang pilihannya disimpan dengan `shared_preferences` dan tetap
  berlaku setelah aplikasi dibuka kembali.

## Teknologi

- Flutter dan Dart
- Provider untuk state bersama
- HTTP untuk REST API JSON
- Firebase Authentication
- SQLite melalui `sqflite`
- `shared_preferences` untuk pengaturan mode gelap
- `image_picker` dan `file_picker` untuk lampiran
- `pdf` dan `printing` untuk membuat serta menampilkan PDF/PNG

## Struktur proyek

```text
lib/
  main.dart
  constants.dart
  firebase_options.dart
  models/
    surat_model.dart
  pages/
    login_page.dart
    register_page.dart
    home_page.dart
    detail_surat_page.dart
    tambah_surat_page.dart
    lihat_lampiran_page.dart
    profil_page.dart
  providers/
    auth_provider.dart
    surat_provider.dart
    tema_provider.dart
  services/
    auth_service.dart
    surat_api_service.dart
    surat_database.dart
    lampiran_service.dart
    unduh_surat_service.dart
  theme/
    app_theme.dart
  widgets/
    agenda_header.dart
    auth_header.dart
    filter_sheet.dart
    identitas_footer.dart
    state_views.dart
    surat_card.dart
test/
assets/
android/
```

## Cara menjalankan setelah clone

### Prasyarat

- Flutter SDK dengan Dart yang kompatibel dengan `pubspec.yaml`.
- Android Studio atau Android SDK.
- Perangkat Android atau emulator.
- Koneksi internet untuk mengambil surat pusat dan menggunakan Firebase
  Authentication.

Periksa instalasi Flutter:

```bash
flutter doctor
```

### Clone dan pasang dependensi

```bash
git clone https://github.com/JiyadR/eSurat_3003.git
cd eSurat_3003
flutter pub get
```

Konfigurasi Firebase Android proyek ini sudah disertakan melalui
`android/app/google-services.json`, `lib/firebase_options.dart`, dan
`firebase.json`. Metode Email/Password pada Firebase Authentication harus
berstatus aktif agar pendaftaran dan login dapat digunakan.

### Jalankan di perangkat

Hubungkan perangkat Android atau nyalakan emulator, lalu jalankan:

```bash
flutter devices
flutter run
```

Setelah aplikasi terbuka, buat akun melalui halaman Daftar atau masuk
dengan akun yang sudah terdaftar.

## Pengujian

Jalankan analisis statis dan seluruh pengujian:

```bash
flutter analyze
flutter test
```

Pengujian mencakup model surat, provider, autentikasi, kepala agenda,
footer identitas, halaman Detail, halaman Profil, mode gelap, dan layanan
unduh surat. Pengujian memakai data palsu untuk layanan eksternal sehingga
tidak bergantung pada jaringan asli.

## Build APK rilis

APK rilis ditandatangani dengan keystore milik pengembang. Keystore dan
`android/key.properties` tidak disertakan di repositori demi keamanan.

Untuk build rilis di komputer sendiri:

1. Buat keystore pribadi di luar folder proyek.
2. Buat berkas `android/key.properties` dengan format berikut dan isi
   nilainya sesuai keystore Anda:

   ```properties
   storePassword=KATA_SANDI_KEYSTORE_ANDA
   keyPassword=KATA_SANDI_KUNCI_ANDA
   keyAlias=ALIAS_KUNCI_ANDA
   storeFile=ALAMAT_KEYSTORE_ANDA
   ```

3. Jangan commit keystore maupun `key.properties`.
4. Jalankan build:

   ```bash
   flutter build apk --release
   ```

APK hasil build berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Catatan data

- Surat pusat berasal dari berkas JSON publik dan tidak dapat diubah atau
  dihapus dari aplikasi.
- Surat lokal hanya tersimpan di perangkat dan tidak disinkronkan ke cloud.
- Menghapus aplikasi akan menghapus surat lokal dan sesi login di perangkat,
  tetapi akun Firebase dan surat pusat tetap tersedia.
