# Arah Visual

Dibaca sebagai: aplikasi operasional konter servis modern di HP Android, memadukan keterbacaan tinggi dengan gaya **glassmorphism** (kaca buram mengambang, kartu putih lembut, dan aksen koral yang tegas).

Tujuannya tetap cepat dibaca sambil berdiri di depan meja servis: satu angka penting per kartu, status selalu terbaca, dan aksi utama langsung terlihat.

## Palet

| Nama | Hex | Dipakai untuk | Kontras |
|---|---|---|---|
| Latar | `#F4F5F7` | Latar halaman (kanvas abu sejuk) | Dasar |
| Tinta | `#18181B` | Teks utama, kartu kategori aktif | 16,24:1 di atas latar, 17,72:1 di atas putih |
| Redup | `#52525B` | Teks sekunder, label, ikon non-aktif | 7,09:1 di atas latar, 7,73:1 di atas putih |
| Aksen | `#D12A1F` | Tombol utama, tab aktif, fokus, tautan | 4,74:1 di atas latar, 5,17:1 di atas putih dan untuk teks putih di atasnya |
| Aksen lembut | `#FEF2F2` | Latar ikon tile spesifikasi | 4,73:1 untuk ikon/teks aksen di atasnya |
| Putih | `#FFFFFF` | Permukaan kartu dan input | Dasar |
| Tile lembut | `#F8F9FB` | Tile di dalam kartu detail/ringkasan | Dasar sekunder |
| Garis | `#E4E4E7` | Garis tipis kartu, pemisah | Batas non-teks |

Permukaan kaca (*frosted glass*):

| Varian | Warna dasar | Efek | Dipakai untuk |
|---|---|---|---|
| Kaca terang | `#FFFFFF` alpha 55% (gradien 68% ke 45%) + batas putih alpha 85% | Blur 22 px + bayangan lembut | Panel hero/pencarian, tombol ikon kaca di atas gambar/header |
| Kaca gelap | `#18181B` gradien 47% ke 65% + batas putih alpha 38% | Blur 24 px + bayangan lembut | Bilah navigasi bawah mengambang terpadu, kartu sorotan kaca |

Warna status (tetap memakai pasangan WCAG kontras tinggi di `lib/core/status_meta.dart`):

| Status | Latar | Teks | Kontras |
|---|---|---|---|
| Diterima | `#E8EDF5` | `#2F3E57` | 9,17:1 |
| Dicek | `#FDF3E0` | `#6B3F00` | 8,16:1 |
| Dikerjakan | `#E5EDFB` | `#1F3C78` | 9,03:1 |
| Selesai | `#E3F3E8` | `#14532D` | 7,92:1 |
| Diambil | `#EDEAE4` | `#44403C` | 8,56:1 |
| Lewat waktu | `#FCE8E6` | `#8C1D18` | 7,74:1 |

Semua pasangan di atas diukur dengan rumus kontras WCAG. Kalau salah satu warna berubah, ukur ulang sebelum merge. Status tidak boleh dibedakan hanya lewat warna: selalu ada teks status.

## Tipografi

Font sistem Android (Roboto). Alasan: tidak perlu memuat font dari jaringan, tajam di layar kecil, dan hurufnya sudah dikenal pengguna.

| Peran | Ukuran | Berat |
|---|---|---|
| Kode antrean di detail | 28 | 700 |
| Judul layar | 22 | 700 |
| Judul kartu | 16 | 600 |
| Isi | 14 | 400 |
| Label dan keterangan | 12 | 500 |

Baris isi maksimal 2 baris sebelum dipotong dengan elipsis. Angka rupiah memakai angka tabular (`fontFeatures: [FontFeature.tabularFigures()]`) supaya tidak bergeser.

## Jarak, bentuk, dan kaca

- Satuan jarak 4. Padding halaman 16, jarak antarkartu 12, padding dalam kartu 16.
- Radius kartu utama 20, tile di dalam kartu 14, input 14, tombol aksi utama dan chip filter berbentuk pil (999), badge 999 (pil lembut).
- Kartu putih memakai bayangan difus lembut (`#18181B` alpha 6%, blur 20, offset Y 8) dan batas 1 px `#E4E4E7`.
- Bilah navigasi bawah berupa kapsul kaca gelap mengambang (`BackdropFilter` blur 18 px) di atas konten yang bisa digulir, dengan tab aktif berbentuk pil warna aksen `#D12A1F`, didampingi tombol pil `"Servis baru"`.
- Layar yang menampilkan daftar di belakang bilah navigasi memberi ruang bawah agar kartu paling bawah tidak tertutup saat digulir habis.

## Komponen

### Kartu servis (`ServiceCard`)

Dipakai di Beranda dan Antrean dengan susunan sama.

```text
SRV-012                    [Selesai]
Budi Santoso
Lenovo · Laptop
Masuk 24 Nov 2026          [Lewat 4 hari]
```

