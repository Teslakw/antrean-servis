# Arah Visual

Dibaca sebagai: aplikasi operasional konter servis untuk teknisi di HP Android, dengan bahasa visual kertas kerja yang tenang, dial ENERGY 2 / RHYTHM 2 / MOTION 1.

Tujuannya cepat dibaca sambil berdiri di depan meja servis: satu angka penting per kartu, status selalu terbaca, dan aksi utama tidak perlu dicari.

## Palet

| Nama | Hex | Dipakai untuk | Kontras |
|---|---|---|---|
| Kertas | `#FAF7F2` | Latar halaman | Dasar |
| Tinta | `#1C1917` | Teks utama | 16,37:1 di atas kertas |
| Redup | `#57534E` | Teks sekunder, label | 7,14:1 di atas kertas |
| Aksen | `#B45309` | Tombol utama, fokus, tautan | 4,70:1 di atas kertas, 5,02:1 untuk teks putih di atasnya |
| Putih | `#FFFFFF` | Permukaan kartu dan input | Dasar |
| Garis | `#E7E1D8` | Garis kartu, pemisah | Batas non-teks |

Warna status:

| Status | Latar | Teks | Kontras |
|---|---|---|---|
| Diterima | `#E8EDF5` | `#2F3E57` | 9,17:1 |
| Dicek | `#FDF3E0` | `#6B3F00` | 8,16:1 |
| Dikerjakan | `#E5EDFB` | `#1F3C78` | 9,03:1 |
| Selesai | `#E3F3E8` | `#14532D` | 7,92:1 |
| Diambil | `#EDEAE4` | `#44403C` | 8,56:1 |
| Lewat waktu | `#FCE8E6` | `#8C1D18` | 7,74:1 |

Semua pasangan di atas diukur dengan rumus kontras WCAG. Kalau salah satu warna berubah, ukur ulang sebelum merge.

Tidak ada gradien, kaca, atau bayangan lebar. Satu warna aksen dipakai untuk aksi utama dan fokus saja. Status tidak boleh dibedakan hanya lewat warna: selalu ada teks status.

## Tipografi

Font sistem Android (Roboto). Alasan: tidak perlu memuat font dari jaringan, tajam di layar kecil, dan hurufnya sudah dikenal pengguna.

| Peran | Ukuran | Berat |
|---|---|---|
| Kode antrean di detail | 28 | 600 |
| Judul layar | 20 | 600 |
| Judul kartu | 16 | 600 |
| Isi | 14 | 400 |
| Label dan keterangan | 12 | 500 |

Baris isi maksimal 2 baris sebelum dipotong dengan elipsis. Angka rupiah memakai angka tabular bila tersedia supaya tidak bergeser.

## Jarak dan bentuk

- Satuan jarak 4. Padding halaman 16, jarak antarkartu 12, padding dalam kartu 14.
- Radius kartu 12, tombol dan input 10, badge 6. Tidak ada bentuk pil untuk semua elemen.
- Garis pemisah 1 px warna `#E7E1D8`.
- Bayangan hanya pada tombol mengambang, untuk menandai bahwa ia melayang di atas daftar.

## Komponen

### Kartu servis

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

### Badge status

Teks saja, latar sesuai tabel status, radius 6, padding 8x4, ukuran 12 berat 500. Bukan pil, tanpa titik, tanpa ikon.

### Badge lewat waktu

Ikon jam kecil dan teks "Lewat 4 hari". Angka hari berasal dari `daysSinceDateIn`. Warna mengikuti tabel lewat waktu.

### Kartu ringkasan

Tiga kartu sejajar di Beranda: angka besar, label kecil. Pendapatan memakai `formatRupiah`. Angka nol ditampilkan sebagai `0` atau `Rp 0`, bukan tanda strip.

### Tombol

- Aksi utama: tombol terisi warna aksen, teks putih, tinggi 48.
- Aksi sekunder: tombol bergaris, teks tinta.
- Aksi destruktif: teks merah `#8C1D18` tanpa isian.
- Satu aksi utama per layar. Di Beranda, aksi utama adalah "Servis baru".

### Dialog

Dialog hanya untuk keputusan yang mengubah data: biaya final dan konfirmasi status. Judul menjelaskan akibat, bukan pertanyaan kosong.

Contoh judul: "Tandai selesai?" dengan isi "Biaya final dipakai untuk ringkasan pendapatan." Tombol: "Batal" dan "Tandai selesai".

## Susunan layar

**Beranda.** Tanggal hari ini, tiga kartu ringkasan, teks "Nomor berikutnya: SRV-014", daftar 5 servis terbaru, tombol mengambang "Servis baru". Fokus layar: tombol servis baru.

**Antrean.** Kolom pencarian di atas, baris chip filter dengan jumlah, daftar kartu. Chip "Semua" aktif secara default. Fokus layar: daftar.

**Form.** Field berurutan: nama, HP, jenis perangkat, merek, keluhan, tanggal masuk, estimasi. Pemilih jenis perangkat berupa dua tombol segmen. Tombol simpan di bawah, selebar layar.

**Detail.** Kode besar dan badge status, kartu pelanggan dengan tombol chat, kartu perangkat dan keluhan, kartu biaya, timeline riwayat, bilah aksi di bawah berisi ubah status dan menu nota.

## Keadaan

| Keadaan | Tampilan |
|---|---|
| Memuat | Indikator di tengah, tanpa teks berputar |
| Kosong, belum ada data | Ikon, satu kalimat, satu tombol aksi |
| Kosong, hasil pencarian | "Tidak ada servis yang cocok.", tombol "Hapus filter" |
| Galat | Kalimat "Data gagal dimuat.", tombol "Coba lagi" |

Keadaan galat menyebut apa yang gagal, bukan "Terjadi kesalahan".

## Gerak

MOTION 1. Hanya transisi halaman bawaan dan perubahan keadaan selama 150 ms. Tidak ada animasi masuk, parallax, atau animasi dekoratif. Alasan: aplikasi dipakai berulang setiap hari, gerak berlebih memperlambat.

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
