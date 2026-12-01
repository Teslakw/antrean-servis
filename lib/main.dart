import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'app.dart';
import 'core/settings_store.dart';
import 'core/supabase_bootstrap.dart';
import 'data/app_database.dart';
import 'data/remote/supabase_remote_service_source.dart';
import 'data/service_dao.dart';
import 'data/sqflite_service_repository.dart';
import 'providers/service_provider.dart';
import 'providers/sync_provider.dart';
import 'services/auth_service.dart';
import 'services/notification_sound.dart';
import 'services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await SupabaseBootstrap.initialize();

  final database = AppDatabase();
  final provider = ServiceProvider(
    SqfliteServiceRepository(database),
    resetData: () async {
      await database.close();
      await deleteDatabase(
        p.join(await getDatabasesPath(), 'antrean_servis.db'),
      );
    },
  );
  provider.addListener(() {
    NotificationSoundController.instance.sync(
      provider.allServices,
      isReady: provider.state == LoadState.ready,
    );
  });
  unawaited(provider.load());

  final authService = SupabaseAuthService();
  final remoteSource = createSupabaseRemoteSource();
  final syncProvider = SyncProvider(
    auth: authService,
    runner: remoteSource == null
        ? null
        : SyncService(local: ServiceDao(database), remote: remoteSource),
    onSynced: provider.load,
  );
  if (syncProvider.phase == SyncPhase.ready) {
    unawaited(syncProvider.syncNow());
  }

  final settings = SettingsController(SettingsStore());
  try {
    await settings.load();
  } catch (_) {
    // Preferensi gagal dimuat: pakai nilai default, aplikasi tetap jalan.
  }

  var onboardingCompleted = false;
  try {
    onboardingCompleted = await OnboardingStore().isCompleted();
  } catch (_) {
    // Preferensi gagal dibaca: tampilkan onboarding sekali.
  }
  NotificationSoundController.instance.configure(
    soundEnabled: settings.soundEnabled,
    hapticsEnabled: settings.hapticsEnabled,
  );
  settings.addListener(() {
    NotificationSoundController.instance.configure(
      soundEnabled: settings.soundEnabled,
      hapticsEnabled: settings.hapticsEnabled,
    );
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: provider),
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: syncProvider),
      ],
      child: AntreanServisApp(onboardingCompleted: onboardingCompleted),
    ),
  );
}
