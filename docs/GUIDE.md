# Panduan Brave Service

Panduan bergambar untuk build `release/soal`. Aplikasi dipakai oleh teknisi konter untuk mencatat servis, memantau status, dan melihat ringkasan harian.

**Build:** `v0.1.0`  
**Platform:** Android 10+  
**Data:** lokal di perangkat

## Alur Singkat

```mermaid
flowchart LR
    A[Beranda] --> B[Servis baru]
    B --> C[Isi form]
    C --> D[Simpan]
    D --> E[Detail servis]
    E --> F[Ubah status]
    A --> G[Antrean]
    G --> E
    H[Cari] --> E
```

## 1. Beranda

<img src="guide-images/01-beranda.png" width="320" alt="Beranda Brave Service" />

Beranda menampilkan:

- Tanggal hari ini dan judul **Servis hari ini**.
- Kartu **Antrean berikutnya** dengan nomor `SRV-xxx`.
- Ringkasan hari ini: masuk, selesai, dan pendapatan.
- Filter cepat: Semua, Laptop, HP, Lewat.
- Banner perhatian jika ada servis lewat 3 hari.
- Daftar servis terbaru.

Tombol **+** di tengah dock membuka form servis baru.

Kartu **Servis terbaru** memakai foto kondisi yang diunggah. Aset laptop atau HP bawaan hanya dipakai sebagai fallback bila servis belum punya foto.

<img src="guide-images/09-beranda-kartu.png" width="320" alt="Kartu servis memakai foto asli" />

## 2. Antrean

<img src="guide-images/02-antrean.png" width="320" alt="Daftar antrean" />

Fitur daftar:

- Semua servis urut tanggal masuk terbaru.
- Pencarian nama pelanggan atau kode antrean.
- Filter status dengan jumlah data.
- Badge **Lewat N hari** untuk servis yang melewati batas.
- Ketuk kartu untuk membuka detail.

Keadaan kosong dibedakan antara belum ada data dan tidak ada hasil filter.

## 3. Form Servis

<img src="guide-images/03-form.png" width="320" alt="Form servis" />

Field yang diisi:

| Field | Aturan |
|---|---|
| Nama pelanggan | Wajib, maksimal 60 karakter |
| Nomor HP | Wajib, 10 sampai 13 digit angka |
| Jenis perangkat | Laptop atau HP |
| Merek perangkat | Wajib, maksimal 50 karakter |
| Keluhan | Wajib, maksimal 500 karakter |
| Tanggal masuk | Tidak boleh melewati hari ini |
| Estimasi biaya | Opsional, angka rupiah |

Nomor antrean dibuat otomatis setelah tombol **Simpan servis** ditekan.

## 4. Foto Kondisi

<img src="guide-images/04-foto-kondisi.png" width="700" alt="Tombol foto kondisi" />

Foto kondisi bersifat opsional.

1. Tekan **Kamera** untuk mengambil foto baru.
2. Tekan **Galeri** untuk memilih foto yang sudah ada.
3. Setelah dipilih, preview muncul di form.
4. Tekan **Hapus foto** untuk membatalkan pilihan.

File foto disalin ke folder dokumen aplikasi. Path disimpan di database dan ditampilkan kembali di halaman detail. Jika file hilang, detail memakai aset perangkat sebagai fallback.

<img src="guide-images/10-form-foto-preview.png" width="320" alt="Preview foto kondisi di form" />

Setelah foto dipilih, preview langsung tampil di form. Foto yang sama dipakai di kartu Beranda, daftar Antrean, hasil pencarian, dan hero detail.

## 5. Detail Servis

<img src="guide-images/05-detail.png" width="320" alt="Detail servis" />

Detail menampilkan:

- Foto kondisi perangkat.
- Kode antrean, pelanggan, nomor HP, dan tanggal masuk.
- Keluhan dan data perangkat.
- Estimasi dan biaya final.
- Timeline riwayat status.

Tombol bawah memajukan status satu langkah. Status `Selesai` meminta biaya final; status `Diambil` menghilangkan tombol perubahan status.

## 7. Dialog Biaya Final

<img src="guide-images/07-dialog-biaya.png" width="320" alt="Dialog biaya final" />

Saat status diubah menjadi `Selesai`, aplikasi meminta biaya final. Nilai estimasi dipakai sebagai isian awal. Biaya harus berupa angka rupiah dan tidak boleh negatif.

## 8. Konfirmasi Diambil

<img src="guide-images/08-dialog-ambil.png" width="320" alt="Konfirmasi pengambilan" />

Sebelum status menjadi `Diambil`, aplikasi menampilkan biaya final dan meminta konfirmasi. Setelah dikonfirmasi, status tidak bisa diubah lagi.

## 9. Pencarian

<img src="guide-images/06-cari.png" width="320" alt="Halaman pencarian" />

Halaman Cari memakai field autofocus. Hasil disaring berdasarkan nama pelanggan atau kode antrean. Jika tidak ada hasil, tampil penjelasan dan saran mencoba kata kunci lain.

## Alur Status

```mermaid
stateDiagram-v2
    [*] --> Diterima
    Diterima --> Dicek
    Dicek --> Dikerjakan
    Dikerjakan --> Selesai
    Selesai --> Diambil
    Diambil --> [*]
```

Aturan:

- Satu langkah per aksi.
- `Selesai` wajib memiliki biaya final.
- `Diambil` adalah status akhir.
- Setiap perubahan menulis riwayat dengan waktu.

## Data Lokal

```mermaid
flowchart LR
    UI[Layar] --> P[ServiceProvider]
    P --> R[Repository]
    R --> DB[(sqflite)]
    FORM[Form foto] --> PS[PhotoStorage]
    PS --> FILES[(Folder dokumen)]
```

- Database dan foto tetap di perangkat.
- Tidak ada login atau sinkronisasi pada build ini.
- Menghapus data aplikasi akan menghapus servis dan foto terkait.

## Pekerjaan Harian

### Servis masuk

1. Beranda -> tombol **+**.
2. Isi form.
3. Opsional: ambil foto.
4. Tekan **Simpan servis**.

### Memajukan status

1. Buka detail servis.
2. Tekan tombol status di bawah.
3. Untuk `Selesai`, isi biaya final.
4. Untuk `Diambil`, konfirmasi pengambilan.

### Mencari servis

1. Buka Antrean atau Cari.
2. Ketik nama atau `SRV-`.
3. Pilih hasil.

## Batasan Build

- Satu perangkat, belum ada sinkronisasi.
- Belum ada login atau akun.
- Belum ada WhatsApp dan nota PDF pada build ini.
- Uji kamera dan galeri di HP fisik masih perlu dilakukan.

## Unduh APK

APK resmi ada di halaman Releases:

**[Brave Service v0.1.0](https://github.com/Teslakw/antrean-servis/releases/latest)**

Panduan instalasi ada di [README](../README.md#download-dan-instal).
