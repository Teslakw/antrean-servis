# Daftar Tiket

Sumber kebenaran adalah GitHub Issues. Tabel ini ringkasan supaya agen dan anggota bisa melihat urutan tanpa membuka GitHub. Peta pekerjaan yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30).

| # | Judul | PIC | Tahap | Tergantung | Status | Milestone |
|---|---|---|---|---|---|---|
| 1 | Komponen bersama dan keadaan layar | Teslakw | 1 | - | selesai | MVP |
| 2 | Form servis | Mahesa | 1 | - | siap | MVP |
| 3 | Daftar antrean | Teslakw | 2 | 1 | selesai | MVP |
| 4 | Beranda | Teslakw | 2 | 1 | selesai | MVP |
| 5 | Detail servis | Teslakw | 3 | 1 | siap | MVP |
| 6 | Database sqflite | Mangde | 1 | - | siap | MVP |
| 7 | Provider dengan sqflite | Mangde | 2 | 6 | menunggu #6 | MVP |
| 8 | Aturan status dan riwayat di sqflite | Mangde | 2 | 6 | menunggu #6 | MVP |
| 9 | Integrasi repository nyata | Mangde | 4 | 5, 7, 8 | menunggu #5, #7, #8 | MVP |
| 10 | Kabari pelanggan lewat WhatsApp | Mahesa | 3 | 5 | menunggu #5 | Bonus |
| 11 | Nota PDF | Teslakw | 3 | 5, 7 | menunggu #5, #7 | Bonus |
| 12 | Test tambahan dan uji manual | Mahesa | 4 | 7, 8 | menunggu #7, #8 | MVP |
| 13 | APK, README, laporan, video | Mahesa | 4 | 9, 12 | menunggu #9, #12 | MVP |
| 14 | Sinkronisasi API | Mangde | 4 | 9, 12 | menunggu #9, #12; setup Supabase selesai (#28) | Bonus |
| 31 | Rapikan skema Supabase dan migrasinya | Mangde | 4 | 6 | menunggu #6 | Bonus |
| 32 | Rapikan ringkasan hari ini dan daftar terbaru di Beranda | Teslakw | 3 | - | siap; setelah #3 dan #5 | MVP |

Setup awal Supabase sudah selesai di #28. Tiket #31 mengaudit skema, lalu #14 mengerjakan sinkronisasi.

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
