import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/database/app_database.dart';
import '../data/repositories/ingredient_repository.dart';

/// Overridden in `main.dart` with a database opened using the key from
/// `SecureKeyProvider`. Defaults to throwing so a missing override fails
/// immediately at app start instead of silently reading/writing nothing.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError('appDatabaseProvider must be overridden in main()');
});

final ingredientRepositoryProvider = Provider<IngredientRepository>(
  (ref) => IngredientRepository(ref.watch(appDatabaseProvider)),
);

