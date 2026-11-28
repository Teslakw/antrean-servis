# Brave Service

Aplikasi Flutter untuk konter servis laptop dan HP. Mencatat perangkat masuk, memindahkan status pengerjaan, mengirim kabar lewat WhatsApp, dan menampilkan ringkasan harian. Data disimpan di perangkat, jadi aplikasi tetap jalan tanpa internet.

Baru clone repo? Jalankan `.\scripts\onboard.ps1 -Member <nama>` atau baca [docs/team/START-HERE.md](docs/team/START-HERE.md).

Status proyek: kerangka aplikasi. Kontrak data, model, provider dengan data contoh, tema, dan navigasi sudah ada. Layar masih placeholder dan dikerjakan lewat tiket.

## Menjalankan

```bash
flutter pub get
flutter run
```

Butuh Flutter stable dengan Dart 3.4 atau lebih baru. Target utama Android 10 ke atas. Versi toolchain yang diuji dan langkah pemasangan ada di [docs/SETUP.md](docs/SETUP.md).

## Perintah lain

```bash
flutter analyze     # wajib bersih sebelum pull request
flutter test        # wajib lulus sebelum pull request
flutter build apk --release
```

## Dokumen

| Dokumen | Isi |
|---|---|
| [docs/PRD.md](docs/PRD.md) | Lingkup, aturan bisnis, kriteria terima |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Layer, alur data, peta folder |
| [docs/DATA-MODEL.md](docs/DATA-MODEL.md) | Skema database, enum, aturan turunan |
| [docs/CONTRACT.md](docs/CONTRACT.md) | Kontrak model, provider, repository |
| [docs/DESIGN.md](docs/DESIGN.md) | Arah visual, palet, komponen |
| [docs/TESTING.md](docs/TESTING.md) | Daftar uji dan checklist manual |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Alasan keputusan teknis |
| [docs/BACKLOG.md](docs/BACKLOG.md) | Ringkasan tiket dan urutannya |
| [docs/team/README.md](docs/team/README.md) | Pembagian tiket per orang dan urutan pengerjaan |
| [docs/team/START-HERE.md](docs/team/START-HERE.md) | Langkah pertama setelah clone, untuk manusia dan AI |
| [docs/team/REVIEW-GATE.md](docs/team/REVIEW-GATE.md) | Pemeriksaan otomatis setiap pull request |
| [docs/team/UI-BRIEF.md](docs/team/UI-BRIEF.md) | Baseline UI yang disetujui dan aturan branch |
| [docs/SUPABASE.md](docs/SUPABASE.md) | Setup awal Supabase, skema, RLS, dan config |
| [docs/SETUP.md](docs/SETUP.md) | Versi toolchain dan cara memasang lingkungan |
| [AGENTS.md](AGENTS.md) | Aturan kerja untuk agen AI |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Alur branch, commit, pull request |

## Struktur

```text
lib/
  core/        format, validasi, tema, warna status, nomor antrean
  models/      Service, ServiceDraft, StatusHistory, enum
  data/        kontrak repository dan versi in-memory
  providers/   ServiceProvider sebagai sumber data layar
  screens/     empat halaman
  widgets/     komponen bersama
test/          unit test untuk logic yang sudah ada
docs/          dokumen proyek
```

## Batasan yang diketahui

- Data sudah tersimpan di sqflite pada perangkat dan bertahan setelah aplikasi ditutup. Enam data contoh hanya dipakai di test, tidak muncul di aplikasi.
- Form servis masih placeholder (tiket #2), jadi entri baru belum bisa dibuat dari antarmuka. `PlaceholderView` dihapus setelah layar itu selesai.
- Belum ada login. Satu perangkat dipakai bergantian di konter.
- Belum ada sinkronisasi antarperangkat. API hanya dikerjakan kalau MVP selesai.
- Nama bengkel, alamat, dan logo belum ditentukan, jadi nota memakai placeholder.
