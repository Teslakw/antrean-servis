import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/service_repository.dart';
import 'providers/service_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  runApp(
    ChangeNotifierProvider(
      create: (_) => ServiceProvider(InMemoryServiceRepository.seeded())
        ..load(),
      child: const AntreanServisApp(),
    ),
  );
}
