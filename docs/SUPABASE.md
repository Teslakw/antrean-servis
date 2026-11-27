# Setup Awal Supabase

Dokumen ini hanya untuk **setup awal**. Belum ada sinkronisasi, belum ada layar login, dan belum ada repository Supabase. Aplikasi tetap memakai data lokal supaya syarat "tersimpan lokal" pada tugas terpenuhi.

## Pembagian data

| Lapisan | Status | Keterangan |
|---|---|---|
| Lokal | Wajib | sqflite, tiket #6 dan #7 |
| Supabase | Setup awal | Skema, RLS, auth, config. Belum dipanggil aplikasi |
| Sinkronisasi | Belum | Tiket #14, setelah MVP lulus uji |

Jangan mengganti sqflite dengan Supabase saja. Data pelanggan harus tetap bisa dibaca tanpa internet.

## 1. Buat proyek

1. Masuk ke supabase.com, buat proyek baru.
2. Nama: `brave-service`. Region: Singapore.
3. Simpan `Project URL` dan `anon public key`. Jangan pakai `service_role key`.

## 2. Jalankan skema

Buka SQL Editor, tempel isi `supabase/migrations/20261127120000_init.sql`, lalu Run.

Atau lewat Supabase CLI:

```bash
supabase link --project-ref <project-ref>
supabase db push
```

Skema membuat:

- enum `service_status` dan `device_type`
- sequence `service_queue_seq`
- tabel `services` dan `status_history`
- trigger nomor antrean `SRV-001` dan trigger `updated_at`
- indeks status, tanggal masuk, dan riwayat
- RLS untuk pengguna yang login

Nomor antrean memakai sequence, bukan `MAX(queue_seq)`, jadi tidak dipakai ulang setelah data dihapus.

## 3. Atur autentikasi

1. Authentication, Providers, Email: aktifkan.
2. Matikan "Allow new users to sign up" supaya orang luar tidak bisa mendaftar.
3. Authentication, Users: tambahkan email tiga anggota tim.
4. Belum ada layar login. Login akan dibuat saat integrasi.

## 4. Konfigurasi aplikasi

Salin contoh:

```powershell
Copy-Item config\supabase.example.json config\supabase.json
```

Isi `SUPABASE_URL` dan salah satu key: `SUPABASE_ANON_KEY` (key lama) atau `SUPABASE_PUBLISHABLE_KEY` (key baru). Kalau keduanya diisi, publishable key dipakai. Lalu jalankan:

```powershell
flutter run --dart-define-from-file=config/supabase.json
```

`config/supabase.json` sudah masuk `.gitignore`. Jangan pernah commit isinya.

Tanpa file itu, aplikasi tetap berjalan dengan data lokal. `SupabaseBootstrap` hanya menginisialisasi kalau dua nilai tersedia.

## 5. Verifikasi

- Table Editor menampilkan `services` dan `status_history`.
- Insert satu baris lewat SQL Editor, `queue_code` otomatis `SRV-001`.
- Buka aplikasi dengan config. Tidak ada error di log.
- Aplikasi belum mengirim data ke Supabase.

Contoh uji insert:

```sql
insert into public.services
  (customer_name, phone, device_type, brand, complaint)
values
  ('Uji Internal', '081234567890', 'laptop', 'Lenovo', 'Uji koneksi');
```

Hapus baris uji setelah selesai.

## RLS

Semua akses hanya untuk role `authenticated`. `anon` tidak punya izin baca atau tulis. Artinya anon key boleh ada di aplikasi, tetapi data baru bisa diakses setelah pengguna login.

Kebijakan saat ini satu toko: semua pengguna login boleh membaca dan menulis. Kalau nanti ada beberapa toko, tambahkan `shop_id` dan kebijakan per toko.

## Yang belum dikerjakan

- Layar login.
- `SupabaseServiceRepository`.
- Sinkronisasi dua arah.
- Kolom `remote_id`, `synced_at`, `is_dirty`.
- Realtime.
- Fungsi ringkasan di server.
- Uji dua perangkat.

Semua itu masuk tiket #14 dan hanya dikerjakan setelah MVP lulus uji.

## Keamanan

- Jangan pernah memakai `service_role key` di aplikasi.
- Jangan commit `config/supabase.json`.
- Jangan menaruh data pelanggan asli di seed atau test.
- RLS harus aktif sebelum aplikasi mengirim data.
- Backup proyek sebelum migrasi berikutnya.
