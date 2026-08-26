import 'package:drift/drift.dart';

import '../local/database/app_database.dart';

class IngredientRepository {
  IngredientRepository(this._db);
  final AppDatabase _db;

  Stream<List<Ingredient>> watchAll() {
    return (_db.select(_db.ingredients)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  Future<int> add({
    required String name,
    required String unit,
    required double pricePerUnit,
    double stockQty = 0,
    String category = '',
  }) {
    return _db.into(_db.ingredients).insert(
          IngredientsCompanion.insert(
            name: name,
            unit: unit,
            pricePerUnit: pricePerUnit,
            stockQty: Value(stockQty),
            category: Value(category),
          ),
        );
  }

  Future<void> update(Ingredient ingredient) {
    return _db
        .update(_db.ingredients)
        .replace(ingredient.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> delete(int id) {
    return (_db.delete(_db.ingredients)..where((t) => t.id.equals(id))).go();
  }
}
