import 'package:drift/drift.dart';
import 'bahan_baku_table.dart';



class TenagaKerja extends Table {
  TextColumn get id => text()
      .withLength(min: 36, max: 36)
      .customConstraint('PRIMARY KEY NOT NULL')
      .clientDefault(() => uuid.v4())();
  TextColumn get namaProses => text()();
  RealColumn get upah => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
