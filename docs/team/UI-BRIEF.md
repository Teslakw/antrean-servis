# Brief UI Brave Service

Status: disetujui 27 November 2026. Ini baseline tampilan. Jangan mendesain ulang tanpa persetujuan pemilik repo.

![Beranda Brave Service](screenshots/beranda.png)

![Daftar antrean Brave Service](screenshots/antrean.png)

![Detail servis Brave Service](screenshots/detail.png)

- Detail memakai foto kondisi sebagai kartu membulat, lalu isi mengalir di halaman putih tanpa kartu per bagian. Judul pelanggan, chip perangkat/tanggal, serta harga tampil di atas; keluhan dan riwayat mengikuti.

## Wajib diikuti

- Nama aplikasi: **Brave Service**.
- Palet monokrom: latar `#F4F5F7`, tinta `#111318`, redup `#666C75`, putih, garis `#E6E7EB`. Tidak ada ungu atau aksen warna lain.
- Header: gear di kiri, logo Brave Service 44 px di tengah, lonceng notifikasi di kanan. Ikon profil tidak dipakai di header karena sudah ada di navigasi bawah.
- Sapaan pagi/siang/sore/malam tidak dipakai. Di bawah header ada tanggal lengkap, lalu judul "Servis hari ini".
- Navigasi bawah: satu bar kaca terang dengan lekuk tengah, empat ikon outline (Beranda, Antrean, Cari, Profil), dan plus hitam di tengah dengan shine monokrom.
- Splash: logo launcher di tengah, latar canvas, animasi scale dan ring halus sekitar 2,4 detik, lalu teks muncul. Logo sudah terlihat sejak frame pertama; jangan fade dari transparan supaya tidak berkedip. Ketuk di mana saja untuk lewati.
- Onboarding first-run: satu layar dengan kolase foto perangkat, judul besar, deskripsi singkat, dan tombol gelap penuh. `Lanjut` membuka login; `Lanjut sebagai tamu` tetap tersedia. Setelah selesai, onboarding tidak muncul lagi.
- Login: header gelap dengan logo, kartu form, email/password, lupa password, masuk, dan tautan daftar. Daftar punya nama/email/password/persetujuan. Verifikasi lewat tautan email, bukan kode palsu. Google menunggu #68.
- Beranda memakai hero foto workshop, kartu antrean SRV-xxx dengan label "Ringkasan hari ini", chip kategori dengan ikon perangkat, banner foto perhatian, dan carousel maksimal lima kartu servis.
- Notifikasi, Pengaturan, Profil, dan Cari adalah halaman penuh, bukan bottom sheet.
- Gear Beranda membuka Pengaturan: toggle suara/getar, pintu Sinkronisasi perangkat, reset data lokal dengan dua konfirmasi, versi, penyimpanan, dan kredit foto.
- Profil dari navigasi bawah menampilkan keadaan tamu/akun. Login dan logout nyata; tidak ada tombol sosial palsu.
- Notifikasi adalah feed aktivitas berkelompok Hari ini/Kemarin/tanggal lengkap, memakai ikon status kecil dan garis pemisah tipis, bukan foto profil atau thumbnail besar. Bunyi hanya saat event baru muncul selama aplikasi aktif.
- Cari memakai field autofocus dan ikon cari garis tipis.
- Foto hanya dari `assets/images/`. Pakai warna asli dengan saturasi sedikit diturunkan, bukan grayscale. Jangan menambah foto pelanggan asli.

## Jangan

- Jangan mengubah header, palet, atau susunan Beranda tanpa tiket dan persetujuan.
- Jangan menambah warna baru di luar `lib/core/app_theme.dart`.
- Jangan memakai bottom sheet untuk Notifikasi atau Profil.
- Jangan membuat komponen baru kalau `ServiceCard`, `FeaturedServiceCard`, `StatusBadge`, `OverdueBadge`, `SearchGlyph`, atau `TintedImage` sudah cukup.
- Jangan push langsung ke `main`.
- Jangan mengubah `docs/DESIGN.md` sendirian.

## Aturan branch

1. Tarik `main` terbaru:
   ```powershell
   git checkout main
   git pull
   ```
2. Buat branch sendiri, jangan pakai branch orang lain:
   ```powershell
   git checkout -b feat/<nomor-tiket>-<slug>
   ```
   Contoh: `feat/3-daftar-antrean`, `fix/12-ringkasan-pendapatan`, `style/5-timeline`.
3. Commit dengan awalan `feat:`, `fix:`, `style:`, `test:`, atau `docs:`.
4. Push branch sendiri:
   ```powershell
   git push -u origin feat/3-daftar-antrean
   ```
5. Buka pull request ke `main`, tulis `Closes #<nomor>`.
6. Tunggu Review gate memberi label `lulus`. Jangan minta merge sebelum lulus.
7. Hanya pemilik repo yang merge. Setelah merge, hapus branch.

Jangan pernah:
- `git push origin main`
- `git push --force`
- mengerjakan dua tiket di satu branch

## Checklist sebelum pull request UI

- [ ] Bandingkan dengan `docs/team/screenshots/beranda.png`.
- [ ] Header, palet, dan susunan tidak berubah tanpa tiket.
- [ ] Tidak ada warna di luar tema.
- [ ] `flutter analyze` bersih.
- [ ] `flutter test` lulus.
- [ ] Screenshot sebelum dan sesudah dilampirkan di PR.
- [ ] Diuji di lebar 360 dan skala font 1,3.

## Kalau butuh pola baru

Buka issue dulu, jelaskan layar dan alasannya. Tunggu persetujuan sebelum menulis kode. Jangan mengubah UI yang sudah disetujui secara diam-diam.

## Teks untuk grup

> UI Brave Service sudah di-acc. Sebelum bikin layar, baca `docs/team/UI-BRIEF.md` dan lihat screenshot-nya. Jangan ubah header, palet, atau layout Beranda. Kerja di branch sendiri, PR ke `main`, tunggu label `lulus`, dan jangan push langsung ke `main`.
