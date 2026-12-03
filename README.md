# Brave Service

Aplikasi Android untuk mencatat antrean servis laptop dan HP di satu konter. Teknisi dapat membuat servis baru, memantau status pengerjaan, melihat riwayat, dan mengecek ringkasan harian. Data disimpan lokal sehingga aplikasi tetap berjalan tanpa internet.

![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-10%2B-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/version-0.1.0-111318)

## Instal APK

APK rilis tersedia di halaman Releases:

**[Download Brave Service v0.1.0](https://github.com/Teslakw/antrean-servis/releases/latest/download/Brave-Service-v0.1.0-release.apk)**

Langkah pemasangan:

1. Unduh APK dari tautan di atas.
2. Izinkan pemasangan dari sumber tidak dikenal jika diminta.
3. Pasang dan buka aplikasi.
4. Tidak perlu login; data disimpan di perangkat.

Persyaratan: Android 10 atau lebih baru. APK pada rilis ini adalah build dari branch `release/soal`.

## Fitur

| Fitur | Keterangan |
|---|---|
| Form servis | Nama, nomor HP, jenis perangkat, merek, keluhan, tanggal, estimasi biaya |
| Nomor antrean | Dibuat otomatis dengan format `SRV-001` |
| Alur status | Diterima, dicek, dikerjakan, selesai, diambil |
| Riwayat status | Setiap perubahan status tercatat dengan waktu |
| Daftar antrean | Filter status, pencarian, penanda lewat 3 hari |
| Detail servis | Biaya final, riwayat, dan foto kondisi perangkat |
| Foto kondisi | Ambil dari kamera atau galeri, simpan di folder aplikasi |
| Ringkasan harian | Jumlah masuk, selesai, dan pendapatan |
| Data lokal | sqflite, tetap bisa dipakai offline |
| Tampilan | Target sentuh besar, font 1,3 aman, kontras terbaca |

## Tangkapan Layar

| Beranda | Antrean | Detail |
|---|---|---|
| ![Beranda](docs/team/screenshots/beranda.png) | ![Antrean](docs/team/screenshots/antrean.png) | ![Detail](docs/team/screenshots/detail.png) |

## Menjalankan dari Source

Prasyarat: Flutter stable 3.47.5 atau versi kompatibel, Dart 3.4+, dan Android SDK.

```bash
flutter pub get
flutter run
```

Perintah verifikasi:

```bash
flutter analyze
flutter test
flutter build apk --release
```

## Teknologi

- Flutter dan Material
- Provider untuk state management
- sqflite untuk database lokal
- image_picker dan path_provider untuk foto kondisi
- Android 10+

Arsitektur: widget memanggil `ServiceProvider`, provider memanggil repository, repository mengakses sqflite. Detail kontrak ada di [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) dan [docs/CONTRACT.md](docs/CONTRACT.md).

## Struktur Proyek

```text
lib/
  core/        format, validasi, tema, status
  data/        database dan repository
  models/      Service, ServiceDraft, StatusHistory
  providers/   ServiceProvider
  screens/     Beranda, Antrean, Form, Detail, Profil, Cari
  widgets/     komponen bersama
assets/        foto lokal
test/          unit dan widget test
docs/          PRD, desain, kontrak, pengujian
```

## Pengujian

- `flutter analyze` bersih
- `flutter test` 105 lulus
- Uji manual kamera/galeri perlu dilakukan di perangkat fisik

Daftar uji dan bukti manual ada di [docs/TESTING.md](docs/TESTING.md).

## Batasan Rilis

- Satu perangkat, data lokal. Belum ada sinkronisasi antarperangkat.
- Belum ada login.
- Belum ada WhatsApp dan nota PDF pada build ini.
- Foto kondisi disimpan lokal dan ikut terhapus jika data aplikasi dihapus.
- Nama bengkel, alamat, dan logo belum ditentukan.

## Branch

- `release/soal` — build bersih untuk kebutuhan tugas dan APK di halaman Releases.
- `demo/full-fitur` — eksperimen fitur tambahan.
- `main` — riwayat pengembangan.

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [PRD](docs/PRD.md) | Lingkup dan aturan bisnis |
| [Arsitektur](docs/ARCHITECTURE.md) | Layer dan alur data |
| [Data Model](docs/DATA-MODEL.md) | Skema database |
| [Kontrak](docs/CONTRACT.md) | Kontrak model, provider, repository |
| [Desain](docs/DESIGN.md) | Palet, tipografi, komponen |
| [Pengujian](docs/TESTING.md) | Daftar uji dan hasil |
| [Setup](docs/SETUP.md) | Toolchain dan pemasangan |
| [Keputusan](docs/DECISIONS.md) | Alasan keputusan teknis |
