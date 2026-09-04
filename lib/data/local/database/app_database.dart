import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'tables/ingredients_table.dart';
import 'tables/bahan_baku_table.dart';
import 'tables/overhead_table.dart';
import 'tables/tenaga_kerja_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Ingredients, BahanBaku, Overhead, TenagaKerja])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.connection);

  /// Opens (creating if needed) the encrypted on-device database.
  ///
  /// [rawKeyLiteral] must come from [SecureKeyProvider] — a SQLCipher raw
  /// key literal (`x'…'`), never a hardcoded string. `PRAGMA key` must be
  /// the first statement executed on the raw connection, before drift runs
  /// anything else on it.
  factory AppDatabase.open(String rawKeyLiteral) {
    return AppDatabase(
      LazyDatabase(() async {
        final dir = await getApplicationDocumentsDirectory();
        final file = File(p.join(dir.path, 'hpp_applications.sqlite'));
        final raw = sqlite3.open(file.path);
        raw.execute('PRAGMA key = "$rawKeyLiteral";');
        return NativeDatabase.opened(raw);
      }),
    );
  }

  /// Non-persistent, unencrypted database for tests — encryption itself is
  /// a platform/native-library concern, not business logic, so tests don't
  /// need to exercise it.
  factory AppDatabase.forTesting() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (m) => m.createAll());
}
