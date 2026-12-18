# Daftar Tiket

Sumber kebenaran adalah GitHub Issues. Tabel ini ringkasan supaya agen dan anggota bisa melihat urutan tanpa membuka GitHub. Peta pekerjaan yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30).

| # | Judul | PIC | Tahap | Tergantung | Status | Milestone |
|---|---|---|---|---|---|---|
| 1 | Komponen bersama dan keadaan layar | Teslakw | 1 | - | selesai | MVP |
| 2 | Form servis | Mahesa | 1 | - | siap | MVP |
| 3 | Daftar antrean | Teslakw | 2 | 1 | selesai | MVP |
| 4 | Beranda | Teslakw | 2 | 1 | selesai | MVP |
| 5 | Detail servis | Teslakw | 3 | 1 | selesai | MVP |
| 6 | Database sqflite | Mangde | 1 | - | selesai | MVP |
| 7 | Provider dengan sqflite | Mangde | 2 | 6 | selesai | MVP |
| 8 | Aturan status dan riwayat di sqflite | Mangde | 2 | 6 | selesai | MVP |
| 9 | Integrasi repository nyata | Mangde | 4 | 5, 7, 8 | siap | MVP |
| 12 | Test tambahan dan uji manual | Mahesa | 4 | 7, 8 | siap | MVP |
| 13 | APK, README, laporan, video | Mahesa | 4 | 9, 12 | menunggu #9, #12 | MVP |
| 32 | Rapikan ringkasan hari ini dan daftar terbaru di Beranda | Teslakw | 3 | - | selesai | MVP |
| 39 | Simpan path foto kondisi di database lokal | Mangde | 4 | 9 | selesai | MVP |
| 40 | Ambil dan tampilkan foto kondisi perangkat | Mahesa | 4 | 2, 39 | selesai | MVP |

## Aturan tiket

- Satu tiket satu branch satu pull request.
- Tiket yang boleh dimulai wajib berlabel `siap`, tidak berlabel `blocked`, dan semua tiket di baris **Tergantung** sudah tertutup.
- Tiket yang belum bisa dimulai diberi label `blocked`.
- Label `siap` dipasang pemilik tiket setelah prasyarat selesai. Anggota tidak memasang atau melepas label sendiri.
- Label `tahap-1` sampai `tahap-4` hanya urutan kasar. Yang mengikat adalah `siap`, `blocked`, dan prasyarat. Tiket `siap` boleh dikerjakan walau nomor tahapnya lebih tinggi.
- Label `mangde`, `mahesa`, `owner` menunjukkan pemegang tiket.
- Branch memakai `feat/<nomor>-<slug>`, contoh `feat/6-database-sqflite`. Untuk perbaikan gunakan `fix/<nomor>-<slug>`, untuk dokumentasi `docs/<nomor>-<slug>`.
- Setelah pull request dibuka, tunggu label `lulus` dan merge sebelum mengambil tiket berikutnya.
- Kerjakan tiket sesuai kriteria selesai di body issue. Kalau menemukan pekerjaan di luar tiket, buat issue baru.
