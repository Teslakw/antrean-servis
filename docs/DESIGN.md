# Arah Visual

Dibaca sebagai: aplikasi operasional konter servis di HP Android, dengan gaya **glass clean**: latar abu rata, kartu putih besar, aksen merah tegas, dan kaca gelap transparan di dock serta kartu perhatian.

Tujuan: cepat dibaca sambil berdiri di meja servis. Satu angka penting per kartu, status selalu terbaca, aksi utama langsung terlihat.

## Palet

| Nama | Hex | Dipakai untuk | Kontras |
|---|---|---|---|
| Latar | `#EEF0F3` | Latar halaman, rata tanpa gradien | Dasar |
| Tinta | `#15161A` | Teks utama | 15,84:1 di atas latar, 18,08:1 di atas putih |
| Redup | `#5C6370` | Teks sekunder, label, ikon non-aktif | 5,30:1 di atas latar, 6,05:1 di atas putih |
| Aksen | `#D12A1F` | Tombol utama, ikon aksen, tautan | 4,53:1 di atas latar, 5,17:1 di atas putih |
| Aksen lembut | `#FDF1F0` | Latar tile ikon dan pill kecil | 4,68:1 untuk teks/ikon aksen di atasnya |
| Putih | `#FFFFFF` | Kartu, input, dock aktif | Dasar |
| Tile lembut | `#F6F7F9` | Tile ikon di dalam kartu | Dasar sekunder |
| Garis | `#E5E7EB` | Pemisah tipis | Batas non-teks |

Permukaan kaca:

| Varian | Warna dasar | Efek | Dipakai untuk |
|---|---|---|---|
| Frosted dock | gradien `#18191D` alpha 65% ke 50% + batas putih 25% | Blur 40 px, bayangan 0 14 30 rgba(16,24,40,0.20) | Bilah navigasi bawah |
| Frosted card | gradien `#18191D` alpha 75% ke 60% + batas putih 19% | Blur 30 px, bayangan kartu | Kartu perhatian |

Kartu biasa tidak memakai kaca, gradien, atau border. Kedalaman datang dari bayangan lembut dan latar abu. Tidak ada hitam pekat. Kaca frosted harus tembus pandang, sehingga warna dan bentuk di belakangnya masih terlihat samar dan kabur.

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
- Bilah navigasi bawah: kapsul frosted gelap, radius 28, padding 8, mengambang 16 px dari tepi, dengan tab aktif berupa pil putih dan ikon merah.
- Layar yang menampilkan daftar memberi ruang bawah 144 px supaya kartu terakhir tidak tertutup dock.

## Komponen

### Kartu servis

```text
[ikon]  SRV-012              [Selesai]
        Budi Santoso

        Lenovo · Laptop
        Masuk 24 Nov 2026    [Lewat 4 hari]
```

- Tile ikon perangkat 38 px, latar `#F6F7F9`, ikon merah.
- Kode antrean 13 px berat 700 warna redup.
- Nama pelanggan 15 px berat 700.
- Badge status di kanan atas.
- Baris bawah: tanggal masuk dan badge lewat waktu.
- Seluruh kartu bisa diketuk, area ketuk minimal 48 dp.

### Badge status

Pil lembut, teks status, warna dari `styleForStatus`, padding 10x4, ukuran 12 berat 600.

### Badge lewat waktu

Ikon jam dan teks "Lewat N hari", hanya bila `Service.isOverdue` benar.

### Kartu ringkasan

Tiga angka di dalam kartu antrean: masuk, selesai, dan pendapatan. Angka besar tabular, label kecil, dipisah garis tipis. Pendapatan memakai `formatRupiah`. Angka nol ditulis `0` atau `Rp 0`.

### Kartu servis berfoto

Dipakai di carousel Beranda. Foto perangkat di atas, informasi di bawah: kode, nama, merek dan jenis, tanggal masuk. Badge status di kiri atas foto, badge lewat waktu di bawahnya. Lebar 208, radius 22.

### Chip kategori

Baris horizontal: Semua, Laptop, HP, Lewat. Chip aktif berwarna tinta dengan teks putih. Laptop dan HP memakai thumbnail foto perangkat; Semua dan Lewat memakai ikon. Chip menyaring carousel, bukan data utama.

### Banner foto

Kartu foto bengkel dengan gradien gelap, label kecil, judul putih, pill status, dan tautan "Cek sekarang". Warna teks mengikuti status: `#FFDAD6` untuk peringatan, putih redup untuk aman.

### Foto

- `assets/images/hero-workshop.jpg` untuk hero Beranda.
- `assets/images/banner-repair.jpg` untuk banner perhatian.
- `assets/images/device-laptop.jpg` dan `device-phone.jpg` untuk thumbnail.
- Semua foto lokal, sumber di `assets/images/ATTRIBUTION.md`.
- Foto diberi grayscale dan tint merah 18% lewat `TintedImage` supaya menyatu dengan palet.
- Tidak ada foto pelanggan asli di aplikasi.

### Kartu perhatian

Kaca frosted gelap dengan ikon jam di lingkaran merah, label kecil `#FFDAD6`, judul putih, dan panah putih. Muncul hanya bila ada servis lewat 3 hari. Mengetuk kartu membuka daftar antrean.

### Dock

- Kapsul frosted gelap, tinggi 64, tab aktif berupa pil putih dengan ikon merah dan label tinta.
- Tab non-aktif hanya ikon putih 72%.
- Tombol "Servis baru" berupa lingkaran merah 46 px di ujung kanan.
- Tooltip dan label semantik untuk setiap aksi.

### Tombol

- Aksi utama: pil merah, teks putih, tinggi 52.
- Aksi sekunder: pil putih, garis `#E5E7EB`, teks tinta.
- Aksi teks: merah, tanpa isian.
- Satu aksi utama per layar.

## Susunan layar

**Beranda.** Sapaan dan judul dua baris, dua tombol bulat: notifikasi dan konter. Kartu foto workshop dengan pil "Workshop". Di bawahnya kartu putih antrean berikutnya yang menumpuk: nomor, tombol plus merah, tanggal, pill "Hari ini", dan tiga angka ringkasan. Baris chip Semua, Laptop, HP, Lewat dengan thumbnail perangkat. Banner foto bengkel berisi status perhatian dan tautan cek. Bagian "Servis terbaru" berupa carousel kartu berfoto perangkat. Dock frosted gelap di bawah.

**Antrean.** Kolom pencarian putih, baris chip filter (aktif gelap, non-aktif putih), daftar `ServiceCard`, tarik untuk muat ulang.

**Form.** Field putih dengan label, pemilih jenis perangkat berupa dua tombol segmen, date picker, tombol simpan pil merah penuh di bawah.

**Detail.** Kode besar dan badge status, kartu pelanggan, kartu perangkat, kartu biaya, timeline riwayat, dan bilah aksi bawah. Tombol WhatsApp dan nota memakai gaya sekunder.

## Keadaan

| Keadaan | Tampilan |
|---|---|
| Memuat | Indikator di tengah, latar bersih |
| Kosong | Kartu putih, ikon, satu kalimat, satu tombol aksi |
| Tidak ada hasil | "Tidak ada servis yang cocok." dan tombol hapus filter |
| Galat | Kartu putih, pesan spesifik, tombol "Coba lagi" |

## Gerak

Tab dock berubah dalam 180 ms. Chip kategori berubah dalam 180 ms. Tidak ada animasi masuk, parallax, atau animasi dekoratif. Alasannya, aplikasi dipakai berulang setiap hari.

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
