import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/supabase_bootstrap.dart';
import 'data/app_database.dart';
import 'data/sqflite_service_repository.dart';
import 'providers/service_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await SupabaseBootstrap.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) =>
          ServiceProvider(SqfliteServiceRepository(AppDatabase()))..load(),
      child: const AntreanServisApp(),
    ),
  );
}
