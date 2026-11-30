import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase_bootstrap.dart';
import '../../models/service.dart';
import 'remote_service_record.dart';
import 'remote_service_source.dart';

/// [RemoteServiceSource] di atas tabel `services` Supabase.
class SupabaseRemoteServiceSource implements RemoteServiceSource {
  SupabaseRemoteServiceSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<RemoteServiceRecord>> fetchAll() async {
    final rows = await _client.from('services').select();
    return rows
        .cast<Map<String, dynamic>>()
        .map(RemoteServiceRecord.fromMap)
        .toList();
  }

  @override
  Future<RemoteServiceRecord> push(Service service) async {
    final clientId = service.remoteId;
    if (clientId == null) {
      throw StateError('Servis belum punya remoteId.');
    }

    final existing = await _client
        .from('services')
        .select('id')
        .eq('client_id', clientId)
        .maybeSingle();

    if (existing == null) {
      // queue_code lokal hanya pengisi NOT NULL; trigger server menimpanya
      // dengan kode final dari queue_seq.
      final row = await _client
          .from('services')
          .insert({
            ..._payload(service),
            'queue_code': service.queueCode,
          })
          .select()
          .single();
      return RemoteServiceRecord.fromMap(row);
    }

    // Update tidak mengirim queue_seq/queue_code supaya kode final server
    // tidak tertimpa kode sementara perangkat.
    final row = await _client
        .from('services')
        .update(_payload(service))
        .eq('client_id', clientId)
        .select()
        .single();
    return RemoteServiceRecord.fromMap(row);
  }

  Map<String, dynamic> _payload(Service service) {
    return {
      'client_id': service.remoteId,
      'customer_name': service.customerName,
      'phone': service.phone,
      'device_type': service.deviceType.name,
      'brand': service.brand,
      'complaint': service.complaint,
      'note': service.note,
      'estimated_cost': service.estimatedCost,
      'final_cost': service.finalCost,
      'photo_path': service.photoPath,
      'status': service.status.name,
      'date_in': service.dateIn.toUtc().toIso8601String(),
      'date_done': service.dateDone?.toUtc().toIso8601String(),
      'date_taken': service.dateTaken?.toUtc().toIso8601String(),
      'created_at': service.createdAt.toUtc().toIso8601String(),
    };
  }
}

/// Membuat sumber remote dari sesi Supabase yang sudah diinisialisasi.
SupabaseRemoteServiceSource? createSupabaseRemoteSource() {
  if (!SupabaseBootstrap.isConfigured) return null;
  try {
    return SupabaseRemoteServiceSource(Supabase.instance.client);
  } catch (_) {
    // Inisialisasi Supabase gagal saat start; aplikasi tetap jalan lokal.
    return null;
  }
}
