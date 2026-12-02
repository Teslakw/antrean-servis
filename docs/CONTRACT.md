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
| `photoPath` | `String?` | tidak | Path file foto kondisi perangkat |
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
| `photoPath` | `String?` | Path foto kondisi, null bila belum ada |
| `remoteId` | `String?` | UUID v4 untuk pencocokan dengan Supabase |
| `syncedAt` | `DateTime?` | Sinkron terakhir, null bila belum pernah |
| `isDirty` | `bool` | Ada perubahan lokal yang belum didorong |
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

`InMemoryServiceRepository` adalah implementasi sementara untuk pengembangan layar. `SqfliteServiceRepository` dibuat di tiket #7, memenuhi interface yang sama, dan dipakai `main.dart`.

## Lapisan sqflite

`AppDatabase` dan `ServiceDao` dibuat di tiket #6, `SqfliteServiceRepository`
di tiket #7, pengaman transisi di dalam transaksi ditambah di tiket #8.
Interface `ServiceRepository` tidak berubah.

### `SqfliteServiceRepository`

```dart
SqfliteServiceRepository(AppDatabase database, {DateTime Function()? clock});
```

Meneruskan `findAll`, `insert`, dan `historyFor` ke DAO. `advanceStatus`
memegang seluruh aturan transisi, hanya di kelas ini:

- Membaca servis lewat `ServiceDao.findById`, lalu menghitung `status.next`.
- Melempar `StateError` bila id tidak ada atau status sudah `diambil`.
- Melempar `ArgumentError` bila tujuan `selesai` tanpa `finalCost`.
- Mengisi `dateDone` saat `selesai` dan `dateTaken` saat `diambil`, memakai jam
  yang sama dengan DAO lewat `clock`.
- Update baris dan insert riwayat tetap satu transaksi di dalam DAO. Kalau
  transaksi gagal, status dan riwayat sama-sama tidak berubah.
- Status yang dipakai memvalidasi dibaca ulang oleh DAO di dalam transaksi,
  jadi pembacaan awal yang kedaluwarsa tidak menghasilkan riwayat ganda.

`clock` hanya untuk test supaya tanggal deterministik.

### `AppDatabase`

```dart
AppDatabase({String? path});
Future<Database> get database;
Future<void> close();
```

- `path` null berarti file `antrean_servis.db` di lokasi bawaan platform.
- Versi database 3. `onConfigure` menyalakan `PRAGMA foreign_keys = ON`.
- `onCreate` membuat `services` (termasuk `photo_path` dan kolom sinkron),
  `status_history`, `app_meta`, semua indeks di `docs/DATA-MODEL.md`, dan baris
  `last_queue_seq = 0`.
- `onUpgrade` dari versi 1 menambah `services.photo_path`; dari versi 1 atau 2
  menambah `remote_id`, `synced_at`, `is_dirty`, dan indeks unik parsialnya.
  Tidak ada data yang dihapus.
- `close` menutup koneksi dan mengosongkan cache, jadi `database` berikutnya
  membuka file lagi.

### `ServiceDao`

```dart
ServiceDao(AppDatabase database, {DateTime Function()? clock});
Future<List<Service>> findAll();
Future<Service> findById(int id);
Future<Service> insert(ServiceDraft draft);
Future<Service> updateStatus(int id, ServiceStatus toStatus, {int? finalCost, String? note, DateTime? dateDone, DateTime? dateTaken});
Future<List<StatusHistory>> findHistory(int serviceId);
Future<int> updateQueueCounter(DatabaseExecutor db);
```

- `findAll` mengurutkan `date_in DESC, id DESC`.
- `findById` melempar `StateError` bila id tidak ada.
- `findHistory` mengurutkan `changed_at ASC, id ASC`.
- `insert` berjalan dalam satu transaksi: `updateQueueCounter`, insert servis,
  lalu insert riwayat pertama. Gagal di tengah berarti nomor tidak terpakai.
  `photoPath` dari draft disimpan ke `photo_path` apa adanya. `remoteId` dibuat
  dengan `newRemoteId()` (UUID v4), `is_dirty` bernilai 1, `synced_at` null.
- `updateQueueCounter` membaca `last_queue_seq`, menaikkannya satu, dan
  mengembalikan nilai baru. Dipanggil dengan `Transaction` dari pemanggil.
- `updateStatus` menulis `status`, `final_cost`, `date_done`, `date_taken`,
  `updated_at`, `is_dirty = 1`, dan satu baris riwayat dalam satu transaksi.
  Argumen yang null mempertahankan nilai kolom sebelumnya. Melempar `StateError`
  bila id tidak ada.
- `updateStatus` membaca ulang status di dalam transaksi dan menolak dengan
  `StateError` bila `current.status.next != toStatus`. Ini pengaman integritas:
  dua aksi yang membaca status lama tidak bisa menulis riwayat ganda. Aturan
  transisinya sendiri tetap ditentukan repository, bukan DAO.
- DAO tidak menentukan kapan kolom tanggal diisi. Itu keputusan
  `SqfliteServiceRepository.advanceStatus`.
- `clock` hanya untuk test supaya tanggal deterministik.

## `ServiceProvider`

```dart
enum LoadState { idle, loading, ready, error }

class ServiceProvider extends ChangeNotifier {
  ServiceProvider(
    ServiceRepository repository, {
    Future<void> Function()? resetData,
  });

  LoadState get state;
  String? get errorMessage;
  String get query;
  ServiceStatus? get filter;

  List<Service> get items;          // sudah difilter dan dicari
  List<Service> get recent;         // 5 terbaru
  List<Service> get allServices;    // semua, untuk feed notifikasi
  Service? findById(int id);        // untuk layar detail
  String get nextQueueCode;         // untuk tampilan saja
  int countFor(ServiceStatus? status);
  DailySummary summaryFor(DateTime day);

  Future<void> load();
  Future<Service> create(ServiceDraft draft);
  Future<void> advanceStatus(int id, {int? finalCost});
  Future<List<StatusHistory>> historyFor(int serviceId);
  Future<void> resetLocalData();   // memanggil callback reset dari main

  void setQuery(String value);
  void setFilter(ServiceStatus? value);
}
```

