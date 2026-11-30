# Model Data

Sumber kebenaran untuk skema, enum, dan aturan turunan. Kode yang berbeda dari dokumen ini dianggap bug.

## Enum

| Enum | Nilai | Catatan |
|---|---|---|
| `ServiceStatus` | `diterima`, `dicek`, `dikerjakan`, `selesai`, `diambil` | Urutan deklarasi menentukan langkah berikutnya |
| `DeviceType` | `laptop`, `hp` | Label tampilan `Laptop` dan `HP` |

`ServiceStatus.next` mengembalikan status setelahnya, dan `null` untuk `diambil`. `ServiceStatus.isFinished` bernilai benar untuk `selesai` dan `diambil`. `ServiceStatus.canEdit` bernilai benar untuk `diterima` dan `dicek`.

## Tabel `services`

| Kolom | Tipe | Aturan |
|---|---|---|
| `id` | INTEGER | Primary key, autoincrement |
| `queue_seq` | INTEGER | Unik, naik satu per satu, tidak dipakai ulang |
| `queue_code` | TEXT | Unik, `SRV-` + minimal 3 digit |
| `customer_name` | TEXT | Wajib, maksimal 60 karakter |
| `phone` | TEXT | Wajib, 10 sampai 13 digit angka, disimpan seperti diketik |
| `device_type` | TEXT | `laptop` atau `hp` |
| `brand` | TEXT | Wajib, maksimal 50 karakter |
| `complaint` | TEXT | Wajib, maksimal 500 karakter |
| `note` | TEXT | Boleh kosong |
| `photo_path` | TEXT | Boleh kosong, path file foto kondisi perangkat |
| `remote_id` | TEXT | UUID v4 buatan perangkat, unik; null untuk baris lama yang belum pernah didorong |
| `synced_at` | INTEGER | Epoch milidetik sinkron terakhir; null bila belum pernah |
| `is_dirty` | INTEGER | 1 bila ada perubahan lokal yang belum didorong, 0 bila sudah |
| `estimated_cost` | INTEGER | Boleh kosong, tidak boleh negatif |
| `final_cost` | INTEGER | Wajib saat `selesai`, tidak boleh negatif |
| `status` | TEXT | Salah satu nilai `ServiceStatus` |
| `date_in` | INTEGER | Epoch milidetik, tidak boleh masa depan |
| `date_done` | INTEGER | Diisi saat status menjadi `selesai` |
| `date_taken` | INTEGER | Diisi saat status menjadi `diambil` |
| `created_at` | INTEGER | Epoch milidetik |
| `updated_at` | INTEGER | Epoch milidetik |

```sql
CREATE TABLE services (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  queue_seq       INTEGER NOT NULL UNIQUE,
  queue_code      TEXT    NOT NULL UNIQUE,
  customer_name   TEXT    NOT NULL,
  phone           TEXT    NOT NULL,
  device_type     TEXT    NOT NULL CHECK (device_type IN ('laptop','hp')),
  brand           TEXT    NOT NULL,
  complaint       TEXT    NOT NULL,
  note            TEXT,
  photo_path      TEXT,
  remote_id       TEXT,
  synced_at       INTEGER,
  is_dirty        INTEGER NOT NULL DEFAULT 1,
  estimated_cost  INTEGER CHECK (estimated_cost IS NULL OR estimated_cost >= 0),
  final_cost      INTEGER CHECK (final_cost IS NULL OR final_cost >= 0),
  status          TEXT    NOT NULL CHECK (status IN ('diterima','dicek','dikerjakan','selesai','diambil')),
  date_in         INTEGER NOT NULL,
  date_done       INTEGER,
  date_taken      INTEGER,
  created_at      INTEGER NOT NULL,
  updated_at      INTEGER NOT NULL
);

CREATE INDEX idx_services_status ON services(status);
CREATE INDEX idx_services_date_in ON services(date_in);
CREATE UNIQUE INDEX idx_services_remote_id
  ON services(remote_id) WHERE remote_id IS NOT NULL;
```

## Tabel `status_history`

| Kolom | Tipe | Aturan |
|---|---|---|
| `id` | INTEGER | Primary key, autoincrement |
| `service_id` | INTEGER | Foreign key ke `services.id`, hapus berantai |
| `from_status` | TEXT | Null untuk baris pertama |
| `to_status` | TEXT | Wajib |
| `changed_at` | INTEGER | Epoch milidetik |
| `note` | TEXT | Boleh kosong |

```sql
CREATE TABLE status_history (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  service_id  INTEGER NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  from_status TEXT,
  to_status   TEXT NOT NULL,
  changed_at  INTEGER NOT NULL,
  note        TEXT
);

CREATE INDEX idx_history_service ON status_history(service_id, changed_at);
```

## Tabel `app_meta`

```sql
CREATE TABLE app_meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

Kunci `last_queue_seq` menyimpan nomor terakhir. Nomor berikutnya dibaca dan dinaikkan di dalam transaksi yang sama dengan insert servis. `MAX(queue_seq)` tidak dipakai karena akan memakai ulang nomor setelah baris terakhir dihapus.

## Aturan turunan

| Aturan | Definisi |
|---|---|
| Nomor antrean | `formatQueueCode(seq)` menghasilkan `SRV-001`, dan `SRV-1000` setelah 999 |
| Lewat waktu | Selisih hari kalender `hari ini - date_in` lebih dari 3 dan status belum `selesai` atau `diambil` |
| Status maju | Satu langkah per aksi. Tidak ada lompat, tidak ada mundur |
| Biaya final | Diisi saat status berubah ke `selesai`. Dialog memakai estimasi sebagai nilai awal |
| Pendapatan hari ini | Jumlah `final_cost` servis yang `date_taken` jatuh pada hari itu |
| Barang masuk hari ini | Jumlah servis yang `date_in` jatuh pada hari itu |
| Selesai hari ini | Jumlah servis yang `date_done` jatuh pada hari itu |

Batas hari memakai tengah malam waktu lokal perangkat.

## Urutan transaksi insert

```text
BEGIN IMMEDIATE
  ambil last_queue_seq dari app_meta
  seq = last_queue_seq + 1
  simpan last_queue_seq = seq
  insert services dengan queue_seq = seq
  insert status_history (from null, to diterima)
