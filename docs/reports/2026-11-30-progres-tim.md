# Laporan Progres Tim, 30 November 2026

Laporan ini merangkum pekerjaan sampai 30 November 2026 pukul 14.00 WITA. Semua waktu memakai WITA (UTC+8). Sumber data: GitHub Issues, pull request, dan riwayat commit `main`.

## Ringkasan

- Semua tiket wajib MVP sudah selesai kecuali #13 (APK, README, laporan, video).
- Hari ini #11 Nota PDF selesai lewat PR #53 dan tiketnya tertutup otomatis.
- Revisi UI #54 selesai lewat PR #55: bilah aksi detail kembali satu tombol, tombol nota pindah ke sheet biaya, dan desain PDF nota dirapikan.
- Tindak lanjut #56 selesai lewat PR #57: detail memakai kartu mengambang dan ringkasan biaya di atas, mengikuti pola referensi pemilik dengan palet monokrom.
- Revisi #58 selesai lewat PR #59: detail mengalir tanpa kartu per bagian dan nota diubah menjadi slip thermal 80 mm, bukan A4.
- #44 selesai lewat PR #60: gear membuka Pengaturan, Profil menjadi keadaan tamu, dan reset data lokal memakai dua konfirmasi.
- #39 selesai lewat PR #61: `photoPath` tersimpan di database lokal lewat migrasi versi 2. #40 sekarang dibuka (`siap`).
- #10 selesai lewat PR #62: tombol WhatsApp, pesan siap kirim, dan fallback salin.
- #14 selesai lewat PR #63: database v3, auth email, SyncService, dan layar sinkronisasi; entry Pengaturan dan auto-sync ditambahkan setelah merge.
- Hari ini #10 dan #14 dibuka (`blocked` dilepas, `siap` dipasang). #44 sempat diubah dari `siap` ke `blocked` karena #11 masih terbuka; setelah #11 selesai, #44 dibuka kembali (`siap`).
- Pemeriksaan sistem gerbang menemukan bahwa aturan "tidak boleh mulai sebelum `siap`" dan "wajib `lulus` sebelum merge" belum dipaksa oleh GitHub. Detail ada di bagian Pemeriksaan sistem gerbang.

## Progres per anggota

### Teslakw (owner)

| Tiket | PR | Merge |
|---|---|---|
| #1 Komponen bersama | [#16](https://github.com/Teslakw/antrean-servis/pull/16) | 27 Nov 17.46 |
| #4 Beranda | [#17](https://github.com/Teslakw/antrean-servis/pull/17) | 27 Nov 18.08 |
| #18 Tema kaca gelap | [#19](https://github.com/Teslakw/antrean-servis/pull/19) | 27 Nov 18.20 |
| #20 Beranda berfoto dan rebrand | [#21](https://github.com/Teslakw/antrean-servis/pull/21) | 27 Nov 19.06 |
| #22 Logo dua mode | [#23](https://github.com/Teslakw/antrean-servis/pull/23) | 27 Nov 19.16 |
| #24 Header dan halaman baru | [#25](https://github.com/Teslakw/antrean-servis/pull/25) | 27 Nov 19.53 |
| #26 Nav kaca | [#27](https://github.com/Teslakw/antrean-servis/pull/27) | 27 Nov 20.06 |
| #28 Setup awal Supabase | [#29](https://github.com/Teslakw/antrean-servis/pull/29) | 27 Nov 20.25 |
| #3 Daftar antrean | [#33](https://github.com/Teslakw/antrean-servis/pull/33) | 27 Nov 23.16 |
| #5 Detail servis | [#34](https://github.com/Teslakw/antrean-servis/pull/34) | 28 Nov 15.54 |
| #32 Ringkasan Beranda | [#35](https://github.com/Teslakw/antrean-servis/pull/35) | 28 Nov 15.59 |
| #42 Notifikasi berkelompok | [#43](https://github.com/Teslakw/antrean-servis/pull/43) | 28 Nov 22.29 |
| #47 Layout font besar | commit [ac209d5](https://github.com/Teslakw/antrean-servis/commit/ac209d5) langsung ke `main` | 29 Nov 11.15 |
| #49 Notifikasi sesuai referensi | [#50](https://github.com/Teslakw/antrean-servis/pull/50) | 29 Nov 11.23 |
| #11 Nota PDF | [#53](https://github.com/Teslakw/antrean-servis/pull/53) | 30 Nov 13.55 |
| #54 Rapikan aksi detail dan desain nota | [#55](https://github.com/Teslakw/antrean-servis/pull/55) | 30 Nov |
| #56 Detail memakai kartu ringkasan | [#57](https://github.com/Teslakw/antrean-servis/pull/57) | 30 Nov |
| #58 Detail mengalir dan nota thermal | [#59](https://github.com/Teslakw/antrean-servis/pull/59) | 30 Nov |
| #44 Pisahkan Pengaturan dan Profil | [#60](https://github.com/Teslakw/antrean-servis/pull/60) | 30 Nov |

