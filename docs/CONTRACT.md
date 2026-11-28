# Kontrak Data dan Provider

Kesepakatan antara lapisan tampilan dan lapisan data. Kalau kode berbeda dari dokumen ini, perbaiki salah satunya di pull request yang sama.

## Model

### `ServiceDraft`

Input dari form. Tidak punya `id` dan `queueCode` karena keduanya dibuat saat penyimpanan.

| Field | Tipe | Wajib | Aturan |
|---|---|---|---|
| `customerName` | `String` | ya | 1 sampai 60 karakter setelah trim |
| `phone` | `String` | ya | 10 sampai 13 digit angka |
| `deviceType` | `DeviceType` | ya | `laptop` atau `hp` |
| `brand` | `String` | ya | 1 sampai 50 karakter |
| `complaint` | `String` | ya | 1 sampai 500 karakter |
| `note` | `String?` | tidak | Catatan internal |
| `estimatedCost` | `int?` | tidak | Rupiah, tidak negatif |
| `dateIn` | `DateTime?` | tidak | Null berarti hari ini |

### `Service`

| Field | Tipe | Catatan |
|---|---|---|
| `id` | `int` | Kunci database |
| `queueSeq` | `int` | Urutan mentah |
| `queueCode` | `String` | `SRV-001` |
| `customerName` | `String` | |
| `phone` | `String` | Digit seperti diketik |
| `deviceType` | `DeviceType` | |
| `brand` | `String` | |
| `complaint` | `String` | |
| `note` | `String?` | |
| `estimatedCost` | `int?` | |
| `finalCost` | `int?` | Wajib saat `selesai` |
| `status` | `ServiceStatus` | |
| `dateIn` | `DateTime` | |
| `dateDone` | `DateTime?` | |
| `dateTaken` | `DateTime?` | |
| `createdAt` | `DateTime` | |
| `updatedAt` | `DateTime` | |

Method: `daysSinceDateIn(DateTime now)`, `isOverdue(DateTime now)`, `copyWith(...)`, `toMap()`, `Service.fromMap(Map)`.

### `StatusHistory`

`id`, `serviceId`, `fromStatus` (nullable), `toStatus`, `changedAt`, `note` (nullable). Method `toMap()` dan `StatusHistory.fromMap(Map)`.

### `DailySummary`

`inCount`, `doneCount`, `revenue`. Konstruktor `DailySummary.empty()` untuk keadaan nol.

## `ServiceRepository`

```dart
abstract class ServiceRepository {
  Future<List<Service>> findAll();
  Future<Service> insert(ServiceDraft draft);
  Future<Service> advanceStatus(int id, {int? finalCost});
  Future<List<StatusHistory>> historyFor(int serviceId);
}
```

Perilaku wajib:

- `findAll` mengurutkan `dateIn` terbaru lebih dulu. Kalau tanggal sama, `id` terbesar lebih dulu.
- `insert` membuat `queueCode`, menulis riwayat pertama (`fromStatus` null, `toStatus` diterima), dan mengembalikan servis lengkap.
- `advanceStatus` hanya memajukan satu langkah. Melempar `StateError` bila status sudah `diambil` atau id tidak ada. Melempar `ArgumentError` bila tujuan `selesai` tanpa `finalCost`.
- `advanceStatus` mengisi `dateDone` saat menjadi `selesai` dan `dateTaken` saat menjadi `diambil`.
- `historyFor` mengurutkan `changedAt` dari lama ke baru.

`InMemoryServiceRepository` adalah implementasi sementara. `SqfliteServiceRepository` dibuat di tiket #9 dan wajib memenuhi interface yang sama.

## Lapisan sqflite

Dibuat di tiket #6. Tidak mengubah interface `ServiceRepository`.

### `AppDatabase`

```dart
AppDatabase({String? path});
Future<Database> get database;
Future<void> close();
```

- `path` null berarti file `antrean_servis.db` di lokasi bawaan platform.
- Versi database 1. `onConfigure` menyalakan `PRAGMA foreign_keys = ON`.
- `onCreate` membuat `services`, `status_history`, `app_meta`, semua indeks di
  `docs/DATA-MODEL.md`, dan baris `last_queue_seq = 0`.
- `close` menutup koneksi dan mengosongkan cache, jadi `database` berikutnya
  membuka file lagi.

### `ServiceDao`

