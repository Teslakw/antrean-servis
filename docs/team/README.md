# Tim dan Pembagian Tiket

Tiga orang. Pembagian mengikuti layar. Setiap layar punya satu PIC, sementara komponen bersama dan lapisan data dipegang orang yang sudah ditentukan supaya tidak bentrok.

Baseline tampilan yang sudah disetujui ada di [UI-BRIEF.md](UI-BRIEF.md). Jangan mendesain ulang header, palet, atau Beranda tanpa persetujuan.

Peta tiket ringkas yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30). Halaman itu yang paling cepat dibaca sebelum mengambil tiket; detail tetap ada di tiket masing-masing.

| Nama | GitHub | Fokus | Kekuatan | Tiket | Profil |
|---|---|---|---|---|---|
| Teslakw | @Teslakw | Beranda, Daftar, Detail, komponen | Terbiasa Flutter dan UI | #1, #3, #4, #5, #32 | [teslakw.md](teslakw.md) |
| Mangde | @PonMaplee | Lapisan data, integrasi, sqflite | Kuat di logika dan struktur kode | #6, #7, #8, #9, #39 | [mangde.md](mangde.md) |
| Mahesa | @kadekmahesa28 | Form servis, foto, test, rilis | Bisa coding, GitHub masih baru | #2, #12, #13, #40 | [mahesa.md](mahesa.md) |

## Fitur per layar

| Layar | Fitur | PIC |
|---|---|---|
| Beranda | Tiga kartu ringkasan (masuk, selesai, pendapatan), nomor antrean berikutnya, 5 servis terbaru, buka detail, keadaan kosong/memuat/galat | Teslakw |
| Daftar antrean | Cari nama atau kode, chip filter status dengan jumlah, kartu servis, badge lewat waktu, tarik untuk muat ulang, keadaan kosong dan tidak ada hasil | Teslakw |
| Form servis | Field nama, HP, perangkat, merek, keluhan, tanggal, estimasi; validasi; simpan dengan nomor antrean; cegah dobel simpan; konfirmasi buang perubahan | Mahesa |
| Detail servis | Info servis, foto kondisi, timeline riwayat, tombol ubah status, dialog biaya final | Teslakw |

Beranda dipegang Teslakw dan menjadi acuan pola layar: susunan kartu, jarak, keadaan kosong, dan gaya komponen. Layar lain mengikuti pola itu supaya tampilan tetap konsisten.

Lapisan bersama:

| Bagian | Isi | PIC |
|---|---|---|
| Komponen UI | `StatusBadge`, `OverdueBadge`, `ServiceCard`, `SummaryCard`, keadaan kosong/memuat/galat, tema | Teslakw |
| Data | Model, enum, sqflite, provider, validasi, nomor antrean | Mangde |
| Layanan | Foto kondisi dan manifest Android | Mahesa |

## Lingkup rilis

Versi soal berfokus pada alur antrean servis, data lokal sqflite, dan foto kondisi. Fitur di luar itu tidak termasuk APK rilis.

## Urutan pengerjaan

Tiket di tahap yang sama boleh dikerjakan bersamaan. Tiket tahap berikutnya menunggu prasyaratnya selesai.

Tahap hanya urutan kasar. Yang mengikat adalah label `siap`, label `blocked`, dan status tiket prasyarat. Tiket berlabel `siap` boleh dimulai walau nomor tahapnya lebih tinggi.

| Tahap | Tiket | Prasyarat |
|---|---|---|
| 1 | #1 komponen, #2 form servis, #6 database sqflite | tidak ada |
| 2 | #3 daftar antrean, #4 beranda, #7 provider sqflite, #8 status dan riwayat | #1 untuk layar, #6 untuk data |
| 3 | #5 detail servis, #32 ringkasan Beranda, #39 path foto, #40 foto kondisi | #1 dan #6; #32 setelah #3 dan #5; #40 setelah #2 dan #39 |
| 4 | #9 integrasi, #12 test dan uji manual, #13 rilis | #7, #8, #9, #12, #39, dan #40 |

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

Cara utama:

1. Jalankan `.\scripts\ai-brief.ps1 -Member <nama>`.
2. Tempel seluruh output ke AI. Kalau AI punya terminal, suruh AI menjalankan perintah itu sendiri.
3. AI wajib membaca file yang disebut di brief dan mengerjakan hanya tiket aktif. Kalau brief bilang belum ada tiket siap, jangan menulis kode.

Kalau AI tidak punya akses repo, tempel juga isi `AGENTS.md` dan `docs/team/AI-GUIDE.md`. Brief saja belum memuat seluruh aturan repo.

Prompt singkat yang bisa ditempel setelah brief:

> Baca brief yang saya tempel. Kerjakan hanya tiket aktif di brief. Cek prasyarat, jangan coding kalau belum boleh. Bimbing saya sampai pull request dibuka, dan jangan lanjut ke tiket berikutnya sebelum label `lulus`.

Profil yang dibaca AI: `docs/team/mangde.md`, `docs/team/mahesa.md`, atau `docs/team/teslakw.md`.

## Aturan kerja

- Satu tiket, satu branch, satu pull request.
- Jangan mengubah file milik orang lain tanpa memberi tahu di grup.
- `flutter analyze` dan `flutter test` harus lulus sebelum pull request.
- Kalau bingung lebih dari 30 menit, tulis pertanyaan di tiket atau tanya Mangde.
- Jangan menambah paket baru tanpa menulis alasannya di tiket.
