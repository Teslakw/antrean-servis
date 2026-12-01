import 'dart:async';

import 'package:antrean_servis/providers/sync_provider.dart';
import 'package:antrean_servis/screens/sync_screen.dart';
import 'package:antrean_servis/services/auth_service.dart';
import 'package:antrean_servis/services/sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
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
  int pending = 3;
  SyncResult result = const SyncResult(pushed: 1, pulled: 2, conflicts: 0);

  @override
  Future<int> pendingCount() async => pending;

  @override
  Future<SyncResult> sync() async => result;
}

Widget wrap(SyncProvider provider) {
  return ChangeNotifierProvider.value(
    value: provider,
    child: const MaterialApp(home: SyncScreen()),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('tanpa config menampilkan petunjuk', (tester) async {
    final provider = SyncProvider(
      auth: FakeAuth(configured: false),
      runner: FakeRunner(),
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));

    expect(find.text('Sinkronisasi belum aktif'), findsOneWidget);
    expect(find.byKey(const Key('sync-email')), findsNothing);
  });

  testWidgets('belum login menampilkan form email dan password',
      (tester) async {
    final provider = SyncProvider(auth: FakeAuth(), runner: FakeRunner());
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));

    expect(find.byKey(const Key('sync-email')), findsOneWidget);
    expect(find.byKey(const Key('sync-password')), findsOneWidget);
    expect(find.byKey(const Key('sync-sign-in')), findsOneWidget);
  });

  testWidgets('email kosong ditolak sebelum memanggil auth', (tester) async {
    final auth = FakeAuth();
    final provider = SyncProvider(auth: auth, runner: FakeRunner());
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));
    await tester.tap(find.byKey(const Key('sync-sign-in')));
    await tester.pump();

    expect(find.text('Isi email yang benar.'), findsOneWidget);
    expect(auth.signedIn, isFalse);
  });

  testWidgets('login berhasil menampilkan status dan jumlah pending',
      (tester) async {
    final auth = FakeAuth();
    final provider = SyncProvider(auth: auth, runner: FakeRunner());
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));
    await tester.enterText(
      find.byKey(const Key('sync-email')),
      'teknisi@contoh.id',
    );
    await tester.enterText(find.byKey(const Key('sync-password')), 'rahasia');
    await tester.tap(find.byKey(const Key('sync-sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('teknisi@contoh.id'), findsOneWidget);
    expect(find.text('3 baris'), findsOneWidget);
    expect(find.byKey(const Key('sync-now')), findsOneWidget);
  });

  testWidgets('login gagal menampilkan pesan dari provider', (tester) async {
    final provider = SyncProvider(
      auth: FakeAuth(failSignIn: true),
      runner: FakeRunner(),
    );
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));
    await tester.enterText(
      find.byKey(const Key('sync-email')),
      'teknisi@contoh.id',
    );
    await tester.enterText(find.byKey(const Key('sync-password')), 'salah');
    await tester.tap(find.byKey(const Key('sync-sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('tombol sinkron memanggil runner dan menampilkan hasil',
      (tester) async {
    final auth = FakeAuth(signedIn: true)..email = 'teknisi@contoh.id';
    final runner = FakeRunner()..pending = 0;
    final provider = SyncProvider(auth: auth, runner: runner);
    addTearDown(provider.dispose);

    await tester.pumpWidget(wrap(provider));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sync-now')));
    await tester.pumpAndSettle();

    expect(find.text('1 dikirim, 2 diterima, 0 konflik'), findsOneWidget);
    expect(find.text('0 baris'), findsOneWidget);
  });
}