```dart
ServiceDao(AppDatabase database, {DateTime Function()? clock});
Future<List<Service>> findAll();
Future<Service> insert(ServiceDraft draft);
Future<Service> updateStatus(int id, ServiceStatus toStatus, {int? finalCost, String? note});
Future<List<StatusHistory>> findHistory(int serviceId);
Future<int> updateQueueCounter(DatabaseExecutor db);
```

- `findAll` mengurutkan `date_in DESC, id DESC`.
- `findHistory` mengurutkan `changed_at ASC, id ASC`.
- `insert` berjalan dalam satu transaksi: `updateQueueCounter`, insert servis,
  lalu insert riwayat pertama. Gagal di tengah berarti nomor tidak terpakai.
- `updateQueueCounter` membaca `last_queue_seq`, menaikkannya satu, dan
  mengembalikan nilai baru. Dipanggil dengan `Transaction` dari pemanggil.
- `updateStatus` menulis `status`, `final_cost`, `updated_at`, dan satu baris
  riwayat dalam satu transaksi. Melempar `StateError` bila id tidak ada.
- Aturan satu langkah, biaya final wajib, dan pengisian `date_done`/`date_taken`
  dikerjakan di tiket #8, bukan di DAO.
- `clock` hanya untuk test supaya tanggal deterministik.

## `ServiceProvider`

```dart
enum LoadState { idle, loading, ready, error }

class ServiceProvider extends ChangeNotifier {
  ServiceProvider(ServiceRepository repository);

  LoadState get state;
  String? get errorMessage;
  String get query;
  ServiceStatus? get filter;

  List<Service> get items;          // sudah difilter dan dicari
  List<Service> get recent;         // 5 terbaru
  Service? findById(int id);        // untuk layar detail
  String get nextQueueCode;         // untuk tampilan saja
  int countFor(ServiceStatus? status);
  DailySummary summaryFor(DateTime day);

  Future<void> load();
  Future<Service> create(ServiceDraft draft);
  Future<void> advanceStatus(int id, {int? finalCost});
  Future<List<StatusHistory>> historyFor(int serviceId);

  void setQuery(String value);
  void setFilter(ServiceStatus? value);
}
```

Perilaku wajib:

- `items` menyaring berdasarkan `filter` dan `query` sekaligus. Pencarian tidak peka huruf besar kecil dan mencocokkan nama pelanggan atau kode antrean.
- `summaryFor` menghitung masuk, selesai, dan pendapatan sesuai `docs/DATA-MODEL.md`.
- `create` menambahkan hasil ke daftar tanpa memuat ulang seluruh data.
- `advanceStatus` mengganti satu baris di daftar, tidak memuat ulang.
- `load` menangani galat: `state` menjadi `error` dan `errorMessage` berisi kalimat untuk pengguna.

## Layar

| Layar | Konstruktor | Dibuka dari |
|---|---|---|
| `HomeScreen` | `const HomeScreen()` | Tab Beranda |
| `QueueListScreen` | `const QueueListScreen()` | Tab Antrean |
| `ServiceFormScreen` | `const ServiceFormScreen()` | Tombol "Servis baru" |
| `ServiceDetailScreen` | `ServiceDetailScreen(serviceId: int)` | Kartu di Beranda atau Antrean |

Detail selalu membawa `serviceId`, bukan objek `Service`, supaya data dibaca ulang setelah status berubah.

## Format tampilan

| Kebutuhan | Fungsi | Contoh |
|---|---|---|
| Rupiah | `formatRupiah(int)` | `Rp 1.250.000` |
| Tanggal | `formatTanggal(DateTime)` | `27 Nov 2026` |
| Tanggal lengkap | `formatTanggalLengkap(DateTime)` | `Jumat, 27 November 2026` |
| Tanggal dan jam | `formatTanggalWaktu(DateTime)` | `27 Nov 2026, 14.05` |
| Nomor WhatsApp | `normalizePhoneForWhatsApp(String)` | `0812...` menjadi `62812...` |
| Kode antrean | `formatQueueCode(int)` | `SRV-001` |

## Aturan yang tidak boleh dilanggar

- Uang bertipe `int`, bukan `double`.
- Tanggal disimpan sebagai epoch milidetik.
- Perubahan status lewat repository, bukan lewat `copyWith` di layar.
- Nomor HP disimpan seperti diketik, dinormalisasi hanya saat membuka WhatsApp.
- Tidak ada method atau field baru tanpa memperbarui dokumen ini.