Perilaku wajib:

- `items` menyaring berdasarkan `filter` dan `query` sekaligus. Pencarian tidak peka huruf besar kecil dan mencocokkan nama pelanggan atau kode antrean.
- `allServices` tidak terpengaruh filter/pencarian dan dipakai feed notifikasi.
- `summaryFor` menghitung masuk, selesai, dan pendapatan sesuai `docs/DATA-MODEL.md`.
- `create` menambahkan hasil ke daftar tanpa memuat ulang seluruh data, dan mengurut ulang daftar dengan aturan `findAll` (`dateIn` terbaru, lalu `id` terbesar) karena entri boleh mundur tanggal.
- `advanceStatus` mengganti satu baris di daftar, tidak memuat ulang.
- `load` menangani galat: `state` menjadi `error` dan `errorMessage` berisi kalimat untuk pengguna.

## Layanan

### `WhatsAppService`

```dart
static String buildMessage(Service service);
static Uri buildUri(Service service);
static Future<bool> open(Service service);
```

- `buildMessage` memakai template di `docs/PRD.md` bagian 11.1 dan
  `formatRupiah` untuk biaya final.
- `buildUri` menormalisasi nomor lewat `normalizePhoneForWhatsApp`, lalu
  menyusun `Uri.https('wa.me', '/$nomor', {'text': pesan})`. Jangan menyusun
  URL dengan penggabungan string.
- `open` membuka WhatsApp lewat `url_launcher` dan mengembalikan `false` bila
  gagal, supaya layar menampilkan SnackBar berisi pesan dan tombol salin.

### `PhotoStorage`

```dart
PhotoStorage({ImagePicker? picker, Future<Directory> Function()? documentsDirectory, DateTime Function()? clock});
Future<PhotoPickResult> pick(ImageSource source);
Future<void> delete(String? path);
static bool fileExists(String? path);
```

- `pick` membuka kamera atau galeri lewat `image_picker`, menyalin file ke
  subfolder `photos` di dokumen aplikasi, dan mengembalikan path final.
- Hasil `cancelled` berarti pengguna membatalkan tanpa error. `denied` berarti
  izin kamera atau galeri ditolak. `failed` berarti file sumber hilang atau
  penyalinan gagal.
- `fileExists` dipakai detail untuk memilih foto asli atau aset perangkat.
- `delete` dipakai saat foto diganti atau dihapus; layar tidak menyimpan path
  cache sementara.

## Layar

| Layar | Konstruktor | Dibuka dari |
|---|---|---|
| `HomeScreen` | `const HomeScreen()` | Tab Beranda |
| `QueueListScreen` | `const QueueListScreen()` | Tab Antrean |
| `ServiceFormScreen` | `const ServiceFormScreen()` | Tombol "Servis baru" |
| `ServiceDetailScreen` | `ServiceDetailScreen(serviceId: int)` | Kartu di Beranda atau Antrean |
| `SyncScreen` | `const SyncScreen()` | Entry dari Pengaturan (menyusul) |

Detail selalu membawa `serviceId`, bukan objek `Service`, supaya data dibaca ulang setelah status berubah.

## Sinkronisasi

```dart
abstract class AuthService {
  bool get isConfigured;
  bool get isSignedIn;
  String? get email;
  Stream<void> get changes;
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

abstract class SyncRunner {
  Future<SyncResult> sync();
  Future<int> pendingCount();
}

class SyncService implements SyncRunner {
  SyncService({
    required ServiceDao local,
    required RemoteServiceSource remote,
    DateTime Function()? clock,
  });
}

class SyncResult {
  final int pushed;
  final int pulled;
  final int conflicts;
}

abstract class RemoteServiceSource {
  Future<List<RemoteServiceRecord>> fetchAll();
  Future<RemoteServiceRecord> push(Service service);
}
```

- `SyncService.sync` menarik semua baris remote lebih dulu, lalu mendorong baris
  `is_dirty = 1`. Konflik memakai `updated_at` terbaru menang.
- `ServiceDao.applyRemote` mengembalikan `ApplyRemoteOutcome` (`inserted`,
  `updated`, `remoteWon`, `localKept`, `skipped`). Kode antrean server mengalahkan
  kode sementara baris dirty; baris itu dinomori ulang.
- `ServiceDao.markSynced` menyimpan `queue_seq`/`queue_code` final dan
  mengubah `is_dirty` menjadi 0.
- `SupabaseAuthService` dan `SupabaseRemoteServiceSource` adalah implementasi
  produksi. `SupabaseRemoteServiceSource.push` memilih insert atau update
  berdasarkan `client_id` dan tidak pernah menulis `queue_seq`/`queue_code`
  saat update.
- `SyncProvider` menyatukan auth dan sinkronisasi untuk `SyncScreen`: fase
  `unconfigured`, `signedOut`, `ready`, `syncing`, `error`, jumlah baris
  menunggu, hasil terakhir, dan pesan galat berbahasa Indonesia. Callback
  `onSynced` dipakai `main.dart` untuk memuat ulang `ServiceProvider` setelah
  sinkron berhasil.
- `SupabaseBootstrap` tetap menjadi satu-satunya pembaca `SUPABASE_URL` dan key
  dari `--dart-define`; tidak ada kredensial di kode.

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
