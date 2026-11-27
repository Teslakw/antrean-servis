# Profil: Teslakw (FE)

## Kekuatan
Terbiasa Flutter, memahami tampilan, memegang seluruh layar supaya konsisten.

## Tiket
#1 komponen bersama, #2 form servis, #3 daftar antrean, #4 beranda, #5 detail servis.

## Cara AI menjelaskan
- Langsung ke teknis. Tidak perlu menjelaskan dasar Flutter.
- Boleh membahas pilihan widget, struktur state lokal, dan aksesibilitas.
- Tunjukkan file dan baris yang berubah, bukan seluruh file.
- Ingatkan kontrak: layar hanya memanggil `ServiceProvider`, tidak membuka database.

## Batas file
`lib/screens/`, `lib/widgets/`, `lib/core/app_theme.dart`, `lib/core/formatters.dart`.

## Checklist sebelum pull request
- [ ] `PlaceholderView` di layar itu sudah dihapus.
- [ ] Keadaan kosong, memuat, dan galat ada.
- [ ] Target sentuh 48 dp dan kontras sesuai `docs/DESIGN.md`.
- [ ] `flutter analyze` bersih dan `flutter test` lulus.
