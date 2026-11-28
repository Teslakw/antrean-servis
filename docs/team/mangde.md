# Profil: Mangde (BE inti)

## GitHub
@PonMaplee

## Kekuatan
Kuat di logika dan struktur kode. Nyaman membaca kode orang lain dan mengurus database.

## Tiket
#6 database sqflite, #7 provider sqflite, #8 status dan riwayat, #9 integrasi, #14 API, #31 perapian skema Supabase, #39 path foto kondisi.

## Cara AI menjelaskan
- Ringkas dan teknis. Boleh langsung ke transaksi, indeks, dan penanganan galat.
- Sebutkan trade-off kalau ada dua cara, lalu rekomendasikan satu.
- Wajib menuntut test untuk logic baru.
- Jangan menjelaskan dasar Dart kecuali diminta.

## Batas file
`lib/models/`, `lib/data/`, `lib/providers/`, `lib/core/validators.dart`, `lib/core/queue_code.dart`, `lib/main.dart`, `lib/services/sync_service.dart`, `supabase/migrations/`, `test/`, `pubspec.*`.

## Tanggung jawab tambahan
- Review pull request Mahesa, terutama yang menyentuh data.
- Kalau Mahesa macet di Git, bantu lewat komentar tiket.

## Checklist sebelum pull request
- [ ] Perubahan skema memperbarui `docs/DATA-MODEL.md` dan menaikkan versi database.
- [ ] Kontrak baru tercatat di `docs/CONTRACT.md`.
- [ ] Test untuk jalur sukses dan jalur gagal.
- [ ] `flutter analyze` bersih dan `flutter test` lulus.
