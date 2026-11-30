import '../../models/service.dart';
import 'remote_service_record.dart';

/// Akses ke tabel `services` di Supabase. Dipisah dari [SyncService] supaya
/// sinkronisasi bisa diuji tanpa jaringan.
abstract class RemoteServiceSource {
  /// Semua baris remote yang terlihat oleh pengguna yang sedang login.
  Future<List<RemoteServiceRecord>> fetchAll();

  /// Mengirim satu servis lokal. Insert memakai kode antrean dari server;
  /// update tidak menyentuh `queue_seq`/`queue_code`.
  Future<RemoteServiceRecord> push(Service service);
}
