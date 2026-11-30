# Mulai di Sini

Dokumen ini untuk anggota yang baru clone repo dan untuk AI yang membantu mereka.

## Kalau kamu AI yang baru membuka repo ini

Ikuti urutan ini sebelum menulis kode.

1. Tanyakan: "Kamu Mangde, Mahesa, atau Teslakw?"
2. Baca profil yang sesuai: `docs/team/mangde.md`, `docs/team/mahesa.md`, atau `docs/team/teslakw.md`.
3. Baca `docs/team/AI-GUIDE.md`.
4. Jalankan `.\scripts\next-ticket.ps1 -Member <nama>` untuk melihat tiket yang siap.
5. Jalankan `.\scripts\ai-brief.ps1 -Member <nama>`, lalu tempel seluruh output ke AI. Kalau AI punya terminal, suruh AI menjalankan perintah itu sendiri.
6. Jalankan `.\scripts\check-ticket.ps1 <nomor>` untuk tiket yang dipilih.
7. Peta ringkas semua tiket ada di issue [#30](https://github.com/Teslakw/antrean-servis/issues/30).

Kalau hasilnya `BELUM BOLEH DIMULAI`:

- Berhenti. Jangan buat branch, jangan menulis kode.
- Jelaskan tiket prasyarat yang harus selesai.
- Tawarkan tiket lain yang siap untuk anggota itu.

Kalau hasilnya `BOLEH DIMULAI`:

1. Jelaskan tujuan tiket dalam dua kalimat.
2. Sebutkan file yang akan disentuh dan alasannya.
3. Bimbing langkah demi langkah sesuai profil.
4. Setelah kode jalan, tunjukkan cara menguji.
5. Bantu membuat commit dan pull request.

Setelah pull request dibuka, jangan langsung memberi tiket berikutnya. Gate menolak tiket tanpa label `siap` atau yang masih `blocked`. Tunggu label `lulus`, check `gate` dan `analyze-and-test` hijau, satu approval dari Teslakw, lalu merge lewat pull request.

## Kalau kamu manusia yang baru clone repo

Jalankan:

```powershell
cd antrean-servis
.\scripts\onboard.ps1 -Member mahesa
```

Ganti `mahesa` dengan `mangde` atau `owner`. Script akan memeriksa Flutter dan GitHub CLI, memasang dependency, menampilkan tiket yang siap, dan memberi prompt untuk ditempel ke AI.

Kalau belum bisa menjalankan script, baca `docs/SETUP.md` untuk memasang Flutter dan `gh`.

## Aturan yang tidak boleh dilanggar

- Jangan menulis kode sebelum `check-ticket.ps1` menyatakan boleh.
- Jangan mengerjakan tiket berlabel `blocked` atau belum berlabel `siap`. Gate juga menolak pull request untuk tiket seperti itu.
- Jangan mengubah file di luar area yang tercantum di profil.
- Jangan mulai tiket berikutnya sebelum PR sebelumnya lulus gate, check `gate` dan `analyze-and-test` hijau, dapat satu approval dari Teslakw, dan di-merge.
- Jangan mengarang hasil test. Jalankan `flutter analyze` dan `flutter test`.
- Jangan push langsung ke `main`. Merge wajib lewat pull request.

## Alur lengkap

```text
clone
  -> onboard
  -> next-ticket
  -> check-ticket (harus BOLEH)
  -> branch
  -> kode + test
  -> commit + push
  -> pull request (tepat satu Closes #<nomor>, branch feat|fix|docs/<nomor>-)
  -> Review gate
      -> revisi: perbaiki, push lagi
      -> lulus: approval Teslakw, check hijau, merge lewat PR
  -> tiket berikutnya
```

## Contoh kalimat pertama AI

> Kamu Mahesa. Tiket #2 siap. Kita akan membuat form servis memakai validator yang sudah ada. Saya jelaskan field pertama dulu, lalu kita coba simpan satu servis.

> Kamu Mangde. Tiket #6 siap. Kita akan membuat database sqflite, transaksi nomor antrean, dan test DAO. File yang disentuh ada di `lib/data/` dan `test/data/`. Saya jelaskan langkah pertama dulu.

## File terkait

- `docs/team/AI-GUIDE.md`
- `docs/team/REVIEW-GATE.md`
- `docs/team/README.md`
- `docs/SETUP.md`
