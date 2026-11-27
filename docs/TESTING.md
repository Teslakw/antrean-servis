# Pengujian

## Menjalankan

```bash
flutter analyze
flutter test
```

Keduanya wajib lulus sebelum pull request di-merge. CI menjalankan perintah yang sama pada setiap push ke `main` dan setiap pull request.

## Test otomatis yang sudah ada

| File | Yang diuji |
|---|---|
| `test/validators_test.dart` | Nomor HP, keluhan, biaya, tanggal, normalisasi WhatsApp, parse rupiah |
| `test/formatters_test.dart` | Rupiah, tanggal singkat, tanggal lengkap, tanggal dan jam |
| `test/service_test.dart` | Nomor antrean, penanda lewat waktu, urutan status, `toMap` dan `fromMap` |
| `test/provider_test.dart` | Pemuatan data, pencarian, filter, ringkasan, nomor berikutnya |

## Daftar uji

| ID | Skenario | Harapan | Tiket |
|---|---|---|---|
| T-01 | Nomor HP kosong, 9 digit, 10 digit, 13 digit, 14 digit, huruf, spasi | Hanya 10 sampai 13 digit angka lolos | #2 |
| T-02 | Keluhan berisi spasi saja | Ditolak | #2 |
| T-03 | Biaya kosong, 0, negatif, teks | Kosong dan 0 lolos, negatif dan teks ditolak | #2 |
| T-04 | Nomor `0812...`, `62812...`, `+62812...` | Semua menjadi `62812...` | #10 |
| T-05 | Rupiah 0 dan 1250000 | `Rp 0` dan `Rp 1.250.000` | #1 |
| T-06 | Tanggal dan waktu | `27 Nov 2026` dan `27 Nov 2026, 14.05` | #1 |
| T-07 | Lewat waktu hari ke-3, hari ke-4, status selesai | Tidak, ya, tidak | #3 |
| T-08 | Langkah status tiap enum | Sesuai urutan, `diambil` menghasilkan null | #5 |
| T-09 | Simpan tiga kali | `SRV-001` sampai `SRV-003` | #6 |
| T-10 | Hapus data terakhir lalu simpan lagi | Nomor melanjutkan, tidak dipakai ulang | #6 |
| T-11 | Ringkasan dari data uji yang dihitung tangan | Tiga angka cocok | #4 |
| T-12 | Pencarian `srv-01` dan `BUDI` | Menemukan data yang tepat | #3 |
| T-13 | URL WhatsApp dari nama dan kode berisi spasi | Pesan ter-encode, nomor berawalan `62` | #10 |
| T-14 | Form kosong tekan simpan | Semua pesan validasi muncul, tidak ada data tersimpan | #2 |
| T-15 | Daftar kosong | Keadaan kosong dengan tombol aksi | #1, #3 |
| T-16 | Pencarian tanpa hasil | "Tidak ada servis yang cocok." dan tombol hapus filter | #3 |
| T-17 | Ubah status sampai `Diambil` | Timeline 5 baris, tombol status hilang | #5 |
| T-18 | Tekan "Selesai" lalu batal di dialog biaya | Status tetap `Dikerjakan` | #5 |
| T-19 | WhatsApp tidak terpasang | SnackBar dengan tombol salin pesan | #10 |
| T-20 | Rotasi layar dan skala font 1,3 | Tidak ada teks terpotong atau overflow | #1 sampai #5 |
| T-21 | Mode pesawat | Semua alur wajib tetap berjalan | #13 |

## Uji manual di perangkat

Emulator tidak cukup untuk WhatsApp dan date picker. Jalankan di minimal satu HP fisik Android 10 ke atas.

1. Pasang APK rilis, bukan debug.
2. Catat versi Android dan ukuran layar.
3. Jalankan T-14 sampai T-21 berurutan.
4. Untuk setiap kegagalan, catat langkah, hasil yang diharapkan, hasil nyata, dan tangkapan layar.
5. Simpan catatan di deskripsi pull request tiket #13.

## Format bukti

```
T-17 ubah status sampai Diambil
Perangkat: Redmi Note 10, Android 12
Hasil: timeline 5 baris (Diterima, Dicek, Dikerjakan, Selesai, Diambil),
tombol ubah status hilang setelah Diambil. Lulus.
```

Bukti berupa daftar seperti di atas, bukan kalimat "sudah dites".
