import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class BahanBaku extends Table {
  TextColumn get id => text()
      .withLength(min: 36, max: 36)
      .customConstraint('PRIMARY KEY NOT NULL')
      .clientDefault(() => uuid.v4())();
  TextColumn get namaBahan => text()();
  TextColumn get satuanBeli => text().withDefault(const Constant(''))();
  RealColumn get hargaBeli => real().withDefault(const Constant(0))();
  TextColumn get satuanPakai => text().withDefault(const Constant(''))();
  RealColumn get rasioKonversi => real().withDefault(const Constant(0))();
  RealColumn get hargaSatuanPakai => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
