# Daftar Tiket

Sumber kebenaran adalah GitHub Issues. Tabel ini hanya ringkasan supaya agen dan anggota bisa melihat urutan tanpa membuka GitHub.

| # | Judul | PIC | Tahap | Tergantung | Milestone |
|---|---|---|---|---|---|
| 1 | Komponen bersama dan keadaan layar | Teslakw | 1 | - | MVP |
| 2 | Form servis | Mahesa | 1 | - | MVP |
| 3 | Daftar antrean | Teslakw | 2 | 1 | MVP |
| 4 | Beranda | Teslakw | 2 | 1 | MVP |
| 5 | Detail servis | Teslakw | 3 | 1 | MVP |
| 6 | Database sqflite | Mangde | 1 | - | MVP |
| 7 | Provider dengan sqflite | Mangde | 2 | 6 | MVP |
| 8 | Aturan status dan riwayat di sqflite | Mangde | 2 | 6 | MVP |
| 9 | Integrasi repository nyata | Mangde | 4 | 5, 7, 8 | MVP |
| 10 | Kabari pelanggan lewat WhatsApp | Mahesa | 3 | 5 | Bonus |
| 11 | Nota PDF | Teslakw | 3 | 5, 7 | Bonus |
| 12 | Test tambahan dan uji manual | Mahesa | 4 | 7, 8 | MVP |
| 13 | APK, README, laporan, video | Mahesa | 4 | 9, 12 | MVP |
| 14 | Sinkronisasi API | Mangde | 4 | 9, 12 | Bonus |

Nomor tiket mengikuti urutan pembuatan issue. Kalau nomor berbeda, ikuti nomor di GitHub.

## Aturan tiket

- Satu tiket satu branch satu pull request.
- Tiket yang belum bisa dimulai diberi label `blocked`.
- Label `tahap-1` sampai `tahap-4` menunjukkan urutan. Jangan lompat tahap.
- Label `mangde`, `mahesa`, `owner` menunjukkan pemegang tiket.
- Kerjakan tiket sesuai kriteria selesai di body issue.
- Kalau menemukan pekerjaan di luar tiket, buat issue baru.
