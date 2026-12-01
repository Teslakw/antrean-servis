import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../services/sync_service.dart';

enum SyncPhase { unconfigured, signedOut, ready, syncing, error }

/// Menyambungkan [AuthService] dan [SyncRunner] ke layar sinkronisasi.
class SyncProvider extends ChangeNotifier {
  SyncProvider({
    required AuthService auth,
    SyncRunner? runner,
    Future<void> Function()? onSynced,
  })  : _auth = auth,
        _runner = runner,
        _onSynced = onSynced {
    _email = auth.email;
    _phase = _phaseFromSession();
    _subscription = auth.changes.listen((_) {
      _email = _auth.email;
      _phase = _phaseFromSession();
      if (_phase == SyncPhase.ready) {
        unawaited(refreshPending());
      }
      notifyListeners();
    });
    if (_phase == SyncPhase.ready) {
      unawaited(refreshPending());
    }
  }

  final AuthService _auth;
  final SyncRunner? _runner;
  final Future<void> Function()? _onSynced;
  late final StreamSubscription<void> _subscription;

  SyncPhase _phase = SyncPhase.unconfigured;
  String? _email;
  String? _errorMessage;
  DateTime? _lastSyncedAt;
  int _pending = 0;
  SyncResult? _lastResult;

  SyncPhase get phase => _phase;
  String? get email => _email;
  String? get errorMessage => _errorMessage;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  int get pending => _pending;
  SyncResult? get lastResult => _lastResult;
  bool get isSyncing => _phase == SyncPhase.syncing;

  SyncPhase _phaseFromSession() {
    if (!_auth.isConfigured || _runner == null) {
      return SyncPhase.unconfigured;
    }
    return _auth.isSignedIn ? SyncPhase.ready : SyncPhase.signedOut;
  }

  Future<void> refreshPending() async {
    final runner = _runner;
    if (runner == null || !_auth.isSignedIn) return;
    try {
      _pending = await runner.pendingCount();
      notifyListeners();
    } catch (_) {
      // Jumlah antrean hanya informasi; jangan gagalkan layar.
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_phase == SyncPhase.unconfigured) {
      _errorMessage = 'Supabase belum dikonfigurasi.';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    _phase = SyncPhase.syncing;
    notifyListeners();
    try {
      await _auth.signIn(email: email, password: password);
      _email = _auth.email;
      _phase = _phaseFromSession();
      await refreshPending();
      return true;
    } on AuthException catch (error) {
      _errorMessage = _messageFor(error);
      _phase = SyncPhase.signedOut;
      return false;
    } catch (error) {
      _errorMessage = 'Gagal masuk: $error';
      _phase = SyncPhase.signedOut;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_phase == SyncPhase.unconfigured) {
      _errorMessage = 'Supabase belum dikonfigurasi.';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final signedIn = await _auth.signUp(
        name: name,
        email: email,
        password: password,
      );
      _email = _auth.email;
      _phase = _phaseFromSession();
      if (signedIn) await refreshPending();
      return signedIn;
    } on AuthException catch (error) {
      _errorMessage = _messageFor(error);
      _phase = SyncPhase.signedOut;
      return false;
    } catch (error) {
      _errorMessage = 'Gagal mendaftar: $error';
      _phase = SyncPhase.signedOut;
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> resetPassword(String email) async {
    _errorMessage = null;
    notifyListeners();
    try {
      await _auth.resetPassword(email);
      return true;
    } on AuthException catch (error) {
      _errorMessage = _messageFor(error);
      return false;
    } catch (error) {
      _errorMessage = 'Gagal mengirim reset password: $error';
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _email = null;
    _pending = 0;
    _lastResult = null;
    _lastSyncedAt = null;
    _errorMessage = null;
    _phase = _phaseFromSession();
    notifyListeners();
  }

  Future<void> syncNow() async {
    final runner = _runner;
    if (runner == null || _phase != SyncPhase.ready) return;
    _phase = SyncPhase.syncing;
    _errorMessage = null;
    notifyListeners();
    try {
      _lastResult = await runner.sync();
      _lastSyncedAt = DateTime.now();
      await _onSynced?.call();
      await refreshPending();
      _phase = SyncPhase.ready;
    } catch (error) {
      _errorMessage = 'Sinkronisasi gagal: $error';
      _phase = SyncPhase.error;
    } finally {
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _phase = _phaseFromSession();
    notifyListeners();
  }

  String _messageFor(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (message.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Hubungi pemilik akun.';
    }
    return error.message;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
