# Review Gate

Setiap pull request diperiksa otomatis oleh workflow `Review gate`. Hasilnya muncul sebagai komentar dan label di PR.

## Yang diperiksa

| Pemeriksaan | Gagal bila |
|---|---|
| PR menautkan tiket | Tidak ada `Closes #<nomor>` di deskripsi |
| Tiket masih terbuka | Tiket sudah ditutup atau tidak ditemukan |
| Label PIC | Tiket tidak punya label `owner`, `mangde`, atau `mahesa`, atau punya lebih dari satu |
| Prasyarat | Masih ada tiket di baris `Tergantung` yang belum ditutup |
| File sensitif | Ada `.env`, `local.properties`, keystore, atau `google-services.json` |
| Area file | Ada file di luar area PIC |
| Ringkasan | Bagian `## Ringkasan` kosong atau kurang dari 20 karakter |
| Cara menguji | Bagian `## Cara menguji` kosong atau kurang dari 20 karakter |
| Analyze | `flutter analyze` gagal |
| Test | `flutter test` gagal |

Peringatan, bukan kegagalan:

- Kode di `lib/` berubah tanpa perubahan di `test/`.
- PR mengubah lebih dari 400 baris.

## Area file

| PIC | Area |
|---|---|
| owner | `lib/screens/home_screen.dart`, `lib/screens/queue_list_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/screens/notifications_screen.dart`, `lib/screens/profile_screen.dart`, `lib/screens/settings_screen.dart`, `lib/screens/search_screen.dart`, `lib/widgets/`, `lib/main.dart`, `lib/core/app_theme.dart`, `lib/core/formatters.dart`, `lib/core/settings_store.dart`, `lib/core/supabase_bootstrap.dart`, `lib/services/receipt_service.dart`, `test/core/`, `test/widgets/`, `test/services/`, `assets/`, `config/`, `supabase/`, `android/app/src/main/res/`, `.gitignore` |
| mangde | `lib/models/`, `lib/data/`, `lib/providers/`, `lib/core/validators.dart`, `lib/core/queue_code.dart`, `lib/main.dart`, `lib/services/sync_service.dart`, `lib/services/auth_service.dart`, `lib/screens/sync_screen.dart`, `test/`, `pubspec.*` |
| mahesa | `lib/screens/service_form_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/services/`, `android/app/src/main/AndroidManifest.xml`, `test/`, `pubspec.*` |

Semua orang boleh mengubah `docs/`, `README.md`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, dan file aturan agen.

Kebijakan ini ada di `.github/scripts/review-policy.json`. Mengubahnya harus lewat pull request yang disetujui pemilik repo.

## Label hasil

| Label | Arti |
|---|---|
| `lulus` | Semua pemeriksaan lulus. Lanjut review manusia, lalu merge |
| `revisi` | Ada yang belum lulus. Perbaiki, lalu push lagi |

Gate berjalan ulang otomatis setiap kali PR diedit, ada commit baru, atau ditandai siap review. PR draft dilewati sampai ditandai siap.

## Kalau hasilnya revisi

1. Baca tabel di komentar gate.
2. Perbaiki hanya poin yang belum lulus.
3. Commit dan push ke branch yang sama.
4. Tunggu gate berjalan lagi.
5. Jangan minta review manusia sebelum label berubah menjadi `lulus`.

## Kalau hasilnya lulus

1. Minta satu anggota lain review isi kodenya.
2. Setelah disetujui, merge.
3. Baru ambil tiket berikutnya lewat `next-ticket.ps1`.

Gate ini memeriksa standar yang bisa diperiksa mesin. Kualitas kode tetap diperiksa manusia.

## Batasan

- PR draft tidak diperiksa.
- Hanya 100 file pertama yang diperiksa.
- Gate tidak menilai apakah logika fitur benar. Itu tugas review manusia dan test.
- Gate memakai akun bot GitHub Actions, bukan akun pribadi.
