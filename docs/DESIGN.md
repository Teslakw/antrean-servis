# Arah Visual

Dibaca sebagai: aplikasi operasional konter servis di HP Android, dengan gaya **monochrome clean**: latar abu sejuk, kartu putih besar, aksen hitam, dan bilah navigasi kaca terang yang mengambang.

Tujuan: cepat dibaca sambil berdiri di meja servis. Satu angka penting per kartu, status selalu terbaca, aksi utama langsung terlihat.

## Palet

| Nama | Hex | Dipakai untuk | Kontras |
|---|---|---|---|
| Latar | `#F4F5F7` | Latar halaman, rata tanpa gradien | Dasar |
| Tinta | `#111318` | Teks utama, tombol, ikon aktif | 17,03:1 di atas latar, 18,58:1 di atas putih |
| Redup | `#666C75` | Teks sekunder, label, ikon non-aktif | 4,85:1 di atas latar, 5,29:1 di atas putih |
| Aksen | `#111318` | Tombol utama, ikon aktif, tautan | 17,03:1 di atas latar, 18,58:1 untuk teks putih di atasnya |
| Aksen lembut | `#F1F2F4` | Latar tile ikon dan pill kecil | 16,59:1 untuk teks/ikon tinta di atasnya |
| Putih | `#FFFFFF` | Kartu, input, kaca | Dasar |
| Tile lembut | `#F7F7F9` | Tile ikon di dalam kartu | Dasar sekunder |
| Garis | `#E6E7EB` | Pemisah tipis | Batas non-teks |

Permukaan kaca:

| Varian | Warna dasar | Efek | Dipakai untuk |
|---|---|---|---|
| Kaca terang | gradien `#FFFFFF` alpha 60% ke `#E9EBF0` alpha 40% + batas putih | Blur 40 px, bayangan 0 8 30 rgba(0,0,0,0.12) | Satu bilah navigasi bawah dengan lekuk tengah |

Kartu tidak memakai kaca, gradien, atau border. Kedalaman datang dari bayangan lembut dan latar abu. Tidak ada panel hitam pekat dan tidak ada aksen ungu.

Warna status memakai pasangan WCAG di `lib/core/status_meta.dart`:

| Status | Latar | Teks | Kontras |
|---|---|---|---|
| Diterima | `#E8EDF5` | `#2F3E57` | 9,17:1 |
| Dicek | `#FDF3E0` | `#6B3F00` | 8,16:1 |
| Dikerjakan | `#E5EDFB` | `#1F3C78` | 9,03:1 |
| Selesai | `#E3F3E8` | `#14532D` | 7,92:1 |
| Diambil | `#EDEAE4` | `#44403C` | 8,56:1 |
| Lewat waktu | `#FCE8E6` | `#8C1D18` | 7,74:1 |

Status tidak boleh dibedakan hanya lewat warna. Selalu ada teks status.

## Tipografi

Font sistem Android (Roboto). Alasan: tidak memuat font dari jaringan, tajam di layar kecil, dan sudah dikenal pengguna.

| Peran | Ukuran | Berat | Contoh |
|---|---|---|---|
| Judul hero | 30 | 800 | "Servis hari ini" |
| Judul layar | 22 | 800 | "Detail servis" |
| Judul bagian/kartu | 16 sampai 18 | 700 | "Servis terbaru" |
| Isi | 14 | 400 | Kalimat penjelas |
| Label | 12 | 500 sampai 600 | "Antrean berikutnya" |

Judul hero memakai tinggi baris 1,06 dan letter spacing -0,8. Angka rupiah dan nomor antrean memakai angka tabular.

## Jarak, bentuk, dan bayangan

- Satuan jarak 4. Padding halaman 20, jarak antarkartu 10 sampai 12, padding dalam kartu 14 sampai 16.
- Radius kartu 24, kartu stat 20, tile ikon 12, input 16, tombol dan chip berbentuk pil (999).
- Bayangan kartu: `0 10 24 rgba(16,24,40,0.08)` ditambah `0 2 4 rgba(0,0,0,0.03)`.
- Tidak ada garis tepi pada kartu. Garis hanya untuk pemisah di dalam kartu.
- Bilah navigasi bawah: satu bar kaca terang dengan lekuk di tengah, radius 28, mengambang 12 px dari tepi, empat ikon outline, dan tombol plus hitam di tengah.
- Layar yang menampilkan daftar memberi ruang bawah 144 px supaya kartu terakhir tidak tertutup dock.

## Komponen

### Kartu servis

```text
[foto 86]  SRV-012              [Selesai]
           Budi Santoso

           Lenovo · Laptop
           Masuk 24 Nov 2026    [Lewat 4 hari]
```

