import 'package:antrean_servis/app.dart';
import 'package:antrean_servis/core/settings_store.dart';
import 'package:antrean_servis/data/service_repository.dart';
import 'package:antrean_servis/providers/service_provider.dart';
import 'package:antrean_servis/providers/sync_provider.dart';
import 'package:antrean_servis/screens/settings_screen.dart';
import 'package:antrean_servis/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GuestAuth implements AuthService {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  String? get email => null;

  @override
  bool get isConfigured => false;

  @override
  bool get isSignedIn => false;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async =>
      false;

  @override
  Future<void> resetPassword(String email) async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<(ServiceProvider, SettingsController)> buildState({
    Future<void> Function()? resetData,
  }) async {
    final provider = ServiceProvider(
      InMemoryServiceRepository.seeded(),
      resetData: resetData,
    );
    await provider.load();
    final settings = SettingsController(SettingsStore());
    await settings.load();
    return (provider, settings);
  }

  Widget appWith({
    required ServiceProvider provider,
    required SettingsController settings,
    required Widget home,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => SyncProvider(auth: _GuestAuth()),
        ),
      ],
      child: MaterialApp(home: home),
    );
  }

  testWidgets('pengaturan mengubah toggle dan reset setelah dua konfirmasi',
      (tester) async {
    var resetCalled = false;
    final (provider, settings) = await buildState(
      resetData: () async {
        resetCalled = true;
      },
    );

    await tester.pumpWidget(
      appWith(
        provider: provider,
        settings: settings,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(settings.soundEnabled, isTrue);
    await tester.tap(find.text('Suara notifikasi'));
    await tester.pumpAndSettle();
    expect(settings.soundEnabled, isFalse);

    await tester.tap(find.text('Reset data lokal'));
    await tester.pumpAndSettle();
    expect(find.text('Reset data lokal?'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus semua data?'), findsOneWidget);
    expect(resetCalled, isFalse);

    await tester.tap(find.text('Hapus semua'));
    await tester.pumpAndSettle();
    expect(resetCalled, isTrue);
    expect(provider.items, isEmpty);
    expect(find.text('Data lokal berhasil dihapus.'), findsOneWidget);
  });

  testWidgets('gear membuka Pengaturan dan nav Profil membuka Profil',
      (tester) async {
    final (provider, settings) = await buildState();

    await tester.pumpWidget(
      appWith(
        provider: provider,
        settings: settings,
        home: const RootShell(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Tamu'), findsOneWidget);
  });

  testWidgets('reset batal di konfirmasi pertama tidak menghapus data',
      (tester) async {
    var resetCalled = false;
    final (provider, settings) = await buildState(
      resetData: () async {
        resetCalled = true;
      },
    );

    await tester.pumpWidget(
      appWith(
        provider: provider,
        settings: settings,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reset data lokal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(resetCalled, isFalse);
    expect(provider.items, isNotEmpty);
  });
}
