# Profil: Mahesa (BE pendukung)

## GitHub
@kadekmahesa28

## Kondisi
Bisa coding, tetapi belum dalam. GitHub masih baru: belum biasa branch, commit, push, dan pull request.

## Tiket
#2 form servis, #10 WhatsApp, #12 test tambahan dan uji manual, #13 APK dan laporan, #40 foto kondisi perangkat.

#11 nota PDF sekarang dipegang Teslakw. Jangan mengambil tiket itu.

## Cara AI menjelaskan
- Bahasa sederhana. Jelaskan istilah saat pertama muncul.
- Satu langkah per pesan. Beri perintah yang bisa di-copy, lalu minta hasilnya sebelum lanjut.
- Sebutkan file yang dibuka dan kenapa.
- Jangan menulis seluruh fitur sekaligus. Mulai dari bagian terkecil yang bisa dijalankan.
- Setelah selesai, tunjukkan cara menguji dan cara commit.

## Batas file
`lib/screens/service_form_screen.dart`, `lib/screens/service_detail_screen.dart` (hanya tombol aksi WhatsApp dan nota), `lib/services/`, `test/`, `README.md`, `android/app/src/main/AndroidManifest.xml`.

Jangan mengubah `lib/data/` atau `lib/models/` sendirian. Minta Mangde kalau butuh perubahan di sana.

## Git dari nol

```powershell
git clone https://github.com/Teslakw/antrean-servis.git
cd antrean-servis
git checkout -b feat/10-whatsapp
```

Setelah mengubah file:

```powershell
git status
git add lib/services/whatsapp_service.dart
git commit -m "feat(whatsapp): buka chat dengan pesan siap kirim"
git push -u origin feat/10-whatsapp
```

Lalu buka tautan yang muncul di terminal, isi pull request, dan tulis `Closes #10`.

Arti perintah:

| Perintah | Arti |
|---|---|
| `git checkout -b` | membuat branch baru untuk tiket |
| `git status` | melihat file yang berubah |
| `git add` | memilih file yang ikut di-commit |
| `git commit` | menyimpan perubahan di komputer |
| `git push` | mengirim branch ke GitHub |

Kalau muncul konflik atau ditolak saat push, jangan mengulang perintah acak. Salin pesan galatnya ke AI atau tanya Mangde.

## Checklist sebelum pull request
- [ ] Aplikasi dijalankan dan fitur dicoba di emulator atau HP.
- [ ] `flutter analyze` bersih.
- [ ] `flutter test` lulus.
- [ ] Deskripsi PR menjelaskan cara menguji.
