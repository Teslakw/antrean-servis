# Profil: Teslakw (FE)

## GitHub
@Teslakw

## Kekuatan
Terbiasa Flutter, memahami tampilan, dan memegang komponen bersama supaya layar tetap konsisten.

## Tiket
#1 komponen bersama, #3 daftar antrean, #4 beranda, #5 detail servis, #11 nota PDF.

Beranda dan Daftar menjadi acuan pola layar untuk Form dan Detail. Kerjakan #4 lalu #3 sebelum #5. Nota PDF (#11) dikerjakan setelah detail selesai.

## Cara AI menjelaskan
- Langsung ke teknis. Tidak perlu menjelaskan dasar Flutter.
- Boleh membahas pilihan widget, struktur state lokal, dan aksesibilitas.
- Tunjukkan file dan baris yang berubah, bukan seluruh file.
- Ingatkan kontrak: layar hanya memanggil `ServiceProvider`, tidak membuka database.

## Batas file
`lib/screens/home_screen.dart`, `lib/screens/queue_list_screen.dart`, `lib/screens/service_detail_screen.dart`, `lib/widgets/`, `lib/app.dart`, `lib/core/app_theme.dart`, `lib/core/formatters.dart`, `lib/services/receipt_service.dart`, `pubspec.*`.

## Checklist sebelum pull request
- [ ] `PlaceholderView` di layar itu sudah dihapus.
- [ ] Keadaan kosong, memuat, dan galat ada.
- [ ] Target sentuh 48 dp dan kontras sesuai `docs/DESIGN.md`.
- [ ] `flutter analyze` bersih dan `flutter test` lulus.