Tiket terbuka: #45 Onboarding dan login (`blocked`, menunggu #13).

### Mangde (PonMaplee)

| Tiket | PR | Merge |
|---|---|---|
| #6 Database sqflite | [#36](https://github.com/Teslakw/antrean-servis/pull/36) | 28 Nov 18.14 |
| #7 Provider dengan sqflite | [#37](https://github.com/Teslakw/antrean-servis/pull/37) | 28 Nov 21.10 |
| #8 Aturan status dan riwayat | [#38](https://github.com/Teslakw/antrean-servis/pull/38) ditutup tanpa merge; commit [b4f03fe](https://github.com/Teslakw/antrean-servis/commit/b4f03fe) masuk `main` langsung | 28 Nov, sebelum 21.17 |
| #9 Integrasi repository nyata | [#41](https://github.com/Teslakw/antrean-servis/pull/41) | 28 Nov 22.17 |
| #31 Rapikan skema Supabase (bonus) | [#51](https://github.com/Teslakw/antrean-servis/pull/51) | 29 Nov 17.19 |
| #39 Path foto kondisi | [#61](https://github.com/Teslakw/antrean-servis/pull/61) | 30 Nov |
| #14 Sinkronisasi API | [#63](https://github.com/Teslakw/antrean-servis/pull/63) | 30 Nov |

Semua tiket Mangde selesai. #39 membuka #40 untuk Mahesa; #14 menutup pekerjaan backend/sinkronisasi.

### Mahesa (kadekmahesa28)

| Tiket | PR | Merge |
|---|---|---|
| #2 Form servis | [#46](https://github.com/Teslakw/antrean-servis/pull/46) | 28 Nov 23.13 |
| #12 Test tambahan dan uji manual | [#48](https://github.com/Teslakw/antrean-servis/pull/48) | 29 Nov 00.36 |
| #10 Kabari pelanggan lewat WhatsApp | [#62](https://github.com/Teslakw/antrean-servis/pull/62) | 30 Nov |

Tiket terbuka: #13 APK, README, laporan, video (`siap`, tiket wajib terakhir), #40 foto kondisi (`siap`, dibuka setelah #39). Saran urutan: #13 dulu karena wajib untuk pengumpulan.

## Tiket ditutup hari ini

Hari ini #10, #11, #14, #39, #44, #54, #56, dan #58 ditutup lewat PR #53, #55, #57, #59, #60, #61, #62, dan #63. Tiket lain yang sudah selesai tertutup sebelumnya: #1, #2, #3, #4, #5, #6, #7, #8, #9, #12, #18, #20, #22, #24, #26, #28, #31, #32, #42, #47, #49. Tiket #8 diperiksa khusus karena PR #38 ditutup tanpa merge; commit b4f03fe "kunci transisi status di dalam transaksi" ada di riwayat `main`, jadi status tertutupnya benar.

## Tiket yang sekarang `siap`

| Tiket | PIC | Branch | Perubahan hari ini |
|---|---|---|---|
| #13 APK, README, laporan, video | Mahesa | `feat/13-apk-readme-laporan-video` | Sudah `siap` sebelumnya |
| #40 Foto kondisi perangkat | Mahesa | `feat/40-foto-kondisi-perangkat` | `blocked` dilepas setelah #39 selesai |

Satu orang tetap satu tiket aktif. Tiket berikutnya diambil setelah PR sebelumnya `lulus` dan di-merge.

## Tiket yang masih `blocked`

| Tiket | PIC | Alasan |
|---|---|---|
| #45 Onboarding, login, Google Sign-In | Teslakw | Menunggu #13 dan keputusan pemilik |

## Pemeriksaan sistem gerbang

### Yang sudah berjalan

