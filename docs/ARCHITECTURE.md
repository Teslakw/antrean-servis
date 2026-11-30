# Arsitektur

## Alur

```text
Layar (screens, widgets)
        |
        v
ServiceProvider (ChangeNotifier)
        |
        v
ServiceRepository (kontrak)
        |
        v
InMemoryServiceRepository  ->  SqfliteServiceRepository (tiket #6)
```

Aturan arah: lapisan atas boleh tahu lapisan bawah, lapisan bawah tidak tahu lapisan atas. Widget tidak membuka database dan tidak menyusun query.

## File

```text
lib/
  main.dart                     menyiapkan locale, provider, aplikasi
  app.dart                      MaterialApp dan navigasi bawah
  core/
    app_theme.dart              warna dan tema
    formatters.dart             rupiah, tanggal, waktu
    queue_code.dart             format SRV-001
    status_meta.dart            warna badge per status
    validators.dart             validasi form dan normalisasi nomor
  models/
    enums.dart                  ServiceStatus, DeviceType
    service.dart                Service, ServiceDraft
    status_history.dart         satu baris riwayat
    daily_summary.dart          angka ringkasan
  data/
    service_repository.dart     kontrak dan implementasi in-memory
  providers/
    service_provider.dart       daftar, filter, pencarian, ringkasan
  screens/
    home_screen.dart
    queue_list_screen.dart
    service_form_screen.dart
    service_detail_screen.dart
  widgets/
    placeholder_view.dart       penanda sementara
```

## State

`ServiceProvider` memegang seluruh data yang ditampilkan. Layar membaca dengan `context.watch<ServiceProvider>()` dan memanggil aksi dengan `context.read<ServiceProvider>()`. Tidak ada state data di dalam `StatefulWidget` layar, kecuali state lokal form dan posisi tab.

`LoadState` memberi tiga keadaan yang dipakai layar: `loading`, `ready`, `error`.

Pencarian dan filter dijalankan di provider, bukan di widget. Alasannya, aturan pencarian hanya ada di satu tempat dan bisa diuji tanpa membangun UI.

## Kenapa in-memory dulu

Layar butuh data untuk dibangun. `InMemoryServiceRepository.seeded()` memberi enam data contoh supaya pekerjaan tampilan tidak menunggu database. Implementasi sqflite masuk di tiket #6 dengan interface yang sama, sehingga layar tidak berubah.

Data in-memory hilang saat aplikasi ditutup. Ini bukan bug, dan tidak boleh dipakai di APK yang dikumpulkan.

## Rencana sqflite

1. `AppDatabase` membuka file database, menjalankan `onCreate`, dan menyimpan versi.
2. `ServiceDao` memegang query. Insert servis memakai transaksi untuk nomor antrean.
3. `SqfliteServiceRepository` mengimplementasikan `ServiceRepository` dan memetakan baris dengan `Service.fromMap`.
4. `main.dart` mengganti `InMemoryServiceRepository` dengan implementasi sqflite.
5. Data contoh in-memory tetap dipakai di test, bukan di aplikasi.

Skema lengkap ada di `docs/DATA-MODEL.md`.

## Penanganan galat

- Repository melempar exception untuk kesalahan yang tidak bisa diperbaiki di layar.
- Provider menangkap, mengisi `errorMessage` dengan kalimat untuk pengguna, dan mengubah `state` menjadi `error`.
- Layar menampilkan `ErrorState` dengan tombol "Coba lagi" yang memanggil `load()`.
- Detail teknis hanya masuk `debugPrint` di mode debug, tidak di rilis.

## Menambah fitur

1. Tentukan apakah fitur mengubah model atau kontrak. Kalau ya, perbarui `docs/DATA-MODEL.md` atau `docs/CONTRACT.md` lebih dulu.
2. Tambahkan method di repository, lalu di provider.
3. Tulis test untuk logic baru.
4. Bangun layar yang memakai provider.
5. Jalankan `flutter analyze` dan `flutter test`.

## Performa

Jumlah data realistis untuk satu konter adalah ratusan sampai beberapa ribu baris. Filter di memori masih cukup sampai sekitar 2.000 baris. Kalau daftar mulai lambat, pindahkan filter dan pencarian ke query database, lalu perbarui `docs/CONTRACT.md`.

## Supabase dan sinkronisasi

- `lib/core/supabase_bootstrap.dart` membaca `SUPABASE_URL` dan key dari `--dart-define`. Kalau kosong, aplikasi tetap memakai data lokal.
- `main.dart` menginisialisasi Supabase hanya bila nilai itu tersedia, lalu mendaftarkan `SyncProvider`.
- Skema remote ada di `supabase/migrations/`. RLS hanya mengizinkan role `authenticated`.
- `SyncService` (`lib/services/sync_service.dart`) menarik baris remote lebih dulu, lalu mendorong baris `is_dirty`. Konflik memakai `updated_at` terbaru menang.
- `client_id` di Supabase berasal dari `remote_id` UUID lokal. Kode antrean final berasal dari sequence server.
- Login email ada di `lib/screens/sync_screen.dart` lewat `SupabaseAuthService`. Entry dari Pengaturan ditambahkan pemilik layar.

## Batasan

- Satu perangkat, tanpa sinkronisasi.
- Tanpa login, jadi siapa pun yang memegang HP bisa mengubah data.
- Jam mengikuti perangkat. Kalau tanggal perangkat diubah, penanda lewat waktu ikut bergeser.
