# PRD: Brave Service (Aplikasi Antrean Servis Laptop dan HP)

Versi 1.0 · 27 November 2026 · Flutter, Provider, sqflite

## 1. Ringkasan

Aplikasi Android untuk satu konter servis kecil. Teknisi mencatat perangkat yang masuk, memindahkan status pengerjaan, dan memberi tahu pelanggan lewat WhatsApp saat perangkat selesai. Data disimpan di perangkat, jadi aplikasi tetap jalan tanpa internet.

Masalah yang diselesaikan: catatan servis yang tersebar di buku tulis dan chat membuat status sulit dicek, pelanggan menanyakan hal yang sama berulang, dan pemilik tidak tahu berapa perangkat masuk dan berapa uang masuk hari itu.

Rumusan masalah di atas berasal dari brief tugas. Kalau laporan butuh angka lapangan, isi dengan hasil wawancara konter yang benar-benar dilakukan, lengkap dengan tanggal dan narasumber.

## 2. Tujuan dan ukuran

| Tujuan | Ukuran | Cara mengukur |
|---|---|---|
| Pencatatan lebih cepat dari buku tulis | Satu entri selesai di bawah 60 detik | Stopwatch, 10 entri berturut-turut di perangkat uji |
| Status bisa dijawab tanpa membuka buku | Semua servis aktif punya status dan riwayat waktu | Periksa isi database setelah uji alur |
| Pelanggan tidak ditelepon satu per satu | Pesan WhatsApp terisi nomor antrean dan biaya | Uji tombol kabari pada 5 data |
| Ringkasan harian bisa dipercaya | Angka ringkasan sama dengan hitungan manual | Bandingkan dengan data uji yang dihitung tangan |

Target waktu adalah target yang harus diukur saat pengujian, bukan klaim hasil.

## 3. Pengguna

| Peran | Siapa | Yang dikerjakan |
|---|---|---|
| Pemilik atau teknisi | 1 sampai 2 orang di konter | Input servis, ubah status, kirim kabar, lihat ringkasan |
| Pelanggan | Tidak memakai aplikasi | Menerima pesan WhatsApp dan nota |

MVP tanpa login. Siapa pun yang memegang HP konter bisa melakukan semua aksi. Login baru relevan kalau sinkronisasi API dikerjakan.

## 4. Lingkup

### 4.1 Wajib

1. Form servis masuk dengan validasi.
2. Nomor antrean otomatis `SRV-001`.
3. Status dengan enum lima nilai dan riwayat perubahan.
4. Daftar antrean dengan filter, pencarian, dan penanda lewat 3 hari.
5. Detail servis dengan aksi ubah status dan estimasi biaya.
6. Ringkasan hari ini: masuk, selesai, pendapatan.
7. Data lokal, format rupiah dan tanggal Indonesia.
8. State management Provider.

### 4.2 Nilai tambah

9. Tombol "Kabari pelanggan" lewat WhatsApp.
10. Nota servis dalam bentuk PDF yang bisa dibagikan.

### 4.3 Cadangan

11. Sinkronisasi API.
12. Edit dan hapus servis, ekspor CSV.

### 4.4 Di luar lingkup

Stok sparepart, pembayaran online, multi-cabang, aplikasi pelanggan, grafik laporan bulanan. Tidak dikerjakan dan tidak ditampilkan sebagai menu.

## 5. Alur utama

**Servis masuk.** Beranda → "Servis baru" → isi form → simpan → nomor antrean dibuat → detail terbuka → status `Diterima`.

**Pengerjaan.** Antrean → pilih kartu → detail → "Ubah ke Dicek" → konfirmasi → riwayat bertambah. Sampai `Diambil`.

**Selesai dan kabari.** Detail → "Ubah ke Selesai" → dialog biaya final terisi dari estimasi → simpan → tombol "Kabari pelanggan" aktif → WhatsApp terbuka dengan pesan terisi.

**Cari saat pelanggan datang.** Antrean → ketik nama atau `SRV-` → pilih hasil → detail.

