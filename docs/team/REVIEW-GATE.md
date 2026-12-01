# Review Gate

Setiap pull request diperiksa otomatis oleh workflow `Review gate`. Hasilnya muncul sebagai komentar dan label di PR. Syarat merge bukan label semata: check `gate` dan `analyze-and-test` harus hijau, dan ada satu approval dari Teslakw.

## Yang diperiksa

| Pemeriksaan | Gagal bila |
|---|---|
| PR menautkan tepat satu tiket | Deskripsi tidak berisi tepat satu `Closes #<nomor>`. Kata `Fixes` dan `Resolves` juga dihitung |
| Tiket masih terbuka | Tiket sudah ditutup atau tidak ditemukan |
| Label PIC | Tiket tidak punya label `owner`, `mangde`, atau `mahesa`, atau punya lebih dari satu |
| Label siap | Tiket tidak berlabel `siap`, atau masih berlabel `blocked` |
| Pembuat PR | Pembuat bukan PIC dan bukan assignee tiket. Teslakw sebagai pemilik repo dikecualikan |
| Nama branch | Branch tidak diawali `feat/<nomor>-`, `fix/<nomor>-`, atau `docs/<nomor>-` untuk nomor tiket yang ditautkan |
| Prasyarat | Masih ada tiket di baris `Tergantung:` atau di bagian `## Tergantung pada` yang belum ditutup |
| File sensitif | Ada `.env`, `local.properties`, keystore, atau `google-services.json` |
| Area file | Ada file di luar area PIC |
| Ringkasan | Bagian `## Ringkasan` kosong atau kurang dari 20 karakter |
| Cara menguji | Bagian `## Cara menguji` kosong atau kurang dari 20 karakter |
| Analyze | `flutter analyze` gagal |
| Test | `flutter test` gagal |

Gate membaca setiap baris yang memuat `Tergantung:`, bukan hanya baris pertama. Nomor di bagian `## Tergantung pada` ikut dihitung. Nomor yang hanya disebut di bagian lain, misalnya Status atau Catatan, tidak dihitung.

Peringatan, bukan kegagalan:

- Kode di `lib/` berubah tanpa perubahan di `test/`.
- PR mengubah lebih dari 400 baris.

## Area file

Sumber kebenaran adalah `.github/scripts/review-policy.json`. Tabel ini menyalin isi file itu. Mengubah area harus lewat pull request yang disetujui pemilik repo, dengan mengubah file itu.

| PIC | Area |
|---|---|
| owner | `lib/screens/home_screen.dart`, `lib/screens/queue_list_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/screens/notifications_screen.dart`, `lib/screens/onboarding_screen.dart`, `lib/screens/login_screen.dart`, `lib/screens/register_screen.dart`, `lib/screens/forgot_password_screen.dart`, `lib/screens/verify_email_screen.dart`, `lib/screens/profile_screen.dart`, `lib/screens/settings_screen.dart`, `lib/screens/search_screen.dart`, `lib/screens/splash_screen.dart`, `lib/widgets/`, `lib/app.dart`, `lib/main.dart`, `lib/core/app_theme.dart`, `lib/core/formatters.dart`, `lib/core/settings_store.dart`, `lib/core/supabase_bootstrap.dart`, `lib/core/notification_feed.dart`, `lib/services/receipt_service.dart`, `lib/services/notification_sound.dart`, `lib/services/auth_service.dart`, `lib/providers/service_provider.dart`, `lib/providers/sync_provider.dart`, `test/core/`, `test/widgets/`, `test/services/`, `test/providers/`, `assets/`, `config/`, `supabase/`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/`, `pubspec.yaml`, `pubspec.lock`, `.gitignore`, `.github/`, `scripts/` |
| mangde | `lib/models/`, `lib/data/`, `lib/providers/`, `lib/core/validators.dart`, `lib/core/queue_code.dart`, `lib/main.dart`, `lib/services/sync_service.dart`, `supabase/migrations/`, `test/`, `pubspec.yaml`, `pubspec.lock` |
| mahesa | `lib/screens/service_form_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/services/`, `android/app/src/main/AndroidManifest.xml`, `test/`, `pubspec.yaml`, `pubspec.lock` |

Semua orang boleh mengubah `docs/`, `README.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.windsurfrules`, dan `.cursor/`.

## Label hasil

| Label | Arti |
|---|---|
| `lulus` | Semua pemeriksaan lulus. Lanjut minta approval Teslakw, lalu merge kalau check hijau |
| `revisi` | Ada yang belum lulus. Perbaiki, lalu push lagi |

Di awal setiap jalan, gate melepas label `lulus` supaya label lama tidak tertinggal selama `flutter analyze` dan `flutter test` berjalan. Kalau skrip gagal, label `lulus` tidak dibiarkan terpasang dan check `gate` gagal.

Label `siap`, `blocked`, dan `lulus` hanya boleh diubah Teslakw atau bot GitHub Actions. Workflow `Penjaga label` mengembalikan perubahan dari akun lain dan menulis komentar singkat.

Gate berjalan ulang otomatis setiap kali PR diedit, ada commit baru, atau ditandai siap review. PR draft dilewati sampai ditandai siap.

## Kalau hasilnya revisi

1. Baca tabel di komentar gate.
2. Perbaiki hanya poin yang belum lulus.
3. Commit dan push ke branch yang sama.
4. Tunggu gate berjalan lagi.
5. Jangan minta approval sebelum label berubah menjadi `lulus` dan check `gate` hijau.

## Kalau hasilnya lulus

1. Minta satu approval dari Teslakw.
2. Pastikan check `gate` dan `analyze-and-test` hijau.
3. Merge lewat pull request. Jangan push langsung ke `main`.
4. Baru ambil tiket berikutnya lewat `next-ticket.ps1`.

Gate ini memeriksa standar yang bisa diperiksa mesin. Kualitas kode tetap diperiksa Teslakw saat memberi approval.

## Merge ke main

- Wajib lewat pull request. Jangan push langsung ke `main`.
- Wajib satu approval dari Teslakw.
- Wajib check `gate` (Review gate) dan `analyze-and-test` (CI) hijau.
- Jangan force push dan jangan menghapus branch `main`.
- Ruleset GitHub yang memaksa aturan ini dipasang pemilik repo. Setelah aktif, bypass hanya untuk role admin (Teslakw).

## Batasan

- PR draft tidak diperiksa.
- Hanya 100 file pertama yang diperiksa.
- Gate tidak menilai apakah logika fitur benar. Itu tugas approval Teslakw dan test.
- Gate memakai akun bot GitHub Actions, bukan akun pribadi.