- `scripts/check-ticket.ps1` benar secara logika: membaca baris `Tergantung:`, memeriksa semua prasyarat sudah `CLOSED`, menolak tiket berlabel `blocked`, dan menolak tiket tanpa `siap`.
- Workflow `Review gate` berjalan di setiap PR non-draft. Gate memeriksa `Closes #<nomor>`, tiket masih terbuka, satu label PIC, prasyarat tertutup, file sensitif, area file per PIC, ringkasan, cara menguji, `flutter analyze`, dan `flutter test`, lalu memasang `lulus` atau `revisi`.
- Semua PR yang di-merge (#36, #37, #41, #46, #48, #51, #53, #55, #57, #59, #60, #61, #62, #63) mendapat komentar gate LULUS dan label `lulus` sebelum merge.
- Tidak ada tiket yang dimulai sebelum prasyaratnya tertutup. Contoh: #51 (#31) dibuka 29 Nov 15.17, setelah #9 ditutup 28 Nov 22.17.

### Yang belum dipaksa

1. **Label `siap` dan `blocked` tidak diperiksa gate.** `check-ticket.ps1` hanya berjalan di laptop anggota dan hanya dipatuhi lewat instruksi AI (`AI-GUIDE.md`, `START-HERE.md`). Gate di GitHub hanya memeriksa prasyarat tertutup. PR untuk tiket tanpa `siap` atau masih `blocked` tetap bisa mendapat `lulus` asalkan prasyaratnya tertutup.
2. **`main` tidak diproteksi.** Tidak ada branch protection atau ruleset. Akibatnya:
   - `lulus` tidak wajib untuk merge; tombol merge tetap aktif walau gate gagal.
   - CI dan Review gate bukan status check wajib.
   - Anggota bisa push langsung ke `main`. Contoh: commit b4f03fe (#8) masuk `main` tanpa lewat PR ke `main`.
3. **Anggota punya akses write.** PonMaplee dan kadekmahesa28 berperan `write`, jadi mereka bisa memasang atau melepas `siap`, `blocked`, dan `lulus` sendiri, serta merge PR sendiri. Contoh: #48 di-merge sendiri oleh Mahesa.
4. **Review manusia tidak tercatat.** `REVIEW-GATE.md` meminta satu anggota lain review sebelum merge, tetapi #46, #48, dan #51 tidak punya review GitHub (approve atau komentar review).
5. **Gate tidak mencocokkan pembuat PR dengan PIC tiket.** Anggota bisa membuka PR untuk tiket orang lain; area file diperiksa memakai label PIC tiket, bukan akun pembuat PR.
6. **Nama branch dan aturan satu tiket satu PR tidak diperiksa.** Gate hanya membaca `Closes #` pertama. Contoh pelanggaran nama: #36 memakai `6-database-sqflite` tanpa `feat/`; #17 sampai #29 milik owner memakai nama tanpa nomor tiket. #38 diarahkan ke branch #7, bukan ke `main`.
7. **Prasyarat di luar baris `Tergantung:` tidak terbaca.** Script dan gate hanya membaca baris pertama yang memuat `Tergantung:`. Contoh: BACKLOG menulis #31 "siap setelah #9", tetapi issue #31 hanya mencantumkan #7, #8. #13 bergantung pada #47 di issue, tetapi BACKLOG lama tidak mencantumkannya.
8. **Label `lulus` bisa basi sesaat.** Setelah push baru, `lulus` lama tetap terpasang sampai gate selesai berjalan. Kalau script gate gagal karena galat API, label lama tidak diubah.
9. **Tabel area di `REVIEW-GATE.md` tidak sama dengan `review-policy.json`.** Contoh: policy owner memuat `lib/app.dart`, `lib/core/notification_feed.dart`, `test/core/`, `.github/`, dan `scripts/`; policy mangde memuat `supabase/migrations/`. Dokumen belum mencantumkannya.

### Rekomendasi

1. Pasang ruleset untuk `main`: wajib lewat PR, wajib status check `gate` (Review gate) dan `analyze-and-test` (CI) lulus, larang force push, dan beri izin bypass hanya untuk Teslakw supaya commit dokumen owner tetap bisa langsung.
2. Tambahkan pemeriksaan di `.github/scripts/review-gate.mjs`: tiket wajib berlabel `siap` dan tidak berlabel `blocked`; pembuat PR wajib sama dengan assignee tiket; nama branch wajib cocok `^(feat|fix|docs)/<nomor>-`; deskripsi PR hanya boleh menautkan satu tiket.
3. Jadikan hasil check `gate` sebagai syarat merge, bukan label `lulus`, karena label bisa diubah siapa pun yang punya akses write.
4. Tambahkan workflow kecil pada event `issues: labeled/unlabeled` dan `pull_request: labeled` yang mengembalikan perubahan `siap`, `blocked`, atau `lulus` bila pelakunya bukan Teslakw atau `github-actions[bot]`.
5. Wajibkan satu approve sebelum merge di ruleset, atau minimal tulis di `REVIEW-GATE.md` siapa yang boleh merge.
6. Tulis semua prasyarat di baris `Tergantung:`, jangan hanya di teks Status.
7. Samakan tabel area di `REVIEW-GATE.md` dengan `review-policy.json`.

Laporan ini tidak mengubah workflow atau kode. Semua rekomendasi di atas menunggu keputusan pemilik.

## Langkah berikutnya

1. Mahesa: kerjakan #13 (tiket wajib terakhir), lalu #40.
2. Mangde: semua tiket selesai.
3. Teslakw: tidak ada tiket siap berikutnya; #45 menunggu #13 dan keputusan pemilik.
4. Pemilik memutuskan rekomendasi gerbang, terutama ruleset `main` dan pemeriksaan label `siap` di gate.
5. Perbarui `docs/BACKLOG.md` dan issue #30 setiap kali ada tiket selesai.