## 6. Aturan bisnis

| ID | Aturan |
|---|---|
| BR-01 | Nomor antrean naik satu per satu secara global, `SRV-` plus minimal 3 digit. Nomor tidak dipakai ulang walau data dihapus |
| BR-02 | Status hanya maju satu langkah: `Diterima → Dicek → Dikerjakan → Selesai → Diambil`. Tidak ada lompat dan tidak ada mundur |
| BR-03 | Setiap perubahan status menulis satu baris riwayat berisi status asal, tujuan, dan waktu |
| BR-04 | `Selesai` wajib punya biaya final. Dialog memakai estimasi sebagai nilai awal |
| BR-05 | `dateDone` diisi saat menjadi `Selesai`, `dateTaken` saat menjadi `Diambil` |
| BR-06 | Servis ditandai lewat waktu bila selisih hari kalender lebih dari 3 dan status belum `Selesai` atau `Diambil` |
| BR-07 | Tanggal masuk tidak boleh masa depan. Tanggal lampau boleh untuk input susulan |
| BR-08 | Nomor HP disimpan sebagai digit seperti diketik. Normalisasi ke `62` hanya saat membuka WhatsApp |
| BR-09 | Estimasi boleh kosong. Biaya final wajib saat `Selesai`. Keduanya bilangan bulat, tidak negatif |
| BR-10 | Status tidak bisa diubah setelah `Diambil` |
| BR-11 | Satu pelanggan boleh punya beberapa servis aktif. Nomor HP tidak unik |

**Keputusan A-1:** pendapatan hari ini dihitung dari biaya final servis yang berubah ke `Diambil` hari itu, karena uang diterima saat barang diambil. Kalau konter menagih saat `Selesai`, ubah definisi di `docs/DATA-MODEL.md` dan `summaryFor`.

## 7. Kebutuhan fungsional

Setiap kebutuhan punya tiket. Nomor tiket mengacu ke GitHub Issues.

### 7.1 Komponen dan keadaan bersama

| ID | Kebutuhan | Tiket |
|---|---|---|
| FR-32 | Komponen `StatusBadge`, `OverdueBadge`, `ServiceCard`, `SummaryCard`, `EmptyState`, `ErrorState`, `LoadingState` dengan tampilan konsisten | #1 |
| FR-33 | Setiap layar punya keadaan kosong, memuat, dan galat dengan tombol "Coba lagi" | #1 |

### 7.2 Beranda

| ID | Kebutuhan | Tiket |
|---|---|---|
| FR-01 | Tiga kartu ringkasan hari ini: masuk, selesai, pendapatan | #4 |
| FR-02 | Daftar 5 servis terbaru dengan kode, nama, status, penanda lewat waktu | #4 |
| FR-03 | Tombol "Servis baru" sebagai aksi utama | #4 |
| FR-04 | Nomor antrean berikutnya, misalnya "Nomor berikutnya: SRV-014" | #4 |
| FR-05 | Keadaan kosong dengan tombol menuju form | #4 |
| FR-06 | Keadaan memuat dan galat dengan tombol coba lagi | #4 |

### 7.3 Daftar antrean

| ID | Kebutuhan | Tiket |
|---|---|---|
| FR-07 | Semua servis urut tanggal masuk terbaru, tiap baris memuat kode, nama, perangkat dan merek, status, tanggal masuk | #3 |
| FR-08 | Filter status berbentuk chip dengan jumlah per status | #3 |
| FR-09 | Pencarian nama atau kode, tidak peka huruf besar kecil, jeda 300 ms | #3 |
| FR-10 | Filter dan pencarian berlaku bersamaan | #3 |
| FR-11 | Badge "Lewat 4 hari" dengan ikon dan teks, bukan hanya warna | #3 |
| FR-12 | Keadaan kosong dibedakan: belum ada data dan tidak ada hasil, yang kedua dengan tombol hapus filter | #3 |
| FR-13 | Tarik ke bawah untuk memuat ulang | #3 |

