# Pengujian

## Menjalankan

```bash
flutter analyze
flutter test
```

Keduanya wajib lulus sebelum pull request di-merge. CI menjalankan perintah yang sama pada setiap push ke `main` dan setiap pull request.

Hasil 2 Desember 2026: `flutter test` 173 lulus. `flutter analyze` bersih di Flutter 3.47.5.

## Test otomatis yang sudah ada

| File | Yang diuji |
|---|---|
| `test/validators_test.dart` | Nomor HP, keluhan, biaya, tanggal, normalisasi WhatsApp, parse rupiah |
| `test/formatters_test.dart` | Rupiah, tanggal singkat, tanggal lengkap, tanggal dan jam |
| `test/service_test.dart` | Nomor antrean, penanda lewat waktu, urutan status, `toMap` dan `fromMap` |
| `test/provider_test.dart` | Pemuatan data, pencarian, filter, ringkasan, nomor berikutnya, keadaan galat, `findById` |
| `test/data/service_dao_test.dart` | Nomor antrean, riwayat, foreign key, `photoPath`, `remoteId`, `isDirty`, data bertahan setelah database dibuka ulang |
| `test/data/app_database_test.dart` | Versi database 3, kolom foto dan sinkron, migrasi v1/v2 ke v3 tanpa kehilangan data |
| `test/data/remote_id_test.dart` | Format UUID v4 dan tidak berulang |
| `test/services/sync_service_test.dart` | Dorong, tarik, konflik `updated_at`, kode server, penomoran ulang baris bentrok |
| `test/providers/sync_provider_test.dart` | Fase login, logout, pending, sinkron, pesan galat |
| `test/widgets/sync_screen_test.dart` | Form login, validasi, status sinkron, tombol sinkron |
| `test/data/sqflite_service_repository_test.dart` | Transisi status, rollback, urutan riwayat, `photoPath`, galat database |
| `test/full_flow_test.dart` | Alur penuh, pencarian, filter, ringkasan, persistensi |
| `test/widgets/service_form_screen_test.dart` | Validasi, simpan, tombol tidak dobel, locale date picker, lebar 360 dan font 1,3 |
| `test/widgets/service_detail_screen_test.dart` | Info servis, transisi status, dialog biaya, tombol nota dan WhatsApp |
| `test/services/receipt_service_test.dart` | PDF nota dibuat dari data servis |
| `test/services/photo_storage_test.dart` | Ambil, salin, hapus, dan fallback foto kondisi |
| `test/services/whatsapp_service_test.dart` | Isi pesan, normalisasi nomor, tautan `wa.me`, dan encoding |
| `test/widgets/settings_screen_test.dart` | Toggle pengaturan, reset dua konfirmasi, routing gear vs Profil |
| `test/widgets/onboarding_screen_test.dart` | Tiga halaman onboarding, lewati, dan flag first-run |
| `test/widgets/login_screen_test.dart` | Login gagal, daftar, lupa password, verifikasi, guest, dan logout |
| `test/widgets/onboarding_screen_test.dart` | Onboarding satu layar, tombol lanjut, dan first-run |
| `test/widgets/queue_list_screen_test.dart` | Pencarian, filter, keadaan kosong |
| `test/widgets/notifications_screen_test.dart` | Grup dan aktivitas notifikasi |
| `test/widgets/shared_widgets_test.dart` | Ringkasan dan dock tanpa overflow |
| `test/widgets/splash_screen_test.dart` | Splash selesai otomatis |
| `test/core/notification_feed_test.dart` | Event notifikasi dan label grup |

## Daftar uji

