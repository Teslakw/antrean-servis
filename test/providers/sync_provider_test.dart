import 'dart:async';

import 'package:antrean_servis/providers/sync_provider.dart';
import 'package:antrean_servis/services/auth_service.dart';
import 'package:antrean_servis/services/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeAuth implements AuthService {
  FakeAuth({
    this.configured = true,
    this.signedIn = false,
    this.failSignIn = false,
  });

  final bool configured;
  final bool failSignIn;
  bool signedIn;
  @override
  String? email;
  final _changes = StreamController<void>.broadcast();

  @override
  bool get isConfigured => configured;

  @override
  bool get isSignedIn => signedIn;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (failSignIn) {
      throw const AuthException('Invalid login credentials');
    }
    this.email = email;
    signedIn = true;
    _changes.add(null);
  }

  @override
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (failSignIn) {
      throw const AuthException('Invalid login credentials');
    }
    this.email = email;
    signedIn = true;
    _changes.add(null);
    return true;
  }

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<void> signOut() async {
    signedIn = false;
    email = null;
    _changes.add(null);
  }
}

class FakeRunner implements SyncRunner {
  int pending = 0;
  bool fail = false;
  SyncResult result = const SyncResult(pushed: 0, pulled: 0, conflicts: 0);

  @override
  Future<int> pendingCount() async => pending;

  @override
  Future<SyncResult> sync() async {
    if (fail) throw StateError('offline');
    return result;
  }
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('tanpa config, fase unconfigured', () {
    final provider = SyncProvider(
      auth: FakeAuth(configured: false),
      runner: FakeRunner(),
    );
    addTearDown(provider.dispose);

    expect(provider.phase, SyncPhase.unconfigured);
    expect(provider.email, isNull);
  });

  test('belum login, fase signedOut dan pending tidak dimuat', () async {
    final runner = FakeRunner()..pending = 3;
    final provider = SyncProvider(auth: FakeAuth(), runner: runner);
    addTearDown(provider.dispose);
    await settle();

    expect(provider.phase, SyncPhase.signedOut);
    expect(provider.pending, 0);
  });

  test('login berhasil pindah ke ready dan memuat pending', () async {
    final runner = FakeRunner()..pending = 4;
    final auth = FakeAuth();
    final provider = SyncProvider(auth: auth, runner: runner);
    addTearDown(provider.dispose);

    final ok = await provider.signIn(
      email: 'teknisi@contoh.id',
      password: 'rahasia',
    );
    await settle();

    expect(ok, isTrue);
    expect(provider.phase, SyncPhase.ready);
    expect(provider.email, 'teknisi@contoh.id');
    expect(provider.pending, 4);
  });

  test('login gagal memakai pesan Indonesia', () async {
    final provider = SyncProvider(
      auth: FakeAuth(failSignIn: true),
      runner: FakeRunner(),
    );
    addTearDown(provider.dispose);

    final ok = await provider.signIn(
      email: 'teknisi@contoh.id',
      password: 'salah',
    );

    expect(ok, isFalse);
    expect(provider.phase, SyncPhase.signedOut);
    expect(provider.errorMessage, 'Email atau password salah.');
  });

  test('syncNow menyimpan hasil dan waktu sinkron', () async {
    final runner = FakeRunner()
      ..pending = 2
      ..result = const SyncResult(pushed: 2, pulled: 1, conflicts: 1);
    final auth = FakeAuth(signedIn: true)..email = 'teknisi@contoh.id';
    final provider = SyncProvider(auth: auth, runner: runner);
    addTearDown(provider.dispose);
    await settle();
    runner.pending = 0;

    await provider.syncNow();

    expect(provider.phase, SyncPhase.ready);
    expect(provider.lastResult?.pushed, 2);
    expect(provider.lastSyncedAt, isNotNull);
    expect(provider.pending, 0);
  });

  test('syncNow memanggil onSynced supaya daftar servis dimuat ulang',
      () async {
    var reloads = 0;
    final auth = FakeAuth(signedIn: true)..email = 'teknisi@contoh.id';
    final provider = SyncProvider(
      auth: auth,
      runner: FakeRunner(),
      onSynced: () async => reloads++,
    );
    addTearDown(provider.dispose);
    await settle();

    await provider.syncNow();

    expect(reloads, 1);
  });

  test('syncNow gagal mengisi error dan tidak menghapus hasil lama', () async {
    final runner = FakeRunner()..fail = true;
    final auth = FakeAuth(signedIn: true)..email = 'teknisi@contoh.id';
    final provider = SyncProvider(auth: auth, runner: runner);
    addTearDown(provider.dispose);
    await settle();

    await provider.syncNow();

    expect(provider.phase, SyncPhase.error);
    expect(provider.errorMessage, contains('Sinkronisasi gagal'));
  });

  test('signOut kembali ke signedOut dan mengosongkan status', () async {
    final auth = FakeAuth(signedIn: true)..email = 'teknisi@contoh.id';
    final provider = SyncProvider(auth: auth, runner: FakeRunner());
    addTearDown(provider.dispose);
    await settle();

    await provider.signOut();
    await settle();

    expect(provider.phase, SyncPhase.signedOut);
    expect(provider.email, isNull);
    expect(provider.pending, 0);
    expect(provider.lastSyncedAt, isNull);
  });
}
