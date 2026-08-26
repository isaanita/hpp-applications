import 'package:drift/drift.dart';

/// Raw materials (bahan baku). Priced per [unit] — that unit is the
/// conversion target whenever a recipe line uses a different but
/// compatible unit (see `domain/units.dart`).
class Ingredients extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  TextColumn get unit => text()();
  RealColumn get pricePerUnit => real()();
  RealColumn get stockQty => real().withDefault(const Constant(0))();
  TextColumn get category => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt =>
      dateTime().withDefault(currentDateAndTime)();
}
