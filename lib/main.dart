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
import 'data/sqflite_service_repository.dart';
import 'providers/service_provider.dart';
import 'services/notification_sound.dart';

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

  final settings = SettingsController(SettingsStore());
  try {
    await settings.load();
  } catch (_) {
    // Preferensi gagal dimuat: pakai nilai default, aplikasi tetap jalan.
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
      ],
      child: const AntreanServisApp(),
    ),
  );
}
