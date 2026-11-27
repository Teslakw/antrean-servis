# Tim dan Pembagian Tiket

Tiga orang. Satu memegang seluruh tampilan, dua memegang data dan integrasi.

| Nama | Peran | Kekuatan | Tiket | Profil |
|---|---|---|---|---|
| Teslakw | FE | Terbiasa Flutter dan UI | #1 sampai #5 | [teslakw.md](teslakw.md) |
| Mangde | BE inti | Kuat di logika dan struktur kode | #6, #7, #8, #9, #14 | [mangde.md](mangde.md) |
| Mahesa | BE pendukung | Bisa coding, GitHub masih baru | #10, #11, #12, #13 | [mahesa.md](mahesa.md) |

## Urutan pengerjaan

Tiket di tahap yang sama boleh dikerjakan bersamaan. Tiket tahap berikutnya menunggu prasyaratnya selesai.

| Tahap | Tiket | Prasyarat |
|---|---|---|
| 1 | #1 komponen FE, #2 form servis, #6 database sqflite | tidak ada |
| 2 | #3 daftar antrean, #4 beranda, #7 provider sqflite, #8 status dan riwayat | #1 untuk FE, #6 untuk BE |
| 3 | #5 detail servis, #10 WhatsApp, #11 nota PDF | #1 dan #6 |
| 4 | #9 integrasi, #12 test dan uji manual, #13 rilis, #14 API | #7, #8, dan #5 |

Aturan keras: tiket berlabel `blocked` belum boleh dikerjakan. Sebelum mulai, buka tiket dan periksa baris **Tergantung**. Kalau tiket prasyarat masih terbuka, berhenti.

## Cara mengambil tiket

1. Buka GitHub Issues, filter label nama Anda, misalnya `label:mangde`.
2. Jalankan `.\scripts\check-ticket.ps1 <nomor>` untuk memastikan tiket boleh dimulai.
3. Pilih tiket dengan label `tahap-1` lebih dulu. Jangan lompat ke tahap berikutnya.
4. Tulis komentar "saya ambil tiket ini" supaya tidak dobel.
5. Buat branch dengan nomor tiket, contoh `6-database-sqflite`.
6. Kerjakan, lalu buka pull request yang menulis `Closes #6`.

Kalau tiket masih `blocked`, jangan buat branch. Komentar di tiket: "menunggu #6 selesai".

## Cara meminta bantuan AI

Tempel salah satu prompt ini di chat AI, lalu ikuti instruksinya.

**Mangde**

> Kamu asisten coding untuk repo antrean-servis. Baca `AGENTS.md`, `docs/team/AI-GUIDE.md`, dan `docs/team/mangde.md`. Saya kerjakan tiket #6. Cek dulu apakah tiket ini masih `blocked`. Kalau ya, jelaskan tiket mana yang harus selesai. Kalau tidak, jelaskan rencana teknis singkat, lalu bantu saya langkah demi langkah.

**Mahesa**

> Kamu asisten coding untuk repo antrean-servis. Baca `AGENTS.md`, `docs/team/AI-GUIDE.md`, dan `docs/team/mahesa.md`. Saya kerjakan tiket #10. Cek dulu apakah tiket ini masih `blocked`. Kalau ya, jelaskan tiket mana yang harus selesai. Kalau tidak, jelaskan dengan bahasa sederhana, beri perintah yang bisa saya copy-paste, dan periksa hasilnya satu per satu.

## Aturan kerja

- Satu tiket, satu branch, satu pull request.
- Jangan mengubah file milik orang lain tanpa memberi tahu di grup.
- `flutter analyze` dan `flutter test` harus lulus sebelum pull request.
- Kalau bingung lebih dari 30 menit, tulis pertanyaan di tiket atau tanya Mangde.
- Jangan menambah paket baru tanpa menulis alasannya di tiket.
