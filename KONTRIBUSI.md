# Kontribusi Tim Brave Service

Snapshot: **18 Desember 2026**  
Versi: **Brave Service 0.1.0 (versi soal)**

Halaman ini merangkum kontribusi tiap anggota pada aplikasi yang dipakai di APK soal: pencatatan antrean servis laptop dan HP dengan data lokal.

## Ringkasan Angka

| Anggota | GitHub | Peran utama | PR merged | Tiket selesai | Fokus di APK soal |
|---|---|---:|---:|---:|---|
| Teslakw | [@Teslakw](https://github.com/Teslakw) | FE / owner | **24** | **25** | UI, beranda, antrean, detail, review gate |
| Mangde | [@PonMaplee](https://github.com/PonMaplee) | BE inti | **6** | **7** | sqflite, provider, aturan status, foto |
| Mahesa | [@kadekmahesa28](https://github.com/kadekmahesa28) | BE pendukung | **4** | **4** | form, validasi, foto, pengujian |
| **Total** |  |  | **34** | **36** |  |

```mermaid
pie title PR merged per anggota
    "Teslakw" : 24
    "Mangde" : 6
    "Mahesa" : 4
```

Cara menghitung:

- **PR merged** dihitung dari author pull request yang sudah di-merge.
- **Tiket selesai** dihitung dari issue closed berdasarkan label PIC `owner`, `mangde`, atau `mahesa`.
- Angka adalah total aktivitas repo. Daftar di bawah difokuskan pada pekerjaan yang masuk ke APK soal.
- Angka mengukur aktivitas, bukan otomatis menilai kualitas atau bobot fitur.

## Teslakw

**Yang dibuat**

- #1 Komponen bersama, badge status, penanda lewat waktu, dan keadaan kosong/memuat/galat.
- #4 Beranda dan alur utama aplikasi.
- #3 Daftar antrean dengan filter, pencarian, dan penanda lewat waktu.
- #5 Detail servis, ubah status, biaya final, dan riwayat.
- #32 Ringkasan hari ini dan daftar servis terbaru.
- #64/#65 Review gate dan penjaga label tiket.

**Yang diperbaiki dan dirapikan**

- #47 Layout pada skala font 1,3 dan orientasi lanskap.
- #54 Aksi detail servis.
- #56 Detail servis dengan kartu ringkasan.
- Tampilan beranda, kartu servis, navigasi, dan logo.

**PR terkait:** #16, #17, #19, #21, #23, #27, #33, #34, #35, #55, #57, #66, #67.

## Mangde

**Yang dibuat**

- #6 Database sqflite, nomor antrean transaksional, dan DAO.
- #7 Provider memakai repository sqflite.
- #8 Aturan transisi status dan riwayat di dalam transaksi.
- #9 Integrasi repository nyata ke jalur aplikasi.
- #39 Penyimpanan path foto kondisi di database lokal.

**Yang diperbaiki dan dirapikan**

- Migrasi database untuk kolom `photo_path` tanpa kehilangan data.
- Nomor antrean tetap berurutan dan tidak dipakai ulang setelah data dihapus.
- Rollback transaksi saat penyimpanan atau perubahan status gagal.

**PR terkait:** #36, #37, #41, #61.

## Mahesa

**Yang dibuat**

- #2 Form servis dengan validasi dan nomor antrean.
- #12 Test tambahan dan catatan uji manual.
- #40 Foto kondisi perangkat dari kamera/galeri.

**Yang diperbaiki dan dirapikan**

- Validasi form: nomor HP, keluhan, merek, biaya, dan tanggal.
- Penanganan foto batal, izin ditolak, file hilang, dan fallback ke aset perangkat.
- Test widget untuk form, detail, dan alur foto.

**PR terkait:** #46, #48, #76.

## Bukti

- Riwayat pull request: https://github.com/Teslakw/antrean-servis/pulls?q=is%3Apr+is%3Amerged
- Issue closed: https://github.com/Teslakw/antrean-servis/issues?q=is%3Aissue+is%3Aclosed
- Panduan aplikasi: [docs/GUIDE.md](docs/GUIDE.md)
- Laporan progres: [docs/reports/2026-11-30-progres-tim.md](docs/reports/2026-11-30-progres-tim.md)

## Catatan untuk Penilaian

- Fitur inti soal: form, nomor antrean, status/riwayat, daftar/filter/cari, detail, ringkasan, data lokal, foto kondisi, dan Provider.
- Aplikasi berjalan di satu perangkat tanpa login dan tanpa layanan eksternal.
- PR #66/#67 adalah pekerjaan infrastruktur review gate, bukan fitur aplikasi.
