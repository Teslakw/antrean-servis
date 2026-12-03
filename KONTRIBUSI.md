# Kontribusi Tim Brave Service

Snapshot: **4 Desember 2026**  
Commit `main`: `e4cfcca`

Halaman ini merangkum kontribusi tiap anggota dari data GitHub: pull request yang sudah merged dan issue yang sudah closed.

## Ringkasan Angka

| Anggota | GitHub | Peran utama | PR merged | Tiket selesai | Fokus |
|---|---|---:|---:|---:|---|
| Teslakw | [@Teslakw](https://github.com/Teslakw) | FE / owner | **24** | **25** | UI, detail, nota, onboarding, review gate |
| Mangde | [@PonMaplee](https://github.com/PonMaplee) | BE inti | **6** | **7** | sqflite, provider, status, sinkronisasi |
| Mahesa | [@kadekmahesa28](https://github.com/kadekmahesa28) | BE pendukung | **4** | **4** | form, WhatsApp, test, foto |
| **Total** |  |  | **34** | **36** |  |

```mermaid
pie title PR merged per anggota
    "Teslakw" : 24
    "Mangde" : 6
    "Mahesa" : 4
```

Cara menghitung:

- **PR merged** dihitung dari author pull request yang sudah di-merge ke `main`.
- **Tiket selesai** dihitung dari issue closed berdasarkan label PIC `owner`, `mangde`, atau `mahesa`.
- Commit dokumentasi langsung tidak dihitung sebagai PR.
- Angka ini mengukur aktivitas, bukan otomatis menilai kualitas atau bobot fitur.

## Teslakw

**Fitur yang dibuat**

- #1 Komponen bersama, badge status, overdue, state kosong/memuat/galat.
- #4 Beranda dan alur utama aplikasi.
- #3 Daftar antrean dengan filter, pencarian, dan penanda lewat waktu.
- #5 Detail servis, ubah status, biaya final, dan riwayat.
- #32 Ringkasan hari ini dan daftar servis terbaru.
- #42/#49 Notifikasi aktivitas berkelompok dan penyesuaian tampilan.
- #11 Nota servis PDF.
- #44 Pemisahan Pengaturan dan Profil.
- #45/#74 Onboarding, keadaan tamu, login email, daftar, lupa password, dan logout.
- #70/#72 Gaya onboarding dan alur satu layar menuju login.
- #64/#65 Review gate dan penjaga label tiket.

**Fix dan perapian**

- #47 Layout font 1,3 dan lanskap.
- #54 Aksi detail dan hierarki tombol nota.
- #56 Detail dengan kartu ringkasan.
- #58 Detail mengalir dan nota thermal 80 mm.
- #18/#20/#22/#24/#26 Redesign UI, logo, header, dan navigasi.
- #28 Setup awal Supabase dan dokumentasi pendukung.

**PR merged:** #16, #17, #19, #21, #23, #25, #27, #29, #33, #34, #35, #43, #50, #53, #55, #57, #59, #60, #66, #67, #69, #71, #73, #75.

## Mangde

**Fitur yang dibuat**

- #6 Database sqflite, nomor antrean transaksional, dan DAO.
- #7 Provider memakai repository sqflite.
- #8 Aturan transisi status dan riwayat di dalam transaksi.
- #9 Integrasi repository nyata ke jalur aplikasi.
- #31 Perapian skema Supabase dan migrasi.
- #39 Penyimpanan path foto kondisi di database lokal.
- #14 Sinkronisasi Supabase, database v3, auth email, dan layar sinkron.

**Fix dan perapian**

- #31 Memperbaiki skema, RLS, dan pemetaan migrasi Supabase.
- #39 Migrasi database v1/v2 ke versi dengan `photo_path` tanpa kehilangan data.
- #14 Penanganan konflik `updated_at`, kode antrean server, dan migrasi remote.

**PR merged:** #36, #37, #41, #51, #61, #63.

## Mahesa

**Fitur yang dibuat**

- #2 Form servis dengan validasi dan nomor antrean.
- #12 Test tambahan dan catatan uji manual.
- #10 Kabari pelanggan lewat WhatsApp.
- #40 Foto kondisi perangkat dari kamera/galeri.

**Fix dan perapian**

- Validasi form: nomor HP, keluhan, merek, biaya, dan tanggal.
- Fallback WhatsApp saat aplikasi tidak tersedia: SnackBar dan tombol salin.
- Penanganan foto batal, izin ditolak, file hilang, dan fallback aset perangkat.
- Test widget untuk form, detail, dan alur foto.

**PR merged:** #46, #48, #62, #76.

## Bukti Tambahan

- PR yang di-merge setelah gate aktif melewati Review gate; PR awal memakai CI/test pada saat itu.
- Riwayat lengkap: https://github.com/Teslakw/antrean-servis/pulls?q=is%3Apr+is%3Amerged
- Issue closed: https://github.com/Teslakw/antrean-servis/issues?q=is%3Aissue+is%3Aclosed
- Laporan progres: [docs/reports/2026-11-30-progres-tim.md](docs/reports/2026-11-30-progres-tim.md)

## Catatan untuk Penilaian

- Fitur inti soal: form, nomor antrean, status/riwayat, daftar/filter/cari, detail, ringkasan, data lokal, dan Provider.
- Fitur bonus dikerjakan terpisah: WhatsApp, nota, sinkronisasi, foto, notifikasi, akun, dan Google.
- Kontribusi UI/redesign dan tooling tetap dihitung sebagai pekerjaan, tetapi tidak semua dihitung sebagai fitur inti.
- PR #66/#67 adalah pekerjaan infrastruktur review gate, bukan fitur aplikasi.
