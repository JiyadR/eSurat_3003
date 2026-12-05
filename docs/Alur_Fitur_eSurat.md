# Alur Fitur eSurat — Penjelasan Sederhana

Dokumen ini menjelaskan cara kerja eSurat dari sisi pegawai yang memakainya. Bayangkan eSurat seperti lemari arsip surat di HP. Lemari ini punya dua rak: **rak pusat** yang isinya datang dari internet, dan **rak pribadi** yang isinya surat yang dimasukkan pegawai sendiri dari HP-nya. Di layar, kedua rak itu digabung menjadi satu daftar surat.

Supaya mudah diikuti, penjelasan ini memakai contoh satu pegawai, sebut saja Bu Sari dari Dinas Kesehatan.

## Peta alur besar

```text
Buka aplikasi
  -> Login
    -> Daftar surat (rak pusat + rak pribadi)
      -> Cari surat
      -> Saring surat (Filter)
      -> Buka detail surat
        -> Perbesar lampiran / buka PDF
        -> Unduh PDF atau PNG
        -> Ubah status / edit (khusus surat pribadi)
      -> Tambah surat baru
        -> Isi formulir
        -> Foto / pilih gambar / pilih PDF
        -> Simpan
      -> Hapus surat pribadi (geser, bisa dibatalkan)
      -> Profil: lihat jumlah surat, mode gelap, logout
```

## 1. Masuk aplikasi (daftar, login, keluar)

Saat aplikasi dibuka, yang tampil pertama adalah halaman login. Bu Sari memasukkan email dan kata sandinya, lalu menekan tombol masuk.

- Kalau belum punya akun, ia menekan tombol daftar, mengisi email dan kata sandi, lalu akunnya dibuat.
- Kalau kata sandinya salah, aplikasi memberi tahu dengan bahasa yang jelas, misalnya kata sandi salah atau email belum terdaftar. Pesannya dalam Bahasa Indonesia.
- Selama belum login, halaman daftar surat tidak bisa dibuka. Ini seperti pintu lemari arsip yang terkunci.
- Kalau Bu Sari menutup aplikasi tanpa keluar, saat dibuka lagi ia langsung masuk ke daftar surat, tidak perlu login ulang.
- Di halaman Profil ada tombol keluar. Setelah keluar, aplikasi kembali ke halaman login.

## 2. Melihat daftar surat

Setelah login, Bu Sari melihat daftar surat. Daftar ini adalah gabungan surat dari rak pusat (internet) dan rak pribadi (HP Bu Sari sendiri). Surat yang tanggalnya paling baru tampil paling atas.

Setiap surat tampil sebagai satu kartu berisi:

- gambar kecil lampirannya,
- nomor surat dan perihalnya,
- pengirim menuju penerima, misalnya Dinas Pendidikan → Dinas Kesehatan,
- tanggal surat,
- tanda sifat: **Segera** berwarna merah, **Penting** oranye, **Biasa** abu-abu,
- tanda status: Baru, Diproses, atau Selesai,
- tanda sumber: **Pusat** untuk surat dari internet, **Saya** untuk surat buatan sendiri.

Ada empat keadaan yang bisa terjadi di halaman ini:

1. **Sedang memuat.** Saat aplikasi mengambil surat dari internet, tampil lingkaran memuat.
2. **Ada surat.** Daftar kartu tampil seperti di atas.
3. **Kosong.** Kalau pencarian atau saringan tidak menemukan surat, tampil pesan kosong. Kalau penyebabnya saringan, ada tombol untuk menghapus saringan.
4. **Gagal.** Kalau internet mati, tampil pesan gagal memuat dan tombol **Coba Lagi**. Bu Sari bisa menyalakan internet lalu menekan tombol itu.

Bu Sari juga bisa menarik daftar ke bawah untuk mengambil data terbaru dari internet, seperti menyegarkan halaman.

Penting: surat dari rak pusat hanya bisa dibaca. Menambah surat di aplikasi tidak mengubah isi rak pusat. Rak pusat hanya berubah kalau pemiliknya mengedit file datanya di GitHub.

## 3. Mencari surat

Di bagian atas daftar ada kotak pencarian. Bu Sari mengetik kata kunci, misalnya nomor surat "800/412" atau kata "undangan". Aplikasi mencari kata itu di nomor surat, kop surat, pengirim, penerima, perihal, dan kategori.

Aplikasi menunggu sebentar setelah Bu Sari berhenti mengetik, baru menyaring daftarnya. Tujuannya supaya daftar tidak berubah-ubah setiap satu huruf diketik, jadi terasa lebih halus.

Kalau tidak ada surat yang cocok, tampil pesan bahwa surat tidak ditemukan. Bu Sari tinggal menghapus kata kuncinya dan daftar kembali seperti semula.

## 4. Menyaring surat (Filter)

Selain mencari dengan kata, Bu Sari bisa menyaring dengan pilihan. Ia menekan tombol **Filter**, lalu muncul pilihan dari bawah layar:

