import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/local/database/app_database.dart';

final ingredientsListProvider =
    StreamProvider.autoDispose<List<Ingredient>>((ref) {
  return ref.watch(ingredientRepositoryProvider).watchAll();
});
