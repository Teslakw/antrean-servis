# Setup Awal Supabase

Dokumen ini untuk setup dan sinkronisasi. Sinkronisasi #14 sudah ada di kode: login email, tarik/dorong Supabase, dan layar status. Migrasi remote serta uji dua perangkat masih dijalankan manual oleh pemilik atau Mangde.

## Proyek yang dipakai

| Item | Nilai |
|---|---|
| Nama | `brave-service` |
| Ref | `mnvaeiooauuvarfjnjrj` |
| Region | `ap-southeast-1` (Singapore) |
| Status | active |
| Migrasi | `init`, `fix_function_search_path`, `rapikan_skema` |
| RLS | aktif |
| Security advisor | skema bersih; 1 warning Auth: leaked password protection belum aktif |
| Performance advisor | 2 unused index INFO karena database masih kosong |

Config lokal sudah dibuat di `config/supabase.json` dan tidak masuk git.

Status 27 November 2026: dua user aplikasi sudah diundang dan dikonfirmasi. Login lewat layar Sinkronisasi (#14); entry dari Pengaturan ditambahkan pemilik layar.

## Pembagian data

| Lapisan | Status | Keterangan |
|---|---|---|
| Lokal | Wajib | sqflite, tiket #6 dan #7 |
| Supabase | Setup awal | Skema, RLS, auth, config. Belum dipanggil aplikasi |
| Perapian skema | Dikerjakan | Tiket #31, audit sebelum sinkronisasi |
| Sinkronisasi | Dikerjakan | Tiket #14: auth email, `SyncService`, `client_id`, `photo_path` |

Jangan mengganti sqflite dengan Supabase saja. Data pelanggan harus tetap bisa dibaca tanpa internet.

## Perapian skema (#31)

Migrasi `supabase/migrations/20261129100000_rapikan_skema.sql` sudah diterapkan
ke proyek remote pada 29 November 2026. Tidak ada migrasi lama yang diubah.
Uji insert menghasilkan `SRV-001`, riwayat dua baris, dan data uji dibersihkan.

Hasil audit terhadap `docs/DATA-MODEL.md`:

| Bagian | Kondisi |
|---|---|
| `queue_code` dari trigger | Sudah cocok dengan `formatQueueCode`, tidak diubah |
| Trigger `updated_at` | Sudah ada dan `search_path` sudah diamankan di migrasi kedua |
| Indeks daftar | Diganti `idx_services_date_in_id (date_in desc, id desc)`, indeks `date_in` tunggal dihapus |
| Akses `anon` pada sequence | Dicabut di migrasi ini, tabel sudah dicabut sejak `init` |
| `status_history` | Ditegaskan append-only, privilege update/delete dicabut |
| `shop_id` | Sengaja belum ditambahkan |

Keputusan penting: **riwayat status ditulis aplikasi, bukan trigger database**,
supaya tidak terduplikasi saat sinkronisasi #14. Alasan lengkap dan peta skema
lokal vs Supabase ada di `docs/DATA-MODEL.md`.

Cara menjalankan dan memverifikasi:

1. Backup proyek dari dashboard.
2. Jalankan migrasi lewat SQL Editor atau `supabase db push`.
3. Jalankan `test/supabase/skema_test.sql`. Bagian yang memang diharapkan gagal:
   update dan delete pada `status_history`, serta select sebagai `anon`.
4. Buka Database, Advisors. Tempel hasil security dan performance advisor di
   pull request.
5. Pastikan tidak ada data `Uji Skema` yang tersisa.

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
3. Authentication, Users: tambahkan email anggota tim.
4. Belum ada layar login. Login akan dibuat saat integrasi.

Selama aplikasi belum punya URL web, jangan memakai tombol **Invite user**. Link undangan memakai **Site URL** dan default-nya `http://localhost:3000`, sehingga penerima akan mendarat di localhost. Buat user lewat **Add user, Create new user**, isi password sementara, dan aktifkan **Auto Confirm User**. Kirim kredensial lewat jalur pribadi, bukan tiket atau grup.

Kalau tetap memakai invite, buka **Authentication, URL Configuration** lebih dulu:

1. Ganti **Site URL** dari `http://localhost:3000` ke URL yang benar-benar bisa dibuka.
2. Tambahkan `http://localhost:3000` ke **Redirect URLs** hanya untuk pengembangan lokal.
3. Kirim ulang undangan setelah URL disimpan.

### Undangan membuka localhost

Gejala: setelah klik tautan undangan, browser membuka `http://localhost:3000` atau halaman kosong.

Penyebab: Site URL Auth masih default, atau kolom Redirect URL saat invite diisi localhost. Ini bukan masalah tabel `services` dan bukan tanda akun gagal dibuat.

Yang perlu dicek:

1. Authentication, URL Configuration, Site URL.
2. Authentication, Users: pastikan email sudah `Confirmed`.
3. Organization, Team: undangan dashboard berbeda dari undangan user aplikasi. Link dashboard tidak memakai Site URL aplikasi.
4. Kalau akun sudah `Confirmed`, tidak perlu invite ulang. Cukup perbaiki URL untuk undangan berikutnya.

MCP Supabase yang dipakai proyek ini belum punya alat untuk mengubah Auth URL. Perubahan Site URL dilakukan dari dashboard.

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

## Akses anggota tim

Ada tiga lapisan akses yang berbeda. Jangan dicampur.

### 1. Akses dashboard Supabase

- Pemilik proyek membuka Organization, Team, lalu mengundang email masing-masing anggota.
- Beri role **Developer**, bukan Owner. Owner hanya untuk pemilik repo.
- Setiap anggota memakai akun Supabase sendiri. Jangan berbagi password.
- Developer bisa membuka Table Editor, SQL Editor, dan melihat API key. Cukup untuk membaca skema dan membantu debugging.

### 2. Akses aplikasi ke Supabase

Aplikasi memakai `Project URL` dan `anon` atau `publishable key`. Key ini memang dirancang untuk klien, jadi boleh ada di aplikasi selama RLS aktif.

- Setiap anggota menyalin `config/supabase.example.json` menjadi `config/supabase.json` di komputernya sendiri.
- Isi dengan URL dan key dari Project Settings, API.
- File itu tidak masuk git. Jangan mengirim lewat commit atau memory agent.
- Jalankan dengan `--dart-define-from-file=config/supabase.json`.
- Kalau tidak punya file itu, aplikasi tetap jalan dengan data lokal.

### 3. Akses data pelanggan

Data hanya bisa dibaca setelah pengguna login. RLS mencabut akses `anon`.

- Pemilik membuat satu user aplikasi per anggota di Authentication, Users.
- Matikan pendaftaran publik.
- Anggota login dengan email masing-masing setelah layar login dibuat.
- Saat ini layar login belum ada, jadi aplikasi belum mengirim atau membaca data Supabase.

### Yang tidak boleh dibagikan

- `service_role key`: hanya untuk server atau admin, jangan pernah masuk aplikasi, repo, atau chat.
- Password akun Supabase.
- Isi `config/supabase.json` di repo.

### Migrasi dan perubahan skema

- Satu orang saja yang menjalankan migrasi ke proyek remote, yaitu pemilik atau Mangde.
- Anggota lain mengusulkan perubahan lewat pull request ke `supabase/migrations/`.
- Jangan menjalankan `supabase db push` dari beberapa komputer sekaligus tanpa koordinasi.
- Sebelum migrasi, backup proyek dari dashboard.

### Checklist undangan

- [ ] Undang email anggota ke Organization sebagai Developer.
- [ ] Anggota menerima undangan dan bisa membuka proyek.
- [ ] Pemilik membuat user aplikasi di Authentication, Users.
- [ ] Anggota membuat `config/supabase.json` sendiri.
- [ ] Anggota menjalankan aplikasi dengan `--dart-define-from-file`.
- [ ] Pastikan `config/supabase.json` tidak muncul di `git status`.

Undangan Organization dan user Authentication adalah dua hal berbeda. Link Organization menuju dashboard Supabase; link user aplikasi memakai Site URL proyek. Jangan menganggap user aplikasi sudah punya akses SQL Editor.

## Sinkronisasi (#14)

Kode yang terlibat: `lib/services/sync_service.dart`, `lib/data/remote/`,
`lib/services/auth_service.dart`, `lib/providers/sync_provider.dart`,
`lib/screens/sync_screen.dart`. Layar dibuka dari Pengaturan; entry-nya
ditambahkan pemilik layar setelah PR #14.

Langkah mengaktifkan:

1. Backup proyek, lalu jalankan `supabase/migrations/20261130120000_sinkronisasi.sql`.
   Migrasi menambah `services.client_id uuid unique` dan `services.photo_path text`,
   lalu mengisi `client_id` baris lama dengan UUID.
2. Pastikan `config/supabase.json` terisi dan jalankan aplikasi dengan
   `--dart-define-from-file=config/supabase.json`.
3. Buka layar Sinkronisasi, login dengan user aplikasi dari dashboard.
4. Tekan "Sinkron sekarang".

Aturan sinkronisasi:

- **Local-first.** Aplikasi tetap membaca sqflite. Supabase hanya dipanggil saat
  login atau tombol sinkron.
- **Kunci baris `client_id`.** Berasal dari `services.remote_id` lokal, dibuat
  sebagai UUID v4 saat insert. Push mengulang baris yang sama tanpa menggandakan.
- **Kode antrean dari server.** Saat insert, aplikasi mengirim kode lokal sebagai
  pengisi `NOT NULL`; trigger `set_queue_code` menimpanya dengan kode final dari
  sequence server. Update tidak mengirim `queue_seq`/`queue_code`. Baris lokal
  yang masih dirty boleh dinomori ulang bila kode server bentrok; baris yang
  sudah sinkron tidak pernah dinomori ulang.
- **Konflik `updated_at` terbaru menang.** Sinkron menarik semua baris remote
  lebih dulu. Baris remote yang lebih baru menimpa baris lokal, termasuk yang
  masih dirty. Baris lokal yang lebih baru dipertahankan, lalu didorong.
  `updated_at` di server selalu waktu server (trigger `touch_updated_at`).
- **Riwayat status.** `status_history` belum disinkronkan penuh. Saat tarikan
  mengubah status, satu baris riwayat bertanda "Sinkron" ditulis supaya detail
  tidak kosong. Riwayat lengkap dari perangkat lain menyusul di tiket terpisah.
- **Keamanan.** Hanya role `authenticated`. Tidak ada `service_role` di aplikasi,
  dan kredensial tidak ditulis di repo.

Uji dua perangkat (manual):

1. Login di HP A dan HP B dengan user berbeda.
2. Buat servis di HP A, tekan sinkron, lalu sinkron di HP B. Servis muncul dengan
   kode final yang sama di kedua perangkat.
3. Ubah status di HP B, sinkron, lalu sinkron di HP A. Status dan riwayat
   "Sinkron" ikut terlihat.
4. Matikan internet di HP A, buat servis, nyalakan internet, sinkron. Kode lokal
   sementara berganti kode server.
5. Ubah servis yang sama di dua perangkat saat offline, lalu sinkron bergantian.
   Perubahan dengan `updated_at` terbaru menang.

## Yang belum dikerjakan

- Realtime.
- Fungsi ringkasan di server.
- Sinkronisasi penuh `status_history`.
- Uji dua perangkat pada perangkat fisik.
- Entry layar Sinkronisasi dari Pengaturan (dikerjakan pemilik layar).

## Keamanan

- Jangan pernah memakai `service_role key` di aplikasi.
- Jangan commit `config/supabase.json`.
- Jangan menaruh data pelanggan asli di seed atau test.
- RLS harus aktif sebelum aplikasi mengirim data.
- Backup proyek sebelum migrasi berikutnya.
