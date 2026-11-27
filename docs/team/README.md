# Tim dan Pembagian Tiket

Tiga orang. Pembagian mengikuti layar. Setiap layar punya satu PIC, sementara komponen bersama dan lapisan data dipegang orang yang sudah ditentukan supaya tidak bentrok.

Baseline tampilan yang sudah disetujui ada di [UI-BRIEF.md](UI-BRIEF.md). Jangan mendesain ulang header, palet, atau Beranda tanpa persetujuan.

Peta tiket ringkas yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30). Halaman itu yang paling cepat dibaca sebelum mengambil tiket; detail tetap ada di tiket masing-masing.

| Nama | GitHub | Fokus | Kekuatan | Tiket | Profil |
|---|---|---|---|---|---|
| Teslakw | @Teslakw | Beranda, Daftar, Detail, komponen, nota PDF | Terbiasa Flutter dan UI | #1, #3, #4, #5, #11 | [teslakw.md](teslakw.md) |
| Mangde | @PonMaplee | Lapisan data, integrasi, API, skema Supabase | Kuat di logika dan struktur kode | #6, #7, #8, #9, #14, #31 | [mangde.md](mangde.md) |
| Mahesa | @kadekmahesa28 | Form servis, WhatsApp, test, rilis | Bisa coding, GitHub masih baru | #2, #10, #12, #13 | [mahesa.md](mahesa.md) |

## Fitur per layar

| Layar | Fitur | PIC |
|---|---|---|
| Beranda | Tiga kartu ringkasan (masuk, selesai, pendapatan), nomor antrean berikutnya, 5 servis terbaru, buka detail, keadaan kosong/memuat/galat | Teslakw |
| Daftar antrean | Cari nama atau kode, chip filter status dengan jumlah, kartu servis, badge lewat waktu, tarik untuk muat ulang, keadaan kosong dan tidak ada hasil | Teslakw |
| Form servis | Field nama, HP, perangkat, merek, keluhan, tanggal, estimasi; validasi; simpan dengan nomor antrean; cegah dobel simpan; konfirmasi buang perubahan | Mahesa |
| Detail servis | Info servis, timeline riwayat, tombol ubah status, dialog biaya final, tombol WhatsApp dan nota | Teslakw |

Beranda dipegang Teslakw dan menjadi acuan pola layar: susunan kartu, jarak, keadaan kosong, dan gaya komponen. Layar lain mengikuti pola itu supaya tampilan tetap konsisten.

Lapisan bersama:

| Bagian | Isi | PIC |
|---|---|---|
| Komponen UI | `StatusBadge`, `OverdueBadge`, `ServiceCard`, `SummaryCard`, keadaan kosong/memuat/galat, tema | Teslakw |
| Data | Model, enum, sqflite, provider, validasi, nomor antrean | Mangde |
| Layanan | WhatsApp dan manifest Android | Mahesa |

## Nilai tambah

#11 nota PDF dipegang Teslakw, #14 API dan #31 perapian skema Supabase dipegang Mangde. Ketiganya dikerjakan setelah tiket inti selesai dan tetap lewat Review gate. WhatsApp (#10) sudah termasuk tiket inti Mahesa.

## Urutan pengerjaan

Tiket di tahap yang sama boleh dikerjakan bersamaan. Tiket tahap berikutnya menunggu prasyaratnya selesai.

Tahap hanya urutan kasar. Yang mengikat adalah label `siap`, label `blocked`, dan status tiket prasyarat. Tiket berlabel `siap` boleh dimulai walau nomor tahapnya lebih tinggi.

| Tahap | Tiket | Prasyarat |
|---|---|---|
| 1 | #1 komponen, #2 form servis, #6 database sqflite | tidak ada |
| 2 | #3 daftar antrean, #4 beranda, #7 provider sqflite, #8 status dan riwayat | #1 untuk layar, #6 untuk data |
| 3 | #5 detail servis, #10 WhatsApp, #11 nota | #1 dan #6 |
| 4 | #9 integrasi, #12 test dan uji manual, #13 rilis, #14 API, #31 skema Supabase | #7, #8, dan #5; #31 setelah #6 |

Aturan keras: tiket berlabel `blocked` atau belum berlabel `siap` belum boleh dikerjakan. Sebelum mulai, buka tiket dan periksa baris **Tergantung**. Kalau tiket prasyarat masih terbuka, berhenti.

## Cara mengambil tiket

1. Buka GitHub Issues, filter label nama Anda, misalnya `label:mangde`, lalu cari yang berlabel `siap`.
2. Jalankan `.\scripts\check-ticket.ps1 <nomor>` untuk memastikan tiket boleh dimulai.
3. Kalau ada beberapa tiket `siap`, pilih tahap paling kecil. Kalau hanya ada tiket tahap lebih tinggi yang `siap`, tiket itu boleh dikerjakan.
4. Tulis komentar "saya ambil tiket ini" supaya tidak dobel.
5. Buat branch dengan nomor tiket, contoh `feat/6-database-sqflite`.
6. Kerjakan, lalu buka pull request yang menulis `Closes #6`.

Kalau tiket masih `blocked` atau belum berlabel `siap`, jangan buat branch. Komentar di tiket: "menunggu #6 selesai" atau "minta tanda siap".

## Cara meminta bantuan AI

Tempel salah satu prompt ini di chat AI, lalu ikuti instruksinya.

**Teslakw**

> Kamu asisten coding untuk repo antrean-servis. Baca `AGENTS.md`, `docs/team/AI-GUIDE.md`, dan `docs/team/teslakw.md`. Saya kerjakan tiket #3. Cek dulu apakah tiket ini masih `blocked` atau belum berlabel `siap`. Kalau belum boleh, jelaskan tiket mana yang harus selesai. Kalau boleh, jelaskan rencana teknis singkat, lalu bantu saya sampai pull request dibuka.

**Mangde**

> Kamu asisten coding untuk repo antrean-servis. Baca `AGENTS.md`, `docs/team/AI-GUIDE.md`, dan `docs/team/mangde.md`. Saya kerjakan tiket #6. Cek dulu apakah tiket ini masih `blocked` atau belum berlabel `siap`. Kalau belum boleh, jelaskan tiket mana yang harus selesai. Kalau boleh, jelaskan rencana teknis singkat, lalu bantu saya langkah demi langkah.

**Mahesa**

> Kamu asisten coding untuk repo antrean-servis. Baca `AGENTS.md`, `docs/team/AI-GUIDE.md`, dan `docs/team/mahesa.md`. Saya kerjakan tiket #2. Cek dulu apakah tiket ini masih `blocked` atau belum berlabel `siap`. Kalau belum boleh, jelaskan tiket mana yang harus selesai. Kalau boleh, jelaskan dengan bahasa sederhana, beri perintah yang bisa saya copy-paste, dan periksa hasilnya satu per satu.

## Aturan kerja

- Satu tiket, satu branch, satu pull request.
- Jangan mengubah file milik orang lain tanpa memberi tahu di grup.
- `flutter analyze` dan `flutter test` harus lulus sebelum pull request.
- Kalau bingung lebih dari 30 menit, tulis pertanyaan di tiket atau tanya Mangde.
- Jangan menambah paket baru tanpa menulis alasannya di tiket.