| ID | Skenario | Harapan | Tiket | Status |
|---|---|---|---|---|
| T-01 | Nomor HP kosong, 9 digit, 10 digit, 13 digit, 14 digit, huruf, spasi | Hanya 10 sampai 13 digit angka lolos | #2 | Lulus otomatis |
| T-02 | Keluhan berisi spasi saja | Ditolak | #2 | Lulus otomatis |
| T-03 | Biaya kosong, 0, negatif, teks | Kosong dan 0 lolos, negatif dan teks ditolak | #2 | Lulus otomatis |
| T-04 | Nomor `0812...`, `62812...`, `+62812...` | Semua menjadi `62812...` | #10 | Lulus otomatis |
| T-05 | Rupiah 0 dan 1250000 | `Rp 0` dan `Rp 1.250.000` | #1 | Lulus otomatis |
| T-06 | Tanggal dan waktu | `27 Nov 2026` dan `27 Nov 2026, 14.05` | #1 | Lulus otomatis |
| T-07 | Lewat waktu hari ke-3, hari ke-4, status selesai | Tidak, ya, tidak | #3 | Lulus otomatis |
| T-08 | Langkah status tiap enum | Sesuai urutan, `diambil` menghasilkan null | #5 | Lulus otomatis |
| T-09 | Simpan tiga kali | `SRV-001` sampai `SRV-003` | #6 | Lulus otomatis |
| T-10 | Hapus data terakhir lalu simpan lagi | Nomor melanjutkan, tidak dipakai ulang | #6 | Lulus otomatis |
| T-11 | Ringkasan dari data uji yang dihitung tangan | Tiga angka cocok | #4 | Lulus otomatis |
| T-12 | Pencarian `srv-01` dan `BUDI` | Menemukan data yang tepat | #3 | Lulus otomatis |
| T-13 | URL WhatsApp dari nama dan kode berisi spasi | Pesan ter-encode, nomor berawalan `62` | #10 | Lulus otomatis |
| T-14 | Form kosong tekan simpan | Semua pesan validasi muncul, tidak ada data tersimpan | #2 | Lulus manual |
| T-15 | Daftar kosong | Keadaan kosong dengan tombol aksi | #1, #3 | Lulus manual |
| T-16 | Pencarian tanpa hasil | "Tidak ada servis yang cocok." dan tombol hapus filter | #3 | Lulus manual, catatan copy |
| T-17 | Ubah status sampai `Diambil` | Timeline 5 baris, tombol status hilang | #5 | Lulus manual |
| T-18 | Tekan "Selesai" lalu batal di dialog biaya | Status tetap `Dikerjakan` | #5 | Lulus manual |
| T-19 | WhatsApp tidak terpasang | SnackBar dengan tombol salin pesan | #10 | Lulus otomatis (fallback); uji HP fisik menunggu #13 |
| T-20 | Rotasi layar dan skala font 1,3 | Tidak ada teks terpotong atau overflow | #1 sampai #5 | Bug #47 |
| T-21 | Mode pesawat | Semua alur wajib tetap berjalan | #13 | Lulus manual |
| T-22 | Bagikan nota PDF | Tombol hanya muncul di `Selesai`/`Diambil`; slip thermal 80 mm memuat semua field dan nama file `nota-<kode>.pdf` | #11 | Lulus otomatis + manual emulator |
| T-27 | Onboarding first-run | Satu layar, `Lanjut` menuju login, guest bisa lanjut, flag tersimpan | #45, #72 | Lulus otomatis + emulator |
| T-28 | Login email dan logout | Login gagal berpesan; logout kembali ke tamu tanpa menghapus data | #45 | Lulus otomatis; login sukses manual dengan akun Supabase |
| T-29 | Daftar, lupa password, verifikasi email | Form valid, tautan reset terkirim, verifikasi lewat email bukan kode palsu | #74 | Lulus otomatis; uji email nyata manual |
| T-30 | Foto kondisi perangkat | Kamera/galeri, preview, hapus, file hilang, dan fallback aset | #40 | Lulus otomatis; uji kamera HP manual |
| T-23 | Simpan servis dengan path foto dan tanpa foto | Path tersimpan apa adanya, yang kosong tetap null | #39 | Lulus otomatis |
| T-24 | Buka database versi 1 berisi data lama | Naik ke versi terbaru, baris lama utuh, `photo_path` null | #39 | Lulus otomatis |
| T-25 | Simpan servis baru | `remoteId` UUID unik, `is_dirty` 1, `synced_at` null | #14 | Lulus otomatis |
| T-26 | Buka database versi 1 atau 2 | Naik ke versi 3, kolom sinkron ada, data lama utuh | #14 | Lulus otomatis |
| T-27 | Sinkron pertama setelah buat servis offline | Kode lokal berganti kode server, `is_dirty` 0 | #14 | Lulus otomatis |
| T-28 | Dua perangkat membuat kode antrean sama | Baris sementara dinomori ulang, kode server menang | #14 | Lulus otomatis |
| T-29 | Remote lebih baru dari lokal dirty | Remote menang dan konflik tercatat | #14 | Lulus otomatis |
| T-30 | Lokal lebih baru dari remote | Lokal dipertahankan lalu didorong | #14 | Lulus otomatis |
| T-31 | Login email salah | "Email atau password salah." | #14 | Lulus otomatis |
| T-32 | Login benar lalu tekan sinkron | Status, jumlah pending, dan hasil tampil | #14 | Lulus otomatis |
| T-33 | Sinkron dua perangkat fisik | Servis dan status muncul di kedua perangkat | #14 | Belum diuji, menunggu perangkat dan kredensial |

