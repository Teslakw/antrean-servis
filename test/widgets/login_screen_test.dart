import 'package:antrean_servis/providers/sync_provider.dart';
import 'package:antrean_servis/screens/forgot_password_screen.dart';
import 'package:antrean_servis/screens/login_screen.dart';
import 'package:antrean_servis/screens/profile_screen.dart';
import 'package:antrean_servis/screens/register_screen.dart';
import 'package:antrean_servis/screens/verify_email_screen.dart';
import 'package:antrean_servis/services/auth_service.dart';
import 'package:antrean_servis/services/sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeRunner implements SyncRunner {
  @override
  Future<int> pendingCount() async => 0;

  @override
  Future<SyncResult> sync() async =>
      const SyncResult(pushed: 0, pulled: 0, conflicts: 0);
}

class _FakeAuth implements AuthService {
  _FakeAuth({
    this.signedIn = false,
    this.failSignIn = false,
  });

  final bool failSignIn;
  bool signedIn;
  bool signUpCalled = false;
  bool resetCalled = false;
  String? _email = 'akun@brave.test';

  @override
  Stream<void> get changes => const Stream<void>.empty();

  @override
  String? get email => signedIn ? _email : null;

  @override
  bool get isConfigured => true;

  @override
  bool get isSignedIn => signedIn;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    if (failSignIn) {
      throw const AuthException('Invalid login credentials');
    }
    _email = email;
    signedIn = true;
  }

  @override
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    signUpCalled = true;
    if (failSignIn) {
      throw const AuthException('Invalid login credentials');
    }
    _email = email;
    signedIn = true;
    return true;
  }

  @override
  Future<void> resetPassword(String email) async {
    resetCalled = true;
    if (failSignIn) {
      throw const AuthException('Unable to reset password');
    }
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
  }
}

Widget _app(SyncProvider sync, Widget home) {
  return ChangeNotifierProvider.value(
    value: sync,
    child: MaterialApp(home: home),
  );
}

void main() {
  testWidgets('login gagal menampilkan pesan Indonesia', (tester) async {
    final sync = SyncProvider(
      auth: _FakeAuth(failSignIn: true),
      runner: _FakeRunner(),
    );

    await tester.pumpWidget(_app(sync, const LoginScreen()));
    await tester.enterText(find.byType(TextFormField).at(0), 'akun@brave.test');
    await tester.enterText(find.byType(TextFormField).at(1), 'salah');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('opsi tamu tampil saat login dibuka dari onboarding',
      (tester) async {
    final sync = SyncProvider(
      auth: _FakeAuth(),
      runner: _FakeRunner(),
    );

    await tester.pumpWidget(
      _app(sync, const LoginScreen(showGuestOption: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lanjut sebagai tamu'), findsOneWidget);
  });

  testWidgets('logout kembali ke keadaan tamu', (tester) async {
    final auth = _FakeAuth(signedIn: true);
    final sync = SyncProvider(auth: auth, runner: _FakeRunner());

    await tester.pumpWidget(_app(sync, const ProfileScreen()));
    expect(find.text('akun@brave.test'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Tamu'), findsOneWidget);
    expect(auth.signedIn, isFalse);
  });

  testWidgets('daftar mengirim nama, email, dan persetujuan', (tester) async {
    final auth = _FakeAuth();
    final sync = SyncProvider(auth: auth, runner: _FakeRunner());

    await tester.pumpWidget(_app(sync, const RegisterScreen()));
    await tester.enterText(find.byType(TextFormField).at(0), 'Budi');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'budi@brave.test',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'rahasia');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(auth.signUpCalled, isTrue);
  });

  testWidgets('lupa password mengirim tautan reset', (tester) async {
    final auth = _FakeAuth();
    final sync = SyncProvider(auth: auth, runner: _FakeRunner());

    await tester.pumpWidget(_app(sync, const ForgotPasswordScreen()));
    await tester.enterText(
      find.byType(TextFormField).first,
      'akun@brave.test',
    );
    await tester.tap(find.text('Kirim tautan reset'));
    await tester.pumpAndSettle();

    expect(auth.resetCalled, isTrue);
  });

  testWidgets('layar verifikasi menyebut email dan tidak memakai kode palsu',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VerifyEmailScreen(email: 'budi@brave.test'),
      ),
    );

    expect(find.text('Cek email'), findsOneWidget);
    expect(find.textContaining('budi@brave.test'), findsOneWidget);
    expect(find.text('Verifikasi'), findsNothing);
  });
}
