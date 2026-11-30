import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_bootstrap.dart';

/// Login aplikasi. Hanya email dan password; akun dibuat lewat dashboard
/// Supabase, bukan dari aplikasi.
abstract class AuthService {
  bool get isConfigured;
  bool get isSignedIn;
  String? get email;

  /// Berbunyi setiap sesi berubah (login, logout, token diperbarui).
  Stream<void> get changes;

  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  SupabaseClient get _client => Supabase.instance.client;

  @override
  bool get isConfigured => SupabaseBootstrap.isConfigured;

  @override
  bool get isSignedIn => isConfigured && _client.auth.currentUser != null;

  @override
  String? get email => isConfigured ? _client.auth.currentUser?.email : null;

  @override
  Stream<void> get changes {
    if (!isConfigured) return const Stream.empty();
    return _client.auth.onAuthStateChange.map((_) {});
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (!isConfigured) {
      throw StateError('Supabase belum dikonfigurasi.');
    }
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  @override
  Future<void> signOut() async {
    if (!isConfigured) return;
    await _client.auth.signOut();
  }
}
