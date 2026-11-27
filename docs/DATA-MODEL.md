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

## Migrasi

Versi database saat ini 1. Setiap perubahan skema menaikkan versi, menambah blok `onUpgrade`, dan memperbarui dokumen ini. Data pelanggan tidak boleh hilang karena migrasi.
