import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/local/database/app_database.dart';
import 'data/local/secure_key_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final rawKeyLiteral = await SecureKeyProvider().getOrCreateRawKeyLiteral();
  final database = AppDatabase.open(rawKeyLiteral);

  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: const HppApp(),
    ),
  );
}
