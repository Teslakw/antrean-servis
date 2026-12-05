<p align="center">
  <img src="assets/images/logo-brave.png" width="92" alt="Brave Service" />
</p>

<h1 align="center">Brave Service</h1>

<p align="center">
  Aplikasi Android untuk mencatat antrean servis laptop dan HP di satu konter.
</p>

<p align="center">
  <a href="https://github.com/Teslakw/antrean-servis/releases/latest">
    <img src="https://img.shields.io/badge/Download-APK%20v0.1.0-111318?style=for-the-badge&logo=android&logoColor=white" alt="Download APK" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Android-10%2B-3DDC84?logo=android&logoColor=white" alt="Android 10+" />
  <img src="https://img.shields.io/badge/version-0.1.0-111318" alt="Version 0.1.0" />
  <img src="https://img.shields.io/badge/tests-106%20lulus-2E7D32" alt="106 tests" />
</p>

## Daftar Isi

- [Tentang](#tentang)
- [Download dan Instal](#download-dan-instal)
- [Fitur](#fitur)
- [Alur Aplikasi](#alur-aplikasi)
- [Alur Status](#alur-status)
- [Arsitektur](#arsitektur)
- [Model Data](#model-data)
- [Struktur Proyek](#struktur-proyek)
- [Tangkapan Layar](#tangkapan-layar)
- [Menjalankan dari Source](#menjalankan-dari-source)
- [Pengujian](#pengujian)
- [Batasan](#batasan)
- [Troubleshooting](#troubleshooting)
- [Branch dan Rilis](#branch-dan-rilis)
- [Dokumentasi](#dokumentasi)
- [Kontributor](#kontributor)

## Tentang

Brave Service membantu teknisi konter mencatat perangkat yang masuk, memantau status pengerjaan, menyimpan riwayat, dan melihat ringkasan harian. Data disimpan lokal sehingga aplikasi tetap berjalan tanpa internet.

Aplikasi ini dibuat untuk alur kerja singkat di meja servis: input cepat, status yang jelas, dan riwayat yang bisa dicek saat pelanggan bertanya.

**Status:** rilis tugas, APK tersedia di GitHub Releases.  
**Panduan bergambar:** [docs/GUIDE.md](docs/GUIDE.md)  
**Rekap kontribusi tim:** [KONTRIBUSI.md](KONTRIBUSI.md)

## Download dan Instal

APK rilis tersedia di GitHub Releases:

**[Download Brave Service v0.1.0](https://github.com/Teslakw/antrean-servis/releases/latest/download/Brave-Service-v0.1.0-release.apk)**

Informasi file:

| Item | Nilai |
|---|---|
| Nama file | `Brave-Service-v0.1.0-release.apk` |
| Ukuran | sekitar 51,3 MB |
| Android minimum | Android 10 |
| Versi | 0.1.0 |
| SHA-256 | `732A8C6457618C89D8FB813D5CAFDE6E17D4C0A4F18E4B3A648935E3E5D586FF` |

Langkah instal:

1. Unduh APK dari tautan di atas.
2. Buka file APK.
3. Jika diminta, izinkan pemasangan dari sumber tidak dikenal untuk aplikasi pemasang.
4. Pilih **Install** lalu buka **Brave Service**.
5. Tidak perlu login. Data tersimpan di perangkat.

Instal lewat ADB:

```bash
adb install -r Brave-Service-v0.1.0-release.apk
```

> Repo ini private. Link download harus dibuka dengan akun GitHub yang memiliki akses ke repo.

## Fitur

| Fitur | Keterangan |
|---|---|
| Form servis | Nama pelanggan, nomor HP, jenis perangkat, merek, keluhan, tanggal masuk, estimasi biaya |
| Validasi input | Nomor HP, keluhan, merek, biaya, dan tanggal dicek sebelum disimpan |
| Nomor antrean | Dibuat otomatis dengan format `SRV-001` |
| Alur status | `Diterima -> Dicek -> Dikerjakan -> Selesai -> Diambil` |
| Riwayat status | Setiap perubahan mencatat status asal, tujuan, dan waktu |
| Biaya final | Wajib saat status menjadi `Selesai`, memakai estimasi sebagai nilai awal |
| Daftar antrean | Urut tanggal masuk terbaru, filter status, pencarian nama/kode |
| Lewat waktu | Penanda otomatis untuk servis yang melewati 3 hari |
| Detail servis | Data pelanggan, perangkat, keluhan, biaya, foto kondisi, dan timeline |
| Foto kondisi | Ambil dari kamera atau galeri; file disalin ke folder dokumen aplikasi |
| Ringkasan harian | Jumlah masuk, selesai, dan pendapatan |
| Offline-first | Database sqflite lokal, tetap bisa dipakai tanpa internet |

## Alur Aplikasi

```mermaid
flowchart TD
    A[Beranda] --> B[Servis baru]
    A --> C[Antrean]
    A --> D[Cari]
    B --> E[Form servis]
    E --> F[Simpan]
    F --> G[Nomor SRV dibuat]
    G --> H[Detail servis]
    C --> H
    D --> H
    H --> I[Ubah status]
    I --> J{Selesai?}
    J -- Ya --> K[Isi biaya final]
    J -- Tidak --> H
    K --> H
    H --> L[Riwayat bertambah]
    H --> M[Foto kondisi]
```

Urutan pemakaian singkat:

| Langkah | Layar | Hasil |
|---|---|---|
| 1 | Beranda | Melihat ringkasan hari ini dan antrean berikutnya |
| 2 | Form servis | Mengisi data pelanggan dan perangkat |
| 3 | Simpan | Nomor antrean otomatis dan detail terbuka |
| 4 | Detail | Memajukan status dan melihat riwayat |
| 5 | Selesai | Mengisi biaya final |
| 6 | Antrean/Cari | Menemukan servis saat pelanggan datang |

## Alur Status

```mermaid
stateDiagram-v2
    [*] --> Diterima
    Diterima --> Dicek
    Dicek --> Dikerjakan
    Dikerjakan --> Selesai
    Selesai --> Diambil
    Diambil --> [*]
```

Aturan utama:

- Status hanya maju satu langkah.
- `Selesai` wajib memiliki biaya final.
- Status tidak bisa diubah setelah `Diambil`.
- Setiap perubahan status menulis satu baris riwayat.

## Arsitektur

```mermaid
flowchart LR
    UI[Screen / Widget] --> P[ServiceProvider]
    P --> R[ServiceRepository]
    R --> DB[(sqflite)]
    UI --> PS[PhotoStorage]
    PS --> FS[(Folder foto aplikasi)]
    H[StatusHistory] --- DB
```

- Widget tidak membuka database langsung.
- `ServiceProvider` menjadi sumber data untuk semua layar.
- Repository menangani query dan transaksi.
- `PhotoStorage` menyalin foto ke dokumen aplikasi, bukan cache.
- Detail kontrak ada di [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) dan [docs/CONTRACT.md](docs/CONTRACT.md).

## Model Data

```mermaid
erDiagram
    SERVICES ||--o{ STATUS_HISTORY : mencatat
    SERVICES {
        int id PK
        int queue_seq
        string queue_code
        string customer_name
        string phone
        string device_type
        string brand
        text complaint
        text photo_path
        int estimated_cost
        int final_cost
        string status
        int date_in
        int date_done
        int date_taken
    }
    STATUS_HISTORY {
        int id PK
        int service_id FK
        string from_status
        string to_status
        int changed_at
        text note
    }
```

Kolom waktu disimpan sebagai epoch milidetik di sqflite. Uang disimpan sebagai `int` rupiah.

## Struktur Proyek

```text
lib/
  core/        format, validasi, tema, status, queue code
  data/        database, DAO, repository
  models/      Service, ServiceDraft, StatusHistory, enum
  providers/   ServiceProvider
  screens/     Beranda, Antrean, Form, Detail, Profil, Cari
  services/    PhotoStorage
  widgets/     komponen bersama
assets/
  images/      foto perangkat dan logo
test/          unit test dan widget test
docs/          PRD, desain, kontrak, pengujian
```

## Tangkapan Layar

| Beranda | Servis terbaru | Antrean | Detail |
|---|---|---|---|
| ![Beranda](docs/guide-images/01-beranda.png) | ![Kartu servis dengan foto asli](docs/guide-images/09-beranda-kartu.png) | ![Antrean](docs/guide-images/02-antrean.png) | ![Detail](docs/guide-images/05-detail.png) |

Kartu servis memakai foto kondisi yang diunggah. Aset perangkat hanya menjadi fallback bila servis belum memiliki foto.

## Teknologi

| Bagian | Teknologi |
|---|---|
| UI | Flutter Material |
| State | Provider / ChangeNotifier |
| Database | sqflite |
| Foto | image_picker, path_provider |
| Format | intl untuk rupiah dan tanggal Indonesia |
| Target | Android 10+ |

## Menjalankan dari Source

Prasyarat:

- Flutter stable 3.47.5 atau versi kompatibel
- Dart 3.4+
- Android SDK
- Perangkat/emulator Android 10+

```bash
flutter pub get
flutter run
```

Perintah verifikasi:

```bash
flutter analyze
flutter test
```

Build APK release:

```bash
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Pengujian

- `flutter analyze`: bersih
- `flutter test`: **105 test lulus**
- Cakupan: model, provider, DAO, repository, form, daftar, detail, foto, dan alur penuh
- Uji manual yang masih diperlukan: kamera/galeri di HP fisik, rotasi, dan skala font 1,3

Daftar uji lengkap ada di [docs/TESTING.md](docs/TESTING.md).

## Batasan

- Data hanya tersimpan di satu perangkat. Belum ada sinkronisasi antarperangkat.
- Belum ada login atau akun.
- Belum ada WhatsApp dan nota PDF pada build `release/soal` ini.
- Foto kondisi tersimpan lokal dan ikut hilang jika data aplikasi dihapus.
- Nama bengkel, alamat, dan logo belum ditentukan.
- APK rilis memakai konfigurasi signing pengembangan; bukan paket Play Store.

## Troubleshooting

**APK tidak bisa dipasang**

- Pastikan Android 10 atau lebih baru.
- Izinkan pemasangan dari sumber tidak dikenal.
- Uninstall versi lama jika tanda tangan APK berbeda, lalu pasang ulang.

**Kamera tidak terbuka**

- Periksa izin kamera di pengaturan aplikasi.
- Coba pilih dari galeri sebagai alternatif.

**Data ingin dihapus**

- Data tersimpan lokal. Menghapus data aplikasi atau uninstal aplikasi akan menghapus data servis dan foto terkait.

**Build gagal karena plugin**

- Jalankan `flutter pub get`.
- Pastikan versi Flutter dan Android SDK sesuai [docs/SETUP.md](docs/SETUP.md).

## Branch dan Rilis

| Branch | Isi |
|---|---|
| `release/soal` | Build bersih untuk kebutuhan tugas dan APK di GitHub Releases |
| `demo/full-fitur` | Eksperimen fitur tambahan |
| `main` | Riwayat pengembangan terbaru |

Alur rilis:

```text
release/soal -> build APK -> GitHub Release v0.1.0 -> download/install
```

## Dokumentasi

| Dokumen | Isi |
|---|---|
| [Kontribusi tim](KONTRIBUSI.md) | Jumlah PR/tiket per anggota, fitur, dan fix |
| [Panduan bergambar](docs/GUIDE.md) | Alur pemakaian dengan screenshot setiap layar |
| [PRD](docs/PRD.md) | Lingkup, aturan bisnis, kriteria terima |
| [Arsitektur](docs/ARCHITECTURE.md) | Layer dan alur data |
| [Data Model](docs/DATA-MODEL.md) | Skema database dan enum |
| [Kontrak](docs/CONTRACT.md) | Kontrak model, provider, repository |
| [Desain](docs/DESIGN.md) | Palet, tipografi, komponen |
| [Pengujian](docs/TESTING.md) | Daftar uji dan hasil manual |
| [Setup](docs/SETUP.md) | Toolchain dan pemasangan |
| [Keputusan](docs/DECISIONS.md) | Alasan keputusan teknis |
| [Kontribusi](CONTRIBUTING.md) | Alur branch dan pull request |

## Kontributor

- [@Teslakw](https://github.com/Teslakw) - beranda, daftar, detail, komponen, nota, dan integrasi UI
- [@PonMaplee](https://github.com/PonMaplee) - database, provider, aturan status, sinkronisasi
- [@kadekmahesa28](https://github.com/kadekmahesa28) - form, WhatsApp, foto kondisi, pengujian

## Lisensi

Belum ada lisensi open source yang ditetapkan untuk repositori ini. Hubungi pemilik repo sebelum menggunakan ulang kode atau aset.