- Thumbnail foto perangkat 86 px, radius 16, warna asli dengan saturasi sedikit diturunkan.
- Kode antrean 11,5 px berat 700 warna redup.
- Nama pelanggan 15 px berat 700.
- Badge status di kanan atas.
- Baris bawah: tanggal masuk dan badge lewat waktu.
- Seluruh kartu bisa diketuk, area ketuk minimal 48 dp.

### Badge status

Pil lembut, teks status, warna dari `styleForStatus`, padding 10x4, ukuran 12 berat 600.

### Badge lewat waktu

Ikon jam dan teks "Lewat N hari", hanya bila `Service.isOverdue` benar.

### Kartu ringkasan

Label kecil "Ringkasan hari ini" di atas tiga angka di dalam kartu antrean: masuk, selesai, dan pendapatan. Angka besar tabular, label kecil, dipisah garis tipis. Pendapatan memakai `formatRupiah`. Angka nol ditulis `0` atau `Rp 0`.

### Kartu servis berfoto

Dipakai di carousel Beranda. Foto perangkat di atas, informasi di bawah: kode, nama, merek dan jenis, tanggal masuk. Badge status di kiri atas foto, badge lewat waktu di bawahnya. Lebar 208, radius 22.

### Chip kategori

Baris horizontal: Semua, Laptop, HP, Lewat. Chip aktif berwarna hitam dengan teks putih. Semua, Laptop, HP, dan Lewat memakai ikon, bukan foto. Chip menyaring carousel, bukan data utama.

### Banner foto

Kartu foto bengkel dengan gradien gelap, label kecil, judul putih, pill status, dan tautan "Cek sekarang". Warna teks mengikuti status: `#FFDAD6` untuk peringatan, putih redup untuk aman.

### Foto

- `assets/images/hero-workshop.jpg` untuk hero Beranda.
- `assets/images/banner-repair.jpg` untuk banner perhatian.
- `assets/images/device-laptop.jpg` dan `device-phone.jpg` untuk thumbnail.
- Semua foto lokal, sumber di `assets/images/ATTRIBUTION.md`.
- Foto memakai warna asli dengan saturasi sedikit diturunkan lewat `TintedImage`; jangan grayscale penuh. Lapisan gelap tipis tetap dipakai di area teks.
- Tidak ada foto pelanggan asli di aplikasi.

### Logo

- `assets/images/logo-brave.png`: varian terang, huruf B hitam dengan bilah diagonal putih, latar transparan. Dipakai di header (30 px) dan sheet Profil (42 px).
- `assets/images/logo-brave-dark.png`: varian gelap, huruf B putih dengan bilah hitam bergaris putih, latar transparan.
- `assets/images/logo-brave-launcher.png`: komposisi kotak hitam membulat dengan varian gelap untuk ikon Android.
- Nama aplikasi: Brave Service.
- Logo dibuat ulang sebagai vektor lokal; tidak memakai gambar dari jaringan.

### Dock

- Satu bar kaca terang dengan lekuk tengah, tinggi 64, memuat empat ikon outline.
- Ikon aktif berwarna hitam dengan titik kecil di bawahnya. Ikon non-aktif redup.
- Tombol "Servis baru" berupa lingkaran hitam 54 px di tengah, dengan cincin putih dan animasi shine monokrom yang berputar 4 detik.
- Animasi shine berhenti saat pengaturan kurangi gerak aktif.
- Ikon Beranda dan Antrean berpindah tab. Ikon Cari membuka halaman pencarian. Ikon Profil membuka halaman profil. Lonceng di header membuka halaman Notifikasi.
- Semua ikon memakai outline Material dan punya tooltip serta label semantik.

### Tombol

- Aksi utama: pil hitam, teks putih, tinggi 52.
- Aksi sekunder: pil putih, garis `#E6E7EB`, teks tinta.
- Aksi teks: hitam, tanpa isian.
- Satu aksi utama per layar.

## Susunan layar

**Splash.** Latar canvas, logo launcher 96 px di tengah, ring tipis yang membesar dan memudar, teks Brave Service muncul setelah logo. Animasi total sekitar 2,4 detik. Logo tidak fade dari transparan; cukup scale dari 0,68 ke 1 agar tidak berkedip. Ketuk di mana saja untuk lewati. Splash native memakai warna canvas yang sama.