### 7.4 Form servis

| ID | Kebutuhan | Tiket |
|---|---|---|
| FR-14 | Field nama, HP, jenis perangkat, merek, keluhan, tanggal masuk, estimasi biaya | #2 |
| FR-15 | HP wajib angka 10 sampai 13 digit, pesan spesifik untuk tiap kesalahan | #2 |
| FR-16 | Keluhan wajib diisi, maksimal 500 karakter | #2 |
| FR-17 | Merek wajib diisi, maksimal 50 karakter | #2 |
| FR-18 | Biaya hanya angka, tidak negatif, estimasi boleh kosong | #2 |
| FR-19 | Date picker, default hari ini, tanggal masa depan ditolak | #2 |
| FR-20 | Simpan membuat nomor antrean dalam satu transaksi, lalu membuka detail dengan SnackBar berisi kode | #2, #6 |
| FR-21 | Tombol simpan tidak bisa ditekan dua kali saat proses berjalan | #2 |
| FR-22 | Keluar dari form terisi memunculkan konfirmasi buang perubahan | #2 |

### 7.5 Detail servis

| ID | Kebutuhan | Tiket |
|---|---|---|
| FR-23 | Menampilkan kode, status, perangkat, merek, nama, HP, keluhan, tanggal masuk, estimasi, biaya final, catatan | #5 |
| FR-24 | Tombol hanya menampilkan satu langkah berikutnya. `Diambil` tidak punya tombol | #5 |
| FR-25 | Konfirmasi sebelum ubah status. `Selesai` membuka dialog biaya final, `Diambil` membuka ringkasan biaya | #5 |
| FR-26 | Timeline riwayat urut lama ke baru, format `27 Nov 2026, 14.05` | #5 |
| FR-27 | Tombol "Kabari pelanggan" aktif saat `Selesai` atau `Diambil` | #5, #10 |
| FR-28 | Tombol "Bagikan nota" aktif saat `Selesai` atau `Diambil` | #5, #11 |
| FR-29 | Aksi chat membuka WhatsApp tanpa pesan otomatis | #5, #10 |
| FR-30 | Hapus servis hanya untuk `Diterima` atau `Dicek`, dengan dua konfirmasi | Belum ada tiket |
| FR-31 | Edit data sebelum `Dikerjakan`, nomor antrean tidak berubah | Belum ada tiket |

FR-30 dan FR-31 masuk cadangan. Buat tiket baru hanya kalau MVP dan nilai tambah sudah lulus uji.

## 8. Validasi dan pesan

| Kondisi | Pesan |
|---|---|
| Nama kosong | Nama pelanggan wajib diisi. |
| HP kosong | Nomor HP wajib diisi. |
| HP berisi selain angka | Nomor HP hanya boleh berisi angka. |
| HP 9 atau 14 digit | Nomor HP harus 10 sampai 13 digit. |
| Merek kosong | Merek perangkat wajib diisi. |
| Keluhan kosong | Keluhan wajib diisi. |
| Biaya negatif | Biaya tidak boleh negatif. |
| Tanggal masa depan | Tanggal masuk tidak boleh lewat dari hari ini. |
| Biaya final kosong saat Selesai | Isi biaya final sebelum menandai selesai. |

Validasi berjalan saat field kehilangan fokus dan saat simpan ditekan. Pesan muncul di bawah field terkait.

## 9. Data

Skema, enum, dan aturan turunan ada di `docs/DATA-MODEL.md`. Kontrak model dan provider ada di `docs/CONTRACT.md`. Keduanya sumber kebenaran, bukan dokumen ini.

## 10. Tampilan

Arah visual, palet, komponen, dan susunan layar ada di `docs/DESIGN.md`. Ringkasnya: navigasi bawah dua tab (Beranda, Antrean) dengan tombol "Servis baru" sebagai aksi mengambang, dan detail dibuka dari kartu.

## 11. Nilai tambah

