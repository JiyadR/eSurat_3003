# Design System eSurat — Versi Final (Campuran v1 + v2)

Disahkan TINA, 5 Desember 2026. Acuan resmi untuk tahap Flutter.
Figma final: https://www.figma.com/design/htAVDcYSUbULRz1jsUEbBJ
Prototipe interaktif: Space "Desain eSurat" (versi final campuran).

## Keputusan campuran

- **Dari v1 (identitas):** hijau-teal resmi + emas hemat, latar kertas hangat, kop surat serif, nomor surat mono seperti buku register. Ini yang membuat eSurat terasa aplikasi surat resmi.
- **Dari v2 (interaksi):** kepala agenda (sapaan, strip kalender, ringkasan yang bisa diketuk), kartu map bertab + garis prioritas + avatar inisial instansi, grup tanggal agenda, linimasa disposisi vertikal berjam, formulir berlangkah 1–3, kartu pegawai, navigasi dengan tombol tambah melingkar di tengah.
- **Font:** Plus Jakarta Sans untuk antarmuka, Source Serif 4 hanya untuk kop surat, IBM Plex Mono untuk nomor surat. Syarat tugas W2 hanya berbunyi "Minimal satu aset lokal (logo) dan satu font kustom" — tidak ada nama font yang diwajibkan; Plus Jakarta Sans yang ditanam sebagai aset memenuhi syarat itu.

## Token warna (terang)

| Token | Nilai | Pakai |
|---|---|---|
| primary | #0C5B4C | tombol, hari ini, FAB, tautan |
| primary-dark | #08473B | tekanan/hover |
| primary-container | #DCEEE8 | tab kategori, nav aktif |
| on-primary | #FFFFFF | teks di atas primary |
| accent-gold | #C9A227 | garis kop, stat Segera (teks gelap), sorotan kecil |
| background | #F7F5F0 | latar kertas |
| surface | #FFFFFF | kartu |
| surface-muted | #F1EDE3 | penampil lampiran, chip netral |
| border | #E4DFD2 | garis |
| ink | #1E2421 | teks utama |
| text-secondary | #5F6B64 | teks pendukung |
| error | #C81E1E | galat, prioritas Segera |

Status: Baru #E3EDFB/#2456A6 · Diproses #FBF0D9/#8A5A00 · Selesai #E2F2E6/#1E6B3A.
Sifat: Segera #FDE7E7/#B42318 · Penting #FDF0DC/#9A6200 · Biasa #ECEDEA/#4E5A54.
Garis prioritas kartu: Segera #C81E1E · Penting #D97D06 · Biasa #9AA8A0.

## Token warna (gelap)

primary #5FC9AE · primary-container #123B32 · on-primary #06231C · gold #E3C04A · background #111613 · surface #1B211D · surface-muted #232B26 · border #2E3833 · ink #EDEBE4 · text-secondary #A9B3AC · error #F28B82. Pasangan badge digelapkan setara, kontras AA dijaga.

## Tipografi

Plus Jakarta Sans: Display 32 ExtraBold · Headline 26 ExtraBold · Title Large 21 Bold · Title Medium 16 SemiBold · Body Large 16 · Body Medium 14 · Body Small 12 · Label Large 14 SemiBold · Label Small 11 SemiBold · Date Numeral 30 ExtraBold. Source Serif 4 SemiBold 18 (kop). IBM Plex Mono 12 (nomor surat).

## Komponen khas

- **Kepala agenda:** logo kecil 44px (kotak hijau-teal, glif kalender putih, garis emas) di kiri sapaan + tanggal, strip kalender seminggu (hari ini terisi primary), 3 ringkasan yang bisa diketuk sebagai filter cepat: Surat baru, Segera (terisi emas), Menunggu disposisi.
- **Kartu map:** tab kategori menjorok di kiri atas, garis prioritas 4px di tepi kiri menurut sifat, avatar lingkaran inisial instansi pengirim (warna khas per instansi), perihal tebal 2 baris, pill status kanan atas, nomor mono + tanggal + badge sifat.
- **Grup tanggal:** angka besar + label (Hari ini / Minggu ini / Lebih lama).
- **Linimasa disposisi:** vertikal berjam — diterima, diteruskan, selesai (titik kosong = belum).
- **Formulir berlangkah:** penanda 1 Data Surat · 2 Klasifikasi · 3 Lampiran.
- **Kartu pegawai:** pita primary, avatar inisial emas, NIM + label "eSurat 3003".
- **Navigasi:** Beranda — tombol + melingkar terangkat — Profil (HP); rail di tablet/lebar.
- **Lihat PDF:** pratinjau lembar A4 berkop (kop serif, garis emas, nomor mono, badge sifat/status/kategori, dari/untuk, perihal, disposisi, lampiran, kaki "Diambil dari eSurat pada <tanggal>"), petunjuk cubit-zoom, tombol Unduh PDF/PNG; dibuka dari Detail.
- **Ikon aplikasi:** kotak hijau-teal, glif kalender putih, garis emas; masker lingkaran/squircle/kotak membulat/monokrom; ikon adaptif Android: latar #0C5B4C penuh, depan glif + garis emas di zona aman 66% tengah; label "eSurat 3003".

## Aturan keras

WCAG AA (teks ≥4,5:1), target sentuh ≥48dp, grid 8pt, badge selalu berlabel teks (tidak warna saja), data surat asli dari dataset, tanpa gradasi/kaca/gambar AI/ikon emoji. Responsif: compact <600, medium 600–839, expanded ≥840 (master–detail).

## Pemetaan Flutter

- `ThemeData` dari token di atas (ColorScheme manual, bukan seed acak), `fontFamily: 'Plus Jakarta Sans'` dari `assets/fonts/`.
- Kop memakai font serif khusus di widget kop; nomor surat `fontFamily: 'IBM Plex Mono'`.
- Widget: `SuratCard` (map), `AgendaHeader`, `StatChip`, `DisposisiTimeline`, `StepIndicator`, `KartuPegawai`.
- Mode gelap dari token gelap, sakelar di Profil, disimpan shared_preferences.
