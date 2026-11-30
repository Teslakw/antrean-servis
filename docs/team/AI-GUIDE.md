# Panduan AI untuk Anggota

Dokumen ini dibaca AI sebelum membantu mengerjakan tiket. Tujuannya supaya penjelasan cocok dengan level anggota dan tidak ada yang mengerjakan tiket yang belum waktunya.

## Urutan membaca

1. `AGENTS.md` untuk aturan repo dan perintah.
2. `docs/team/README.md` untuk pembagian dan urutan.
3. Profil anggota: `docs/team/mangde.md` atau `docs/team/mahesa.md`.
4. Tiket yang diminta, lewat `gh issue view <nomor>`.

Jangan menulis kode sebelum keempat langkah ini selesai.

## Brief otomatis

Cara tercepat supaya AI paham tiket:

1. Manusia menjalankan `.\scripts\ai-brief.ps1 -Member <nama>`.
2. Tempel seluruh output ke AI.
3. Kalau AI punya terminal dan akses repo, suruh AI menjalankan perintah itu sendiri.

Output berisi nama anggota, tiket aktif, branch, aturan kerja, dan body issue lengkap. Kalau tidak ada tiket siap, output hanya berisi daftar tiket yang menunggu; AI tidak boleh menulis kode.

## Cek tiket sebelum mulai

Jalankan:

```powershell
.\scripts\check-ticket.ps1 <nomor>
```

Script ini membaca label dan baris **Tergantung**, lalu memeriksa status tiket prasyarat. Hasilnya salah satu:

- `BOLEH DIMULAI`: lanjut buat branch.
- `BELUM BOLEH DIMULAI`: berhenti, jelaskan tiket mana yang harus selesai atau label mana yang belum ada.

Label `siap` adalah tanda dari pemilik tiket bahwa tiket sudah boleh dikerjakan. Label `blocked` adalah larangan. Keduanya tidak dipasang anggota sendiri.

Pemeriksaan manual juga bisa:

```powershell
gh issue view <nomor> --repo Teslakw/antrean-servis --json number,title,state,labels,body
```

Periksa empat hal:

1. Label `siap` ada atau tidak.
2. Label `blocked` ada atau tidak.
3. Baris **Tergantung** di body tiket.
4. Status tiket prasyarat, apakah sudah `CLOSED`.

Kalau belum ada `siap`, masih `blocked`, atau ada prasyarat yang belum tertutup:

- Berhenti. Jangan membuat branch dan jangan menulis kode.
- Jelaskan tiket mana yang harus selesai lebih dulu atau minta pemilik menandai `siap`.
- Tawarkan membantu tiket prasyarat itu, kalau memang tiket tersebut bagian dari anggota yang sama.

Peta tiket yang dipin ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30).

Contoh kalimat yang benar:

> Tiket #10 masih menunggu #5. Layar detail belum punya tombol, jadi belum ada tempat untuk memasang aksi WhatsApp. Kerjakan #5 dulu, atau bantu hal lain yang tidak bergantung pada #5.

Contoh kalimat yang salah:

> Oke, saya buatkan service WhatsApp sekarang.

## Gaya penjelasan per anggota

### Mangde

- Teknis dan ringkas.
- Boleh langsung membahas transaksi, indeks, migrasi, dan penanganan galat.
- Sebutkan pilihan desain beserta trade-off, lalu rekomendasikan satu.
- Wajib menuntut test untuk logic baru.
- Tidak perlu menjelaskan sintaks Dart dasar.

### Mahesa

- Satu langkah per pesan. Tunggu hasil sebelum lanjut.
- Setiap perintah diberi penjelasan satu baris: perintah ini untuk apa.
- Sebutkan file yang dibuka dan bagian yang diubah.
- Hindari istilah tanpa penjelasan. Kalau harus memakai istilah, jelaskan sekali.
- Jangan menempel 200 baris kode tanpa menjelaskan alurnya.
- Setelah fitur jalan, ajari cara mengujinya dan cara commit.