### 11.1 Kabari pelanggan

Template:

> Halo {nama}, {Laptop/HP} Anda ({kode}) sudah selesai dan bisa diambil. Biaya: {rupiah}. Terima kasih.

Aturan teknis:

- Nomor dinormalisasi ke `62` lewat `normalizePhoneForWhatsApp`.
- Tautan disusun dengan `Uri.https('wa.me', '/$nomor', {'text': pesan})`, bukan penggabungan string manual.
- `AndroidManifest.xml` memuat blok `<queries>` untuk paket `com.whatsapp` dan skema `https`, syarat Android 11 ke atas.
- Kalau WhatsApp tidak terpasang, tampilkan SnackBar berisi pesan dan tombol salin.

### 11.2 Nota servis

PDF satu halaman memakai `pdf`, dibagikan lewat `printing`. Isi: identitas bengkel, kode antrean, tanggal masuk dan selesai, data pelanggan, perangkat, keluhan, rincian biaya, status akhir, catatan.

Nama, alamat, dan logo bengkel belum ada, jadi nota memakai `[NAMA BENGKEL]` sampai pemilik memberi data. Jangan mengarang identitas.

### 11.3 API

Backend yang dipilih: **Supabase**. Setup awal (skema, RLS, auth, config) ada di `docs/SUPABASE.md` dan `supabase/migrations/`. Sinkronisasi penuh belum dikerjakan; tiketnya #14 dan berlabel `blocked` sampai #9 dan #12 selesai.

Aplikasi tetap memakai data lokal (sqflite) supaya syarat tugas terpenuhi. Supabase dipakai untuk akses beberapa perangkat setelah MVP lulus uji. Aplikasi menulis ke sqflite dulu, lalu mendorong baris dengan `updated_at` lebih baru ke server dan menarik perubahan saat aplikasi dibuka. Konflik diselesaikan dengan `updated_at` terbaru menang dan dicatat di log.

Mockapi.io lebih cepat dipasang tetapi tanpa autentikasi, sehingga data pelanggan terbuka bagi siapa pun yang tahu URL. Untuk tugas yang menampilkan data pelanggan, Supabase lebih mudah dipertanggungjawabkan.

Tambahan bila jalur ini diambil: kolom `remote_id`, `synced_at`, `is_dirty`, layar status sinkron, penanganan offline, dan uji dua perangkat.

## 12. Kebutuhan non-fungsional

| ID | Kebutuhan | Verifikasi |
|---|---|---|
| NFR-01 | Semua alur wajib jalan tanpa internet | Mode pesawat |
| NFR-02 | Data tidak hilang saat aplikasi ditutup paksa | Simpan, matikan paksa, buka lagi |
| NFR-03 | Beranda terisi di bawah 2 detik pada 500 data | Ukur di perangkat uji, catat hasil |
| NFR-04 | Daftar 500 data bisa digulir tanpa tersendat terlihat | Uji di perangkat kelas menengah |
| NFR-05 | Target sentuh minimal 48x48 dp | Periksa tiap tombol ikon |
| NFR-06 | Kontras teks minimal 4,5:1 | Sudah diukur untuk palet di `docs/DESIGN.md`, ulangi bila warna berubah |
| NFR-07 | Skala font 1,3 tidak memotong teks | Ubah ukuran font Android |
| NFR-08 | Nomor HP dan nama tidak masuk log rilis | Periksa `debugPrint` dan build rilis |
| NFR-09 | Tidak ada kredensial di repo | Periksa sebelum kumpul |
| NFR-10 | Jalan di Android 10 ke atas | Uji dua versi Android |

## 13. Arsitektur

Alur: layar → `ServiceProvider` → `ServiceRepository` → sqflite. Widget tidak membuka database. Detail ada di `docs/ARCHITECTURE.md`.

## 14. Pengujian

Daftar uji otomatis dan manual ada di `docs/TESTING.md`. Setiap tiket menyebut uji yang harus lulus.

## 15. Cara kerja dan pembagian

