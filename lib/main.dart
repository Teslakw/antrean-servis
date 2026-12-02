import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/sqflite_service_repository.dart';
import 'providers/service_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final provider = ServiceProvider(SqfliteServiceRepository(AppDatabase()));
  unawaited(provider.load());

  runApp(
    ChangeNotifierProvider.value(
      value: provider,
      child: const AntreanServisApp(),
    ),
  );
}