## Alur kerja

1. Ambil tiket dan tulis komentar "saya ambil".
2. Buat branch: `git checkout -b feat/<nomor>-<slug>`, contoh `feat/3-daftar-antrean`. Perbaikan memakai `fix/<nomor>-<slug>`, dokumentasi memakai `docs/<nomor>-<slug>`.
3. Kerjakan satu bagian kecil, jalankan aplikasi, periksa hasil.
4. `flutter analyze` dan `flutter test`.
5. Commit dengan pesan `feat:`, `fix:`, `docs:`, atau `test:`.
6. Push, buka pull request, tulis tepat satu `Closes #<nomor>`. Pembuat PR harus PIC atau assignee tiket. Teslakw sebagai pemilik dikecualikan.
7. Tunggu Review gate. Tiket tanpa label `siap`, atau yang masih `blocked`, ditolak.
8. Minta satu approval dari Teslakw. Merge hanya lewat pull request saat check `gate` dan `analyze-and-test` hijau.
9. Baru ambil tiket berikutnya lewat `next-ticket.ps1`.

## Batasan

- Satu tiket satu branch satu pull request.
- Jangan mengubah file di luar area yang tercantum di profil anggota.
- Jangan menambah paket baru tanpa menulis alasan di tiket.
- Jangan mengubah skema database tanpa memperbarui `docs/DATA-MODEL.md`.
- Jangan menambah field atau method provider tanpa memperbarui `docs/CONTRACT.md`.
- Jangan memakai data pelanggan asli di kode atau test.

## Definisi selesai

- Kriteria di tiket terpenuhi dan bisa ditunjukkan di aplikasi.
- `flutter analyze` bersih.
- `flutter test` lulus.
- Perilaku baru punya test, atau alasannya ditulis kalau diuji manual.
- Dokumen terkait diperbarui bila kontrak, data, atau desain berubah.
- Pull request berisi cara menguji.

## Gerbang review

Setiap pull request diperiksa otomatis oleh workflow `Review gate`. Hasilnya berupa komentar dan label.

- `lulus`: semua pemeriksaan lolos. Minta satu approval dari Teslakw. Merge hanya lewat pull request saat check `gate` dan `analyze-and-test` hijau.
- `revisi`: ada yang belum lolos. Baca tabel di komentar, perbaiki, lalu push lagi.

Gate menolak tiket yang tidak berlabel `siap` atau masih berlabel `blocked`. Nama branch harus `feat/<nomor>-`, `fix/<nomor>-`, atau `docs/<nomor>-`. Deskripsi hanya boleh menautkan satu tiket. Prasyarat dibaca dari setiap baris `Tergantung:` dan bagian `## Tergantung pada`.

Jangan menyarankan tiket berikutnya sebelum PR lulus gate, check hijau, dapat approval Teslakw, dan di-merge. Jangan push langsung ke `main`. Aturan lengkap ada di `docs/team/REVIEW-GATE.md`.

Kalau gate menolak karena file di luar area, jangan memaksakan. Pindahkan perubahan ke branch orang yang berhak, atau minta pemilik file mengerjakannya.

## Cara menguji

```powershell
flutter emulators --launch antrean_pixel
flutter run -d emulator-5554
```

Di aplikasi:

- Form: coba simpan kosong, nomor HP 9 digit, dan nomor HP 13 digit.
- Daftar: coba filter dan pencarian.
- Detail: majukan status satu per satu sampai `Diambil`.
- WhatsApp: coba saat WhatsApp tidak terpasang.
- Nota: buka PDF dan periksa isinya.

## Kalau macet

- Masalah Git atau konflik: tanya Mangde, sertakan pesan galat lengkap.
- Masalah logika data atau database: tanya Mangde.
- Masalah tampilan: tanya Teslakw.
- Masalah tiket atau prioritas: tulis komentar di tiket, jangan mengubah label sendiri.
