# AGENTS.md

Aplikasi Flutter untuk mencatat antrean servis laptop dan HP di satu konter. Data disimpan lokal, tanpa login. Semua teks antarmuka berbahasa Indonesia.

## Baru membuka repo ini

Baca `docs/team/START-HERE.md` sebelum menyentuh kode. Tanyakan anggota yang dibantu, baca profilnya di `docs/team/`, lalu jalankan `.\scripts\next-ticket.ps1`, `.\scripts\ai-brief.ps1`, dan `.\scripts\check-ticket.ps1 <nomor>`.

Jangan menulis kode untuk tiket berlabel `blocked` atau belum berlabel `siap`. Setelah pull request dibuka, tunggu label `lulus` dari Review gate dan PR di-merge sebelum mengambil tiket berikutnya.

## Perintah

| Perintah | Kapan dipakai |
|---|---|
| `flutter pub get` | setelah `pubspec.yaml` berubah |
| `flutter run` | menjalankan di emulator atau HP |
| `flutter analyze` | wajib bersih sebelum pull request |
| `flutter test` | wajib lulus sebelum pull request |
| `.\scripts\next-ticket.ps1 -Member <nama>` | melihat tiket yang siap |
| `.\scripts\check-ticket.ps1 <nomor>` | memastikan tiket boleh dimulai |
| `.\scripts\ai-brief.ps1 -Member <nama>` | membuat brief tiket siap tempel ke AI |
| `flutter build apk --release` | membuat APK untuk tiket rilis |

## Aturan kerja

1. Satu tiket satu branch satu pull request. Nama branch `feat/<nomor>-<slug>`, contoh `feat/3-daftar-antrean`. Untuk perbaikan gunakan `fix/`, untuk dokumentasi `docs/`.
2. Baca `docs/CONTRACT.md` sebelum menulis kode. Field dan method baru diperbarui di file itu pada pull request yang sama.
3. Uang selalu `int` rupiah. Tanggal di model `DateTime`, di database epoch milidetik.
4. Status hanya maju lewat `ServiceStatus.next`. Urutan status tidak ditulis ulang di widget.
5. Widget memanggil `ServiceProvider`, provider memanggil `ServiceRepository`. Widget tidak membuka database.
6. Pesan validasi diambil dari `lib/core/validators.dart`, bukan ditulis ulang di layar.
7. Data contoh hanya ada di `InMemoryServiceRepository`. Data pelanggan asli tidak masuk kode atau test.
8. `flutter analyze` dan `flutter test` dijalankan sebelum push.

## Di mana membaca

| Kalau pekerjaannya | Baca dulu |
|---|---|
| Menentukan lingkup, prioritas, atau menerima kriteria | `docs/PRD.md` |
| Menyentuh field, tabel, status, atau ringkasan | `docs/DATA-MODEL.md` |
| Menambah atau memakai method provider dan repository | `docs/CONTRACT.md` |
| Menyentuh warna, tata letak, atau komponen | `docs/DESIGN.md` |
| Menyentuh UI, header, atau navigasi | `docs/team/UI-BRIEF.md` |
| Menulis atau menjalankan pengujian | `docs/TESTING.md` |
| Menanyakan alasan keputusan teknis | `docs/DECISIONS.md` |
| Melacak alur layer dan file | `docs/ARCHITECTURE.md` |
| Mulai berkontribusi | `CONTRIBUTING.md` |
| Melihat urutan tiket dan ketergantungan | `docs/BACKLOG.md` |
| Mengerjakan tiket sebagai anggota tim | `docs/team/README.md`, lalu profil di `docs/team/` |
| Menjadi AI pendamping anggota | `docs/team/AI-GUIDE.md` |
| Memasang atau memperbaiki toolchain | `docs/SETUP.md` |
| Menyiapkan atau memakai Supabase | `docs/SUPABASE.md` |

## Area file per orang

| Nama | File yang dipegang |
|---|---|
| Teslakw | `lib/screens/home_screen.dart`, `lib/screens/queue_list_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/screens/notifications_screen.dart`, `lib/screens/onboarding_screen.dart`, `lib/screens/login_screen.dart`, `lib/screens/register_screen.dart`, `lib/screens/forgot_password_screen.dart`, `lib/screens/verify_email_screen.dart`, `lib/screens/profile_screen.dart`, `lib/screens/settings_screen.dart`, `lib/screens/search_screen.dart`, `lib/screens/splash_screen.dart`, `lib/widgets/`, `lib/app.dart`, `lib/main.dart`, `lib/core/app_theme.dart`, `lib/core/formatters.dart`, `lib/core/settings_store.dart`, `lib/core/supabase_bootstrap.dart`, `lib/core/notification_feed.dart`, `lib/services/receipt_service.dart`, `lib/services/notification_sound.dart`, `lib/services/auth_service.dart`, `lib/providers/service_provider.dart`, `lib/providers/sync_provider.dart`, `test/core/`, `test/widgets/`, `test/services/`, `test/providers/`, `assets/`, `config/`, `supabase/`, `android/app/src/main/res/`, `AndroidManifest.xml`, `.gitignore` |
| Mangde | `lib/models/`, `lib/data/`, `lib/providers/`, `lib/core/validators.dart`, `lib/core/queue_code.dart`, `lib/services/sync_service.dart`, `lib/services/auth_service.dart`, `lib/screens/sync_screen.dart`, `supabase/migrations/` |
| Mahesa | `lib/screens/service_form_screen.dart`, `lib/screens/service_detail_screen.dart` (hanya tombol aksi), `lib/services/`, `test/`, `README.md`, `android/app/src/main/AndroidManifest.xml` |

Kalau perubahan harus menyentuh file di luar area sendiri, tulis komentar di tiket dulu dan tunggu pemilik file setuju.

## Untuk agen AI

- Mulai dari tiket: `gh issue view <nomor>`. Body tiket memuat konteks, file yang disentuh, dan kriteria selesai.
- Sebelum menulis kode, baca `docs/team/AI-GUIDE.md` dan profil anggota yang mengerjakan.
- Kalau tiket berlabel `blocked`, belum berlabel `siap`, atau prasyaratnya belum tertutup, berhenti dan jelaskan tiket mana yang harus selesai dulu.
- Setelah pull request dibuka, ingatkan anggota untuk menunggu label `lulus` dari Review gate. Jangan menyarankan tiket berikutnya sebelum PR di-merge.
- Kerjakan hanya isi tiket. Kalau menemukan kebutuhan di luar tiket, buka issue baru dan lanjutkan tiket sekarang.
- `PlaceholderView` adalah penanda sementara. Hapus saat layar terkait sudah jadi.
- Jangan menambah dependensi baru tanpa menulis alasannya di tiket.
- Kalau kontrak kurang untuk menyelesaikan tiket, perbarui `docs/CONTRACT.md` dan sebutkan di deskripsi pull request.
- Jangan mengarang nama bengkel, data pelanggan, atau angka laporan. Data contoh hanya untuk pengembangan.

## Definisi selesai

- Kriteria di tiket terpenuhi dan bisa ditunjukkan di aplikasi.
- `flutter analyze` bersih dan `flutter test` lulus.
- Perilaku baru punya test, atau alasan tertulis kenapa diuji manual.
- Dokumen terkait diperbarui bila kontrak, data, atau desain berubah.
- Pull request menulis `Closes #<nomor>` dan berisi cara menguji.
