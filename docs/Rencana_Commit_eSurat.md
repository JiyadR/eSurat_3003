# Rencana Commit eSurat 3003 — Bertahap sampai 15+ Commit

Syarat tugas: minimal **15 commit** tersebar di minimal **3 minggu berbeda**, pesan commit deskriptif.
Kuncinya bukan ukuran zip, melainkan cara commit: satu push boleh berisi banyak commit.
Zip paket siap adalah titik awal; commit-nya kita pecah per kelompok, lalu tiap tahap fitur menambah commit baru di minggu-minggu berikutnya. Jangan memalsukan tanggal commit.

## Push pertama (hari ini) — 5 commit

Setelah proyek dibuat, label diganti, dan isi paket ditimpakan, commit per kelompok:

```bat
git add android pubspec.yaml pubspec.lock .gitignore
git commit -m "init: setup proyek esurat_3003 dan label eSurat 3003"

git add docs README.md
git commit -m "docs: rancangan v2, design system final, alur fitur, checklist"

git add assets lib\theme
git commit -m "feat: tema final campuran v1+v2, font Plus Jakarta Sans, logo"

git add lib
git commit -m "feat: kerangka tahap 1-2 (model, service API, provider, home, detail)"

git add test
git commit -m "test: uji model surat dan provider"

git push
```

Catatan: `git add lib` setelah `git add lib\theme` tidak masalah — yang sudah ter-commit tidak ikut lagi.

## Tahap fitur berikutnya — 2–3 commit per tahap

| Tahap | Isi | Contoh commit |
|---|---|---|
| 3. Pencarian & filter | kolom cari + debounce, lembar filter 6 kelompok, chip filter aktif | `feat: pencarian surat dengan debounce` · `feat: filter bottom sheet dan reset filter` |
| 4. Tambah surat + SQLite | formulir berlangkah, validasi, simpan lokal, geser-hapus + Undo | `feat: formulir tambah surat berlangkah` · `feat: simpan surat lokal dengan sqflite` · `feat: hapus surat lokal dengan undo` |
| 5. Login Firebase | proyek Firebase sendiri, login/daftar, penjaga authStateChanges | `feat: login dan daftar Firebase Auth` · `feat: penjaga sesi dan pesan galat Bahasa Indonesia` |
| 6. Detail lengkap + unduh | linimasa disposisi, zoom lampiran, ubah status, unduh PDF/PNG | `feat: linimasa disposisi dan zoom lampiran` · `feat: unduh surat sebagai PDF dan PNG` |
| 7. Profil + tes | kartu pegawai, statistik, mode gelap, tes widget | `feat: profil kartu pegawai dan statistik surat` · `feat: mode gelap tersimpan` · `test: uji widget kartu surat dan keadaan kosong` |
| 8. Rilis | ikon aplikasi, keystore sendiri, APK rilis | `feat: ikon aplikasi dan splash` · `build: konfigurasi rilis bertanda tangan` |

Total: 5 + 11 ≈ **16 commit**, dan karena tahap 3–8 dikerjakan di minggu-minggu berikutnya, syarat tersebar di 3 minggu berbeda terpenuhi secara alami.

## Aturan main commit

- Satu commit = satu perubahan yang utuh dan bisa dijelaskan saat ujian lisan.
- Pesan commit Bahasa Indonesia, diawali kata kerja/jenis: `feat:`, `fix:`, `docs:`, `test:`, `build:`.
- Push setiap selesai satu tahap, jangan menumpuk seminggu.
- Jangan pernah commit keystore, `key.properties`, atau kunci API — `.gitignore` paket sudah memblokirnya.
- Sebelum commit, jalankan `flutter analyze` — commit yang bersih lebih mudah dipertahankan di depan dosen.