- Baris pertama: kode di kiri, badge status di kanan.
- Nama pelanggan satu baris, dipotong elipsis.
- Perangkat dan merek dengan pemisah titik tengah.
- Badge lewat waktu hanya muncul bila perlu, sejajar tanggal masuk.
- Seluruh kartu bisa diketuk. Area ketuk minimal 48 dp.

### Badge status (`StatusBadge`)

Pil lembut berisi teks status, latar dan teks sesuai `styleForStatus`, radius 999, padding 10x4, ukuran 12 berat 600.

### Badge lewat waktu (`OverdueBadge`)

Ikon jam kecil dan teks "Lewat N hari". Angka hari berasal dari `daysSinceDateIn`. Hanya muncul bila `Service.isOverdue` benar.

### Kartu ringkasan (`SummaryCard`)

Tiga kartu di Beranda: angka besar (tabular), label kecil, dan opsional ikon aksen lembut atau varian kartu sorotan gelap. Pendapatan memakai `formatRupiah`. Angka nol ditampilkan sebagai `0` atau `Rp 0`, bukan tanda strip.

### Tombol

- Aksi utama: tombol pil terisi warna aksen `#D12A1F`, teks putih, tinggi minimal 48.
- Aksi sekunder: tombol bergaris `#E4E4E7` atau kaca terang, teks tinta `#18181B`.
- Aksi destruktif: teks merah `#8C1D18` tanpa isian.
- Satu aksi utama per layar.

### Dialog

Dialog hanya untuk keputusan yang mengubah data: biaya final dan konfirmasi status. Judul menjelaskan akibat, bukan pertanyaan kosong.

Contoh judul: "Tandai selesai?" dengan isi "Biaya final dipakai untuk ringkasan pendapatan." Tombol: "Batal" dan "Tandai selesai".

## Susunan layar

**Beranda (#4).** Header atmosferik lembut dengan sapaan + judul tebal 2 baris, kartu kaca mengambang berisi tanggal hari ini + nomor berikutnya (`SRV-014`) + tombol panah bulat koral, baris kartu ringkasan horizontal (kartu sorotan gelap `#18181B` + kartu putih), banner sorotan gelap dengan badge kaca di sudut kanan atas, daftar 5 servis terbaru dengan bilah kaca mengambang di bawah.

**Antrean (#3).** Kolom pencarian kapsul di atas, baris chip filter pil (aktif gelap `#18181B`, non-aktif putih) dengan jumlah per status, daftar `ServiceCard` di atas bilah kaca mengambang. Chip "Semua" aktif secara default.

**Form (#2).** Header gradien lembut dengan tombol kembali kaca bulat, judul 2 baris dengan aksen koral pada kata kedua, field input kaca/lembut (nama, HP, jenis perangkat segmen, merek, keluhan, tanggal masuk, estimasi) dengan ikon depan, dan tombol simpan pil koral penuh di bawah lengkap dengan lingkaran panah di sisi kanan.

**Detail (#5).** Header atmosferik dengan tombol kembali & aksi (WhatsApp/Nota) kaca bulat, kode besar (`SRV-012`) + badge status, kartu pelanggan bergaya elevasi putih, grid tile spesifikasi 2 kolom (latar `#F8F9FB` dengan ikon beraksen `#FEF2F2` / `#D12A1F`), timeline riwayat, dan bilah bawah kaca berisi total biaya di kiri serta tombol aksi pil koral di kanan.

## Keadaan

| Keadaan | Tampilan |
|---|---|
| Memuat (`LoadingState`) | Indikator di tengah, tanpa teks berputar |
| Kosong (`EmptyState`) | Ikon dalam wadah lembut, pesan satu kalimat, tombol aksi pil opsional |
| Galat (`ErrorState`) | Ikon galat, pesan spesifik (mis. "Data gagal dimuat."), tombol "Coba lagi" |

Keadaan galat menyebut apa yang gagal, bukan "Terjadi kesalahan".

## Gerak

Transisi halus (150–200 ms) untuk perpindahan tab pada pil kaca dan perubahan keadaan. Tidak ada animasi dekoratif berlebihan yang memperlambat kerja teknisi.

## Aksesibilitas

- Target sentuh minimal 48x48 dp.
- Kontras minimal 4,5:1 untuk teks normal, 3:1 untuk teks 18 ke atas.
- Status selalu punya teks, tidak hanya warna.
- Tombol ikon punya `tooltip` atau label semantik.
- Skala font sistem sampai 1,3 tidak memotong teks.
- Fokus keyboard terlihat, meski target utama adalah sentuh.

## Penulisan

- Bahasa Indonesia, kalimat pendek, kata kerja di depan untuk tombol: "Simpan servis", "Kabari pelanggan", "Hapus filter".
- Hindari "Silakan", "Mohon", dan tanda seru.
- Angka memakai format Indonesia: `Rp 1.250.000`, `27 Nov 2026`, `14.05`.
- Tidak memakai em dash.

## Placeholder

`PlaceholderView` hanya penanda sementara selama layar belum dikerjakan. Setiap layar yang sudah jadi menghapus pemakaian widget ini. Placeholder tidak boleh muncul di APK yang dikumpulkan.
