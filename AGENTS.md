# AGENTS.md

Aplikasi Flutter untuk mencatat antrean servis laptop dan HP di satu konter. Data disimpan lokal, tanpa login. Semua teks antarmuka berbahasa Indonesia.

## Perintah

| Perintah | Kapan dipakai |
|---|---|
| `flutter pub get` | setelah `pubspec.yaml` berubah |
| `flutter run` | menjalankan di emulator atau HP |
| `flutter analyze` | wajib bersih sebelum pull request |
| `flutter test` | wajib lulus sebelum pull request |
| `flutter build apk --release` | membuat APK untuk tiket rilis |

## Aturan kerja

1. Satu tiket satu branch satu pull request. Nama branch `<nomor>-<slug>`, contoh `3-daftar-antrean`.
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
| Menulis atau menjalankan pengujian | `docs/TESTING.md` |
| Menanyakan alasan keputusan teknis | `docs/DECISIONS.md` |
| Melacak alur layer dan file | `docs/ARCHITECTURE.md` |
| Mulai berkontribusi | `CONTRIBUTING.md` |
| Melihat urutan tiket dan ketergantungan | `docs/BACKLOG.md` |
| Mengerjakan tiket sebagai anggota tim | `docs/team/README.md`, lalu profil di `docs/team/` |
| Menjadi AI pendamping anggota | `docs/team/AI-GUIDE.md` |
| Memasang atau memperbaiki toolchain | `docs/SETUP.md` |

## Area file per orang

| Peran | File yang dipegang |
|---|---|
| FE | `lib/screens/`, `lib/widgets/`, `lib/core/app_theme.dart`, `lib/core/formatters.dart` |
| BE inti | `lib/models/`, `lib/data/`, `lib/providers/`, `lib/core/validators.dart`, `lib/core/queue_code.dart` |
| BE pendukung | `lib/services/`, `test/`, `.github/`, `README.md`, `android/app/src/main/AndroidManifest.xml` |

Kalau perubahan harus menyentuh file di luar area sendiri, tulis komentar di tiket dulu dan tunggu pemilik file setuju.

## Untuk agen AI

- Mulai dari tiket: `gh issue view <nomor>`. Body tiket memuat konteks, file yang disentuh, dan kriteria selesai.
- Sebelum menulis kode, baca `docs/team/AI-GUIDE.md` dan profil anggota yang mengerjakan.
- Kalau tiket berlabel `blocked` atau prasyaratnya belum tertutup, berhenti dan jelaskan tiket mana yang harus selesai dulu.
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