COMMIT
```

Kalau insert gagal, transaksi dibatalkan dan nomor tidak terpakai.

## Peta skema lokal vs Supabase

Ditambahkan di tiket #31. Skema Supabase dibuat di #28 dan dirapikan di #31.
Aplikasi tetap memakai sqflite; Supabase belum dipanggil sampai #14.

| Konsep | sqflite lokal | Supabase |
|---|---|---|
| `id` | INTEGER autoincrement | `bigint generated by default as identity` |
| `queue_seq` | Diisi aplikasi dari `app_meta.last_queue_seq` di dalam transaksi | `default nextval('service_queue_seq')` |
| `queue_code` | Diisi aplikasi lewat `formatQueueCode` | Diisi trigger `set_queue_code`, format sama |
| `status`, `device_type` | TEXT dengan CHECK | enum `service_status`, `device_type` |
| `remote_id` | TEXT UUID v4 di `services.remote_id` | `client_id uuid unique` |
| `photo_path` | `services.photo_path` TEXT | `services.photo_path` text |
| Semua tanggal | INTEGER epoch milidetik | `timestamptz` |
| `updated_at` | Diisi DAO | Trigger `touch_updated_at`, menimpa nilai klien |
| Penghitung antrean | Tabel `app_meta` | Tidak ada, digantikan sequence |
| Riwayat status | Insert oleh DAO dalam transaksi | Insert oleh aplikasi, tanpa trigger |
| `updated_at` saat sinkron | Waktu perangkat | Selalu waktu server (trigger) |
| Kode antrean saat sinkron | Sementara dari `app_meta` | Final dari sequence server |

Konversi tanggal saat sinkronisasi: `to_timestamp(epoch_ms / 1000.0)` untuk
menulis, dan `(extract(epoch from kolom) * 1000)::bigint` untuk membaca.

### Keputusan desain dari #31

1. **Riwayat status ditulis aplikasi, bukan trigger database.** Lokal sudah
   menulis riwayat dalam transaksi yang sama dengan perubahan status (#8).
   Trigger di server akan menggandakan baris saat sinkronisasi memutar ulang
   riwayat. Konsekuensinya, perubahan status lewat SQL Editor tidak tercatat
   otomatis dan harus dihindari.
2. **`status_history` append-only.** Tidak ada policy update/delete untuk
   `authenticated`, dan privilege-nya juga dicabut. Menghapus servis tetap
   membersihkan riwayat lewat `on delete cascade`.
3. **Indeks daftar diganti.** `idx_services_date_in_id (date_in desc, id desc)`
   menggantikan `idx_services_date_in` yang menjadi redundan. Indeks `status`
   dan `idx_history_service (service_id, changed_at)` dipertahankan.
4. **`anon` dicabut dari tabel dan sequence.** Hanya `authenticated` yang boleh
   membaca dan menulis. `service_role` tidak dipakai aplikasi.
5. **`updated_at` di server selalu waktu server.** Konflik sinkronisasi di #14
   tidak boleh mengandalkan perbandingan `updated_at` lokal dengan server.
   Kolom `remote_id`, `synced_at`, dan `is_dirty` dibahas di #14, bukan di sini.
6. **`id` lokal dan `id` Supabase tidak sama.** `queue_code` yang menjadi kunci
   pencocokan sampai #14 memutuskan kolom pemetaan.

## Migrasi

Versi database saat ini 2. Setiap perubahan skema menaikkan versi, menambah
blok `onUpgrade`, dan memperbarui dokumen ini. Data pelanggan tidak boleh hilang
karena migrasi.

| Versi | Perubahan | Tiket |
|---|---|---|
| 1 | Skema awal: `services`, `status_history`, `app_meta`, dan indeksnya | #6 |
| 2 | `services.photo_path TEXT` lewat `ALTER TABLE`; `onCreate` versi baru juga memuat kolom itu | #39 |
| 3 | `services.remote_id TEXT`, `synced_at INTEGER`, `is_dirty INTEGER NOT NULL DEFAULT 1`, dan indeks unik parsial `idx_services_remote_id` | #14 |

Path foto disimpan apa adanya, bukan isi file gambar. Penyalinan file ke folder
aplikasi dan pemilih foto dikerjakan di #40.

## Kolom sinkronisasi (#14)

- `remote_id` dibuat di perangkat sebagai UUID v4 saat insert. Push memakai id
  ini sebagai kunci idempoten, jadi pengiriman ulang tidak menggandakan baris.
  Baris lama hasil migrasi bernilai null sampai didorong pertama kali.
- `is_dirty` bernilai 1 untuk baris baru dan setiap kali `updateStatus` menulis
  perubahan lokal. Sync yang berhasil mengubahnya menjadi 0.
- `synced_at` diisi waktu sinkron terakhir dan tidak dihapus saat ada perubahan
  lokal; gabungan `is_dirty` dan `synced_at` membedakan "belum pernah sinkron"
  dari "sudah pernah, ada perubahan baru".
- `updated_at` tetap waktu lokal. Aturan konflik "`updated_at` terbaru menang"
  dibahas saat `SyncService` dikerjakan.