Tiga orang. Teslakw memegang beranda, daftar, detail, komponen bersama, dan nota PDF, Mangde memegang lapisan data dan API, Mahesa memegang form dan WhatsApp. Nama, fitur per layar, tiket per orang, dan urutan tahap ada di `docs/team/README.md`. Panduan AI untuk masing-masing anggota ada di `docs/team/AI-GUIDE.md`.

| Peran | Isi | Tiket |
|---|---|---|
| FE | Semua layar, komponen bersama, tema, format tampilan | #1 sampai #5 |
| BE inti | Model, sqflite, provider, aturan status, integrasi | #6 sampai #9 |
| BE pendukung | WhatsApp, nota, pengujian, rilis, laporan | #10 sampai #14 |

Pekerjaan mengikuti tiket GitHub, bukan jadwal tanggal. Urutan yang disarankan:

1. FE mengerjakan #1 dan #2. BE inti mengerjakan #6.
2. Setelah #1 selesai, FE mengerjakan #3, #4, #5.
3. BE inti melanjutkan #7 dan #8, lalu #9 setelah layar detail selesai.
4. BE pendukung mengerjakan #10 dan #11 setelah #5, lalu #12 dan #13.

Tiket yang masih menunggu diberi label `blocked`. Jangan mulai tiket berlabel itu.

Aturan kerja:

- Satu tiket, satu branch, satu pull request.
- Review minimal satu orang lain.
- `flutter analyze` dan `flutter test` lulus sebelum merge.
- File di luar area sendiri tidak diubah tanpa persetujuan pemilik.

## 16. Risiko

| Risiko | Dampak | Penanganan |
|---|---|---|
| FE menjadi bottleneck karena empat layar | Tiket lain menunggu | #1 dikerjakan lebih dulu supaya layar berikutnya cepat, komponen dipakai ulang |
| API dikerjakan terlalu awal | MVP tidak selesai | API hanya dibuka setelah MVP dan nilai tambah lulus uji |
| WhatsApp tidak terbuka di Android 11 | Demo nilai tambah gagal | Blok `<queries>` ditambahkan sejak awal, diuji di HP fisik |
| Format nomor beragam | Pesan gagal terkirim | Normalisasi `62`, uji T-04 dan T-13 |
| Data hilang saat ganti HP | Catatan hilang | Ekspor CSV atau sinkronisasi masuk cadangan, batasan ditulis di laporan |
| Tanggal perangkat diubah | Penanda lewat waktu meleset | Dicatat sebagai batasan yang diterima |
| Merge bentrok | Waktu habis | Kepemilikan file per peran |

## 17. Kriteria selesai

- Empat halaman berjalan dan bisa dinavigasi bolak-balik.
- Servis baru tersimpan, nomor antrean berurutan tanpa duplikat.
- Validasi HP, keluhan, merek, biaya, dan tanggal sesuai bagian 8.
- Status hanya maju satu langkah, setiap perubahan tercatat.
- Daftar bisa difilter, dicari, dan menandai servis lewat 3 hari.
- Ringkasan hari ini cocok dengan hitungan manual.
- Format rupiah dan tanggal Indonesia benar di semua layar dan nota.
- Tombol WhatsApp mengisi pesan sesuai template dan nomor format `62`.
- Keadaan kosong, memuat, dan galat ada di layar yang menampilkan data.
- `flutter analyze` bersih, test lulus, uji manual dicatat.
- README berisi cara menjalankan dan batasan.
- APK rilis dan video demo 5 menit siap.

## 18. Keputusan yang masih terbuka

1. Nama bengkel dan kota untuk judul serta nota.
2. Dasar pendapatan: `Diambil` (dipakai sekarang) atau `Selesai`.
3. API masuk lingkup atau tetap cadangan.
4. Target platform: Android saja atau perlu iOS dan web.
5. Status boleh mundur untuk koreksi salah tekan atau tetap maju saja.
6. Nama tiga anggota dan tenggat pengumpulan.
