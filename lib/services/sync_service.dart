import '../data/remote/remote_service_source.dart';
import '../data/service_dao.dart';

/// Ringkasan satu putaran sinkronisasi.
class SyncResult {
  const SyncResult({
    required this.pushed,
    required this.pulled,
    required this.conflicts,
  });

  /// Baris lokal yang berhasil didorong ke Supabase.
  final int pushed;

  /// Baris remote yang ditambahkan atau diperbarui di lokal.
  final int pulled;

  /// Baris yang berubah di dua perangkat; pemenangnya `updated_at` terbaru.
  final int conflicts;
}

/// Kontrak sempit supaya layar dan provider bisa memakai sinkronisasi tanpa
/// mengetahui SQLite maupun Supabase.
abstract class SyncRunner {
  Future<SyncResult> sync();
  Future<int> pendingCount();
}

/// Sinkronisasi local-first: tarik dulu, lalu dorong baris yang masih dirty.
///
/// Urutan ini disengaja. Tarikan memakai aturan `updated_at` terbaru menang,
/// sehingga baris lokal yang kalah tidak perlu didorong dan baris lokal yang
/// menang tetap dirty untuk didorong pada langkah kedua.
class SyncService implements SyncRunner {
  SyncService({
    required ServiceDao local,
    required RemoteServiceSource remote,
    DateTime Function()? clock,
  })  : _local = local,
        _remote = remote,
        _clock = clock ?? DateTime.now;

  final ServiceDao _local;
  final RemoteServiceSource _remote;
  final DateTime Function() _clock;

  @override
  Future<SyncResult> sync() async {
    final remoteRows = await _remote.fetchAll();
    var pulled = 0;
    var conflicts = 0;

    for (final remote in remoteRows) {
      final outcome = await _local.applyRemote(
        remote,
        syncedAt: _clock(),
      );
      switch (outcome) {
        case ApplyRemoteOutcome.inserted:
        case ApplyRemoteOutcome.updated:
          pulled++;
        case ApplyRemoteOutcome.remoteWon:
          pulled++;
          conflicts++;
        case ApplyRemoteOutcome.localKept:
          conflicts++;
        case ApplyRemoteOutcome.skipped:
          break;
      }
    }

    var pushed = 0;
    for (final service in await _local.findDirty()) {
      final remote = await _remote.push(service);
      await _local.markSynced(
        service.id,
        queueSeq: remote.queueSeq,
        queueCode: remote.queueCode,
        syncedAt: _clock(),
        remoteUpdatedAt: remote.updatedAt,
      );
      pushed++;
    }

    return SyncResult(pushed: pushed, pulled: pulled, conflicts: conflicts);
  }

  @override
  Future<int> pendingCount() async => (await _local.findDirty()).length;
}