- sumber surat: Semua, Surat Pusat, atau Surat Saya,
- pengirim,
- penerima,
- kategori: Undangan, Permohonan, Laporan, Pemberitahuan, Edaran, Penugasan,
- status: Baru, Diproses, Selesai,
- sifat: Biasa, Penting, Segera.

Pilihan dari kelompok yang berbeda bekerja bersama. Contohnya, Bu Sari memilih pengirim Dinas Pendidikan dan status Baru. Artinya, yang tampil hanya surat dari Dinas Pendidikan yang statusnya masih Baru.

Saringan yang sedang aktif tampil sebagai tanda kecil di atas daftar. Tanda itu bisa dihapus satu per satu, atau semuanya sekaligus dengan tombol **Reset Filter**.

Contoh pemakaian nyata: pagi hari Bu Sari ingin melihat surat Segera yang belum selesai. Ia menyaring sifat Segera dan status Baru atau Diproses, lalu daftar langsung menyempit ke surat yang harus ditangani duluan.

## 5. Membuka detail surat

Bu Sari menekan satu kartu surat. Gambar lampirannya bergerak membesar dari kartu ke halaman detail, seperti gambar itu terbang mendekat. Ini animasi Hero.

Di halaman detail, Bu Sari melihat data lengkap surat: kop surat, nomor, tanggal, pengirim, penerima, perihal, sifat, kategori, status, dan tujuan disposisi.

Lampirannya bisa dilihat dengan beberapa cara:

- Gambar bisa diperbesar dengan gerakan cubit, dan digeser untuk melihat bagian lain.
- Kalau lampirannya PDF, yang tampil adalah halaman pertamanya. Diketuk sekali, PDF terbuka penuh di halaman lihat PDF.
- Gambar surat dari pusat dimuat dari internet. Selama menunggu tampil penunjuk proses, dan kalau gagal dimuat tampil gambar cadangan.

Di bawahnya ada panel **Alur Disposisi**. Panel ini menunjukkan perjalanan surat dalam tiga langkah: **Baru → Diproses → Selesai**, lengkap dengan tujuan tindak lanjutnya, misalnya Kepala Dinas. Panel ini bisa dibuka dan ditutup dengan gerakan halus.

## 6. Menambah surat baru

Di halaman daftar ada tombol melayang **+ Tambah Surat**. Bu Sari menekannya, lalu mengisi formulir:

1. **Nomor surat** diketik, misalnya 440/221/Dinkes/2026.
2. **Pengirim dan penerima** dipilih dari daftar 12 instansi. Kop surat terisi otomatis mengikuti pengirim, jadi tidak perlu diketik.
3. **Perihal** diketik, yaitu ringkasan isi surat.
4. **Tanggal** dipilih dari kalender.
5. **Sifat, kategori, dan disposisi** dipilih dari pilihan yang tersedia.
6. **Lampiran** dipilih dengan salah satu dari tiga cara:
   - **Foto dengan Kamera:** Bu Sari memfoto surat kertasnya langsung.
   - **Pilih Gambar PNG/JPG:** Bu Sari memilih gambar surat yang sudah ada di galeri.
   - **Pilih File PDF:** Bu Sari memilih file PDF surat dari penyimpanan HP.
   Setelah dipilih, tampil pratinjaunya. Gambar tampil sebagai gambar, PDF tampil sebagai halaman pertamanya.
7. Bu Sari menekan **Simpan**.

Aplikasi memeriksa isiannya sebelum menyimpan:

- Nomor surat tidak boleh kosong dan tidak boleh sama dengan nomor surat pribadi lain yang sudah ada.
- Pengirim tidak boleh sama dengan penerima, karena surat tidak mungkin dikirim ke diri sendiri.
- Perihal minimal 10 huruf, supaya tidak terlalu pendek.
- Tanggal tidak boleh di masa depan.
- Lampiran wajib ada dan ukurannya maksimal 10 MB.

Kalau ada yang salah, aplikasi menunjukkan pesan yang spesifik di bagian yang salah, misalnya "Nomor surat ini sudah dipakai". Bu Sari memperbaikinya lalu menyimpan lagi.

Setelah tersimpan, surat baru itu masuk ke rak pribadi di HP Bu Sari, statusnya otomatis **Baru**, dan langsung muncul di daftar dengan tanda **Saya**. File lampirannya disalin ke folder tetap aplikasi, jadi fotonya tidak hilang walaupun file aslinya di galeri dihapus.

## 7. Mengambil surat sebagai PDF atau PNG

Di halaman detail ada dua tombol: **Unduh PDF** dan **Unduh PNG**. Ini untuk pegawai yang ingin mengambil suratnya menjadi file, misalnya untuk dibagikan ke atasan atau dicetak.

Cara kerjanya begini:

