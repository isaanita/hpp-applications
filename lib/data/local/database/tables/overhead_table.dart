import 'package:drift/drift.dart';
import 'bahan_baku_table.dart';

class Overhead extends Table {
  TextColumn get id => text()
      .withLength(min: 36, max: 36)
      .customConstraint('PRIMARY KEY NOT NULL')
      .clientDefault(() => uuid.v4())();
  TextColumn get jenisBiaya => text()();
  RealColumn get nominal => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
