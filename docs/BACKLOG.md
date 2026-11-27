# Daftar Tiket

Sumber kebenaran adalah GitHub Issues. Tabel ini hanya ringkasan supaya agen dan anggota bisa melihat urutan tanpa membuka GitHub.

| # | Judul | Peran | Tergantung | Milestone |
|---|---|---|---|---|
| 1 | Komponen bersama dan keadaan layar | FE | - | MVP |
| 2 | Form servis | FE | - | MVP |
| 3 | Daftar antrean | FE | 1 | MVP |
| 4 | Beranda | FE | 1 | MVP |
| 5 | Detail servis | FE | 1 | MVP |
| 6 | Database sqflite | BE inti | - | MVP |
| 7 | Provider dengan sqflite | BE inti | 6 | MVP |
| 8 | Aturan status dan riwayat di sqflite | BE inti | 6 | MVP |
| 9 | Integrasi repository nyata | BE inti | 5, 7, 8 | MVP |
| 10 | Kabari pelanggan lewat WhatsApp | BE pendukung | 5 | Bonus |
| 11 | Nota PDF | BE pendukung | 5, 7 | Bonus |
| 12 | Test tambahan dan uji manual | BE pendukung | 7, 8 | MVP |
| 13 | APK, README, laporan, video | BE pendukung | 9, 12 | MVP |
| 14 | Sinkronisasi API | BE pendukung | 9, 12 | Bonus |

Nomor tiket mengikuti urutan pembuatan issue. Kalau nomor berbeda, ikuti nomor di GitHub.

## Aturan tiket

- Satu tiket satu branch satu pull request.
- Tiket yang belum bisa dimulai diberi label `blocked`.
- Kerjakan tiket sesuai kriteria selesai di body issue.
- Kalau menemukan pekerjaan di luar tiket, buat issue baru.