1. Bu Sari menekan salah satu tombol unduh.
2. Aplikasi membuat satu lembar surat digital ukuran A4. Isinya kop surat di atas, nomor dan tanggal, pengirim menuju penerima, perihal, sifat dan status, gambar lampiran di tengah, dan catatan kecil di bawah berisi tanggal surat itu diambil dari eSurat.
3. Kalau Bu Sari menekan **Unduh PDF**, lembar itu menjadi file PDF. HP lalu membuka pilihan untuk menyimpan, membagikan, atau mencetak PDF itu.
4. Kalau Bu Sari menekan **Unduh PNG**, lembar yang sama menjadi gambar PNG, lalu HP membuka pilihan untuk menyimpan atau membagikannya, misalnya lewat WhatsApp.

Ada aturan khusus untuk surat yang lampirannya PDF asli:

- **Unduh PDF** mengambil file PDF aslinya apa adanya, utuh semua halaman.
- **Unduh PNG** mengambil gambar halaman pertama PDF itu saja. Kalau PDF-nya banyak halaman, aplikasi memberi tahu bahwa PNG hanya halaman pertama.

Nama file hasil unduhan mengikuti nomor suratnya, misalnya `800-412-BKD-2026.pdf`. File dibuat di HP Bu Sari sendiri dan tidak dikirim ke server mana pun. Bu Sari sendiri yang memilih mau menyimpannya ke mana.

Kalau suratnya dari rak pusat dan internet sedang mati, gambar lampirannya tidak bisa diambil, jadi aplikasi memberi tahu unduhan gagal dan menyarankan mencoba lagi saat internet menyala.

## 8. Mengelola surat buatan sendiri

Surat di rak pribadi adalah milik Bu Sari, jadi bisa dikelola. Surat dari rak pusat tidak bisa diubah atau dihapus, karena itu arsip bersama.

**Mengubah status.** Di halaman detail surat pribadi ada tombol ubah status. Bu Sari mengubahnya mengikuti penanganan suratnya: baru diterima statusnya **Baru**, sedang ditindaklanjuti menjadi **Diproses**, selesai ditangani menjadi **Selesai**. Status ini juga yang tampil di kartu daftar dan di panel Alur Disposisi, jadi semuanya selalu sama.

**Mengedit surat.** Kalau ada kesalahan, misalnya perihal salah ketik, Bu Sari menekan tombol edit. Formulir yang sama seperti tambah surat terbuka dengan isi lama. Ia mengubah bagian yang salah lalu menyimpan. Lampiran lama tetap dipakai kalau ia tidak memilih file baru.

**Menghapus surat.** Di daftar, Bu Sari menggeser kartu surat pribadinya ke samping. Surat itu hilang dari daftar, lalu muncul tombol **Urungkan** selama beberapa detik. Kalau ternyata salah hapus, ia menekan Urungkan dan suratnya kembali. Kalau tidak dibatalkan, surat dan file lampirannya benar-benar dihapus dari HP.

## 9. Profil dan mode gelap

Halaman Profil berisi:

- email Bu Sari yang sedang login,
- jumlah semua surat,
- jumlah surat dari pusat dan jumlah surat buatan sendiri,
- jumlah surat menurut status: berapa yang Baru, Diproses, dan Selesai,
- sakelar **mode gelap** untuk mengubah tampilan menjadi gelap, nyaman di mata saat malam,
- tombol **keluar** untuk logout.

Pilihan mode gelap tersimpan. Kalau Bu Sari menyalakannya lalu menutup aplikasi, saat dibuka lagi tampilannya tetap gelap.

## 10. Setelah aplikasi ditutup dan dibuka lagi

Ini bagian yang menunjukkan data benar-benar tersimpan:

- Surat buatan sendiri tetap ada, karena tersimpan di HP, bukan hanya di ingatan aplikasi.
- Foto dan PDF lampirannya tetap bisa dibuka.
- Mode gelap tetap seperti pilihan terakhir.
- Bu Sari tidak perlu login lagi selama belum menekan tombol keluar.
- Surat dari pusat diambil lagi dari internet setiap daftar dimuat ulang, jadi isinya mengikuti data pusat terbaru.

Sebaliknya, kalau aplikasi dihapus dari HP, surat pribadi dan lampirannya ikut terhapus. Surat pusat tidak terpengaruh karena datanya ada di internet.

## Contoh satu hari pemakaian

Pagi hari, Bu Sari membuka eSurat dan langsung masuk ke daftar surat. Ia menyaring sifat **Segera** untuk melihat surat yang mendesak. Ada undangan rapat dari Dinas Pendidikan berstatus Baru. Ia membukanya, memperbesar lampirannya untuk membaca jadwal, lalu mengunduhnya sebagai PDF untuk dibagikan ke kepala bidang. Setelah itu ia mengubah status surat itu menjadi **Diproses**.

Siang hari, ada surat kertas masuk dari Dinas Sosial. Bu Sari menekan Tambah Surat, mengisi datanya, memfoto suratnya, lalu menyimpannya. Surat itu muncul di daftar dengan tanda Saya dan status Baru.

Sore hari, sebelum pulang, Bu Sari membuka Profil. Ia melihat masih ada dua surat berstatus Baru untuk besok, menyalakan mode gelap, lalu menutup aplikasi. Besok pagi, semua suratnya tetap ada seperti kemarin.
