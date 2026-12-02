# Daftar Tiket

Sumber kebenaran adalah GitHub Issues. Tabel ini ringkasan supaya agen dan anggota bisa melihat urutan tanpa membuka GitHub. Peta pekerjaan yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30).

Status diperbarui 30 November 2026. Laporan progres: [docs/reports/2026-11-30-progres-tim.md](reports/2026-11-30-progres-tim.md).

| # | Judul | PIC | Tahap | Tergantung | Status | Milestone |
|---|---|---|---|---|---|---|
| 1 | Komponen bersama dan keadaan layar | Teslakw | 1 | - | selesai | MVP |
| 2 | Form servis | Mahesa | 1 | - | selesai (#46) | MVP |
| 3 | Daftar antrean | Teslakw | 2 | 1 | selesai | MVP |
| 4 | Beranda | Teslakw | 2 | 1 | selesai | MVP |
| 5 | Detail servis | Teslakw | 3 | 1 | selesai | MVP |
| 6 | Database sqflite | Mangde | 1 | - | selesai (#36) | MVP |
| 7 | Provider dengan sqflite | Mangde | 2 | 6 | selesai (#37) | MVP |
| 8 | Aturan status dan riwayat di sqflite | Mangde | 2 | 6 | selesai (commit b4f03fe) | MVP |
| 9 | Integrasi repository nyata | Mangde | 4 | 5, 7, 8 | selesai (#41) | MVP |
| 10 | Kabari pelanggan lewat WhatsApp | Mahesa | 3 | 5 | selesai (#62) | Bonus |
| 11 | Nota PDF | Teslakw | 3 | 5, 7 | selesai (#53) | Bonus |
| 12 | Test tambahan dan uji manual | Mahesa | 4 | 7, 8 | selesai (#48) | MVP |
| 13 | APK, README, laporan, video | Mahesa | 4 | 9, 12, 47 | siap | MVP |
| 14 | Sinkronisasi API | Mangde | 4 | 9, 12 | selesai (#63) | Bonus |
| 28 | Setup awal Supabase | Teslakw | 4 | - | selesai | Bonus |
| 31 | Rapikan skema Supabase dan migrasinya | Mangde | 4 | 7, 8 | selesai (#51) | Bonus |
| 32 | Rapikan ringkasan hari ini dan daftar terbaru di Beranda | Teslakw | 3 | - | selesai | MVP |
| 39 | Simpan path foto kondisi di database lokal | Mangde | 4 | 9 | selesai (#61) | Bonus |
| 40 | Ambil dan tampilkan foto kondisi perangkat | Mahesa | 4 | 2, 39 | selesai (#76) | Bonus |
| 42 | Notifikasi aktivitas berkelompok dan bunyi | Teslakw | 4 | - | selesai | Bonus |
| 44 | Pisahkan Pengaturan dan Profil | Teslakw | 4 | 11 | selesai (#60) | Bonus |
| 45 | Onboarding pertama, login/akun, dan Google Sign-In | Teslakw | 4 | - | selesai (#69); Google dipisah #68 | Bonus |
| 68 | Google Sign-In setelah onboarding | Teslakw | 4 | 45 | blocked; menunggu konfigurasi OAuth | Bonus |
| 70 | Gaya onboarding mengikuti referensi | Teslakw | 4 | - | selesai (#71) | - |
| 72 | Onboarding satu layar menuju login | Teslakw | 4 | - | selesai (#73) | - |
| 74 | Lengkapi alur login dan daftar akun | Teslakw | 4 | 45 | selesai (#75) | - |
| 47 | Teks terpotong dan layout tertutup dock pada font besar | Teslakw | - | - | selesai | - |
| 49 | Rapikan tampilan notifikasi sesuai referensi | Teslakw | 4 | - | selesai | Bonus |
| 54 | Rapikan aksi detail dan desain nota PDF | Teslakw | 4 | 5, 11 | selesai (#55) | - |
| 56 | Samakan detail servis dengan pola kartu referensi | Teslakw | 4 | 5, 54 | selesai (#57) | - |
| 58 | Detail mengalir dan nota thermal 80 mm | Teslakw | 4 | 5, 11 | selesai (#59) | - |
| 64 | Perketat review gate | Teslakw | - | - | selesai (#66) | - |
| 65 | Penjaga label tiket | Teslakw | - | - | selesai (#67) | - |

Setup awal Supabase selesai di #28, skema dirapikan di #31, dan sinkronisasi selesai di #14. PR #52 dipecah menjadi #64 dan #65.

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