## Uji manual di perangkat

Emulator tidak cukup untuk WhatsApp dan date picker. Jalankan di minimal satu HP fisik Android 10 ke atas.

1. Pasang APK rilis, bukan debug.
2. Catat versi Android dan ukuran layar.
3. Jalankan T-14 sampai T-22 berurutan.
4. Untuk setiap kegagalan, catat langkah, hasil yang diharapkan, hasil nyata, dan tangkapan layar.
5. Simpan catatan di komentar issue tiket uji dan deskripsi pull request.

## Format bukti

```
T-17 ubah status sampai Diambil
Perangkat: Redmi Note 10, Android 12
Hasil: timeline 5 baris (Diterima, Dicek, Dikerjakan, Selesai, Diambil),
tombol ubah status hilang setelah Diambil. Lulus.
```

Bukti berupa daftar seperti di atas, bukan kalimat "sudah dites".

## Hasil uji manual 29 November 2026

Perangkat: Infinix X6879, Android 16 (API 36), layar 1208x2644, APK rilis.

- T-14 form kosong tekan simpan: pesan nama, nomor HP, merek, dan keluhan muncul; tetap di form; tidak ada data tersimpan. Lulus.
- T-15 daftar kosong: tampil "Belum ada servis" dan tombol "Servis baru". Lulus.
- T-16 pencarian tanpa hasil: layar Cari menampilkan "Tidak ada servis yang cocok" dan tombol "Hapus pencarian". Daftar Antrean memakai "Tidak ada hasil" dan "Hapus filter"; alur tetap berjalan. Lulus dengan catatan copy.
- T-17 ubah status sampai Diambil: SRV-001 Diterima, Dicek, Dikerjakan, Selesai (biaya final Rp 350.000), Diambil; timeline 5 baris; tombol ubah status hilang. Lulus.
- T-18 tekan "Ubah ke Selesai" lalu Batal: status tetap Dikerjakan; biaya final tetap "Belum ada". Lulus.
- T-19 WhatsApp tidak terpasang: belum diuji karena fitur WhatsApp belum ada (#10).
- T-20 rotasi dan skala font 1,3: gagal. "Pendapatan" terpotong di Beranda; kartu Beranda dan Antrean tertutup dock di lanskap; detail lanskap menyisakan sekitar 220 px untuk konten. Bukti di #47.
- T-21 mode pesawat: SRV-002 berhasil dibuat, status maju ke Dicek, pencarian "Offline" menemukan data; alur lokal berjalan. Lulus. Diuji lebih awal karena #13 belum dikerjakan.

## Hasil uji manual 30 November 2026

- T-22 nota PDF: slip thermal 80 mm berhasil dibuat dari data servis contoh; teks yang terbaca memuat `[NAMA BENGKEL]`, SRV-007, pelanggan, nomor HP, perangkat, keluhan, tanggal masuk/selesai, status, estimasi, dan biaya final. Share sheet Android menampilkan `nota-SRV-007.pdf`, dan Print preview membuka PDF dengan isi terbaca. Tombol hanya tampil di `Selesai`/`Diambil`; setelah `Diambil`, tombol ubah status hilang dan hanya tombol nota tersisa. Lulus di emulator Android 15 (API 35).
- T-13 dan T-19 WhatsApp: isi pesan, normalisasi nomor, encoding tautan, dan fallback SnackBar dengan tombol salin lulus otomatis lewat `test/services/whatsapp_service_test.dart` dan test widget detail. Uji buka WhatsApp di HP fisik menunggu #13.

## Bug terbuka

- Tidak ada bug terbuka yang menghalangi alur wajib. #47 (T-20) sudah diperbaiki lewat commit `ac209d5`; uji ulang di perangkat fisik masuk #13.