**Beranda.** Header: gear di kiri, logo Brave Service dan nama di tengah, lonceng notifikasi di kanan. Ikon profil ada di navigasi bawah, bukan di header. Di bawahnya tanggal hari ini, bukan sapaan, lalu judul "Servis hari ini". Kartu foto workshop dengan pil "Workshop". Di bawahnya kartu putih antrean berikutnya yang menumpuk: nomor, tombol plus hitam, tanggal, pill "Hari ini", dan tiga angka ringkasan. Baris chip Semua, Laptop, HP, Lewat dengan thumbnail perangkat. Banner foto bengkel berisi status perhatian dan tautan cek. Bagian "Servis terbaru" berupa carousel kartu berfoto perangkat. Dock kaca terang dengan plus di tengah.

**Notifikasi.** Feed aktivitas, bukan daftar kartu. Judul layar di tengah. Dikelompokkan Hari ini, Kemarin, lalu tanggal lengkap. Baris ringkas: ikon status kecil, judul aktivitas, nama pelanggan · perangkat, dan jam di kanan, dengan garis pemisah tipis. Tanpa foto profil atau thumbnail besar. Setiap baris membuka detail. Bunyi sistem dan haptic sekali saat ada event baru selama aplikasi aktif; bukan push notification latar belakang. Keadaan kosong menjelaskan belum ada notifikasi.

**Onboarding.** Setelah splash pertama kali, satu layar dengan kolase foto perangkat, judul besar, deskripsi singkat, dan tombol gelap penuh. `Lanjut` membuka login; guest bisa lanjut tanpa akun. Flag disimpan di `shared_preferences`.

**Login.** Header gelap dengan logo, kartu form mengambang, email/password, lupa password, masuk, dan tautan daftar. Daftar memakai nama, email, password, dan persetujuan. Verifikasi memakai tautan email; Google ditunda di #68.

**Pengaturan.** Halaman penuh dari gear Beranda: toggle suara/getar, pintu Sinkronisasi perangkat, reset data lokal dengan dua konfirmasi, versi, penyimpanan, dan kredit foto.

**Profil.** Halaman penuh dari ikon profil di dock. Guest menampilkan keadaan tamu dan tombol `Masuk akun` bila auth tersedia; akun aktif menampilkan email dan tombol `Keluar`. Google Sign-In ditunda di #68.

**Cari.** Halaman penuh dengan field pencarian autofocus, hasil nama atau nomor antrean, dan keadaan kosong. Dibuka dari ikon Cari di dock.

**Antrean.** Kolom pencarian putih, baris chip filter (aktif gelap, non-aktif putih), daftar `ServiceCard`, tarik untuk muat ulang.

**Form.** Field putih dengan label, pemilih jenis perangkat berupa dua tombol segmen, date picker, tombol simpan pil merah penuh di bawah.

**Detail.** Foto kondisi dalam kartu membulat dengan tombol kembali melayang dan pil "Foto kondisi". Isi mengalir di halaman putih tanpa kartu per bagian: kode, status, nama pelanggan, chip perangkat/tanggal, harga final dengan estimasi dicoret bila ada, keluhan, dan timeline riwayat. Bilah aksi bawah berisi satu tombol status; tombol nota memakai gaya sekunder di dekat harga.

## Keadaan

| Keadaan | Tampilan |
|---|---|
| Memuat | Indikator di tengah, latar bersih |
| Kosong | Kartu putih, ikon, satu kalimat, satu tombol aksi |
| Tidak ada hasil | "Tidak ada servis yang cocok." dan tombol hapus filter |
| Galat | Kartu putih, pesan spesifik, tombol "Coba lagi" |

## Gerak

Tab dock berubah dalam 180 ms. Chip kategori berubah dalam 180 ms. Splash memakai animasi logo dan teks sekitar 2,4 detik, termasuk pengecualian yang disengaja. Shine tombol plus berjalan satu kali saat aplikasi dibuka, tidak berulang, supaya emulator dan baterai tidak terbebani. Selain itu, tidak ada animasi masuk, parallax, atau animasi dekoratif. Alasannya, aplikasi dipakai berulang setiap hari.

## Aksesibilitas

- Target sentuh minimal 48x48 dp.
- Kontras minimal 4,5:1 untuk teks normal.
- Status selalu punya teks, tidak hanya warna.
- Tombol ikon punya tooltip atau label semantik.
- Skala font sampai 1,3 tidak memotong teks.
- Fokus keyboard terlihat.

## Penulisan

- Bahasa Indonesia, kalimat pendek, kata kerja di depan: "Simpan servis", "Kabari pelanggan", "Lihat semua".
- Angka format Indonesia: `Rp 1.250.000`, `27 Nov 2026`.
- Tidak memakai em dash, tanda seru, atau "Silakan".

## Placeholder

`PlaceholderView` hanya penanda sementara. Setiap layar yang selesai menghapus pemakaiannya. Placeholder tidak boleh muncul di APK yang dikumpulkan.
