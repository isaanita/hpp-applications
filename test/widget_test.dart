import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hpp_applications/app.dart';
import 'package:hpp_applications/core/providers.dart';
import 'package:hpp_applications/data/local/database/app_database.dart';

void main() {
  testWidgets('app boots to the Bahan Baku screen on an empty database',
      (WidgetTester tester) async {
    final db = AppDatabase.forTesting();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const HppApp(),
      ),
    );
    await tester.pumpAndSettle();

    // AppBar seharusnya bertuliskan 'Bahan Baku'
    expect(find.text('Bahan Baku'), findsOneWidget);

    // Karena DB kosong, harusnya tampil pesan empty state
    expect(
      find.text('Belum ada bahan baku. Tambahkan lewat tombol +'),
      findsOneWidget,
    );

    // FAB dengan icon + harusnya ada
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Unmount agar Drift timer tidak menyebabkan "pending timers" error
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}

