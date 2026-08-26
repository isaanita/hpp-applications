import 'package:flutter_test/flutter_test.dart';
import 'package:hpp_applications/data/local/database/app_database.dart';
import 'package:hpp_applications/data/repositories/ingredient_repository.dart';

void main() {
  // Setiap test group ini pakai database in-memory (RAM) yang dihapus setelah
  // setiap test selesai — jadi tiap test berdiri sendiri, tidak saling pengaruhi.
  late AppDatabase db;
  late IngredientRepository repo;

  setUp(() {
    // AppDatabase.forTesting() = database in-memory, tanpa enkripsi,
    // tanpa file — cocok untuk unit test karena cepat dan terisolasi.
    db = AppDatabase.forTesting();
    repo = IngredientRepository(db);
  });

  tearDown(() async {
    // Tutup koneksi DB setelah tiap test agar tidak ada resource leak
    await db.close();
  });

  group('IngredientRepository', () {
    // ─────────────────────────────────────────────
    // add()
    // ─────────────────────────────────────────────
    group('add()', () {
      test('mengembalikan ID baru yang lebih besar dari 0', () async {
        final id = await repo.add(
          name: 'Tepung terigu',
          unit: 'g',
          pricePerUnit: 12000,
        );

        // ID auto-increment dimulai dari 1
        expect(id, greaterThan(0));
      });

      test('bahan yang ditambah muncul di watchAll()', () async {
        await repo.add(name: 'Gula pasir', unit: 'g', pricePerUnit: 14000);

        // .first = ambil satu emit pertama dari stream, lalu selesai
        final list = await repo.watchAll().first;

        expect(list, hasLength(1));
        expect(list.first.name, equals('Gula pasir'));
        expect(list.first.unit, equals('g'));
        expect(list.first.pricePerUnit, equals(14000));
      });

      test('bahan dengan category tersimpan dengan benar', () async {
        await repo.add(
          name: 'Mentega',
          unit: 'g',
          pricePerUnit: 30000,
          category: 'Lemak',
        );

        final list = await repo.watchAll().first;
        expect(list.first.category, equals('Lemak'));
      });

      test('stockQty default ke 0 jika tidak diisi', () async {
        await repo.add(name: 'Garam', unit: 'g', pricePerUnit: 2000);

        final list = await repo.watchAll().first;
        expect(list.first.stockQty, equals(0));
      });
    });

    // ─────────────────────────────────────────────
    // watchAll()
    // ─────────────────────────────────────────────
    group('watchAll()', () {
      test('mengembalikan list kosong saat belum ada bahan', () async {
        final list = await repo.watchAll().first;
        expect(list, isEmpty);
      });

      test('hasil diurutkan A-Z berdasarkan nama', () async {
        // Tambah dalam urutan acak
        await repo.add(name: 'Vanili', unit: 'pcs', pricePerUnit: 1000);
        await repo.add(name: 'Baking powder', unit: 'g', pricePerUnit: 5000);
        await repo.add(name: 'Air', unit: 'ml', pricePerUnit: 0);

        final list = await repo.watchAll().first;

        // Harusnya keluar urut: Air, Baking powder, Vanili
        expect(list.map((i) => i.name).toList(), [
          'Air',
          'Baking powder',
          'Vanili',
        ]);
      });

      test('stream emit ulang saat ada bahan baru ditambahkan', () async {
        // Gunakan stream sebagai async generator untuk menangkap emit
        final emittedValues = <int>[];
        final subscription = repo.watchAll().listen(
          (list) => emittedValues.add(list.length),
        );

        // Emit pertama: kosong (0)
        await Future<void>.delayed(Duration.zero);
        expect(emittedValues, [0]);

        // Tambah bahan → harusnya ada emit kedua
        await repo.add(name: 'Cokelat bubuk', unit: 'g', pricePerUnit: 80000);
        await Future<void>.delayed(Duration.zero);
        expect(emittedValues, [0, 1]);

        await subscription.cancel();
      });
    });

    // ─────────────────────────────────────────────
    // update()
    // ─────────────────────────────────────────────
    group('update()', () {
      test('mengubah data bahan yang sudah ada', () async {
        await repo.add(
          name: 'Tepung beras',
          unit: 'g',
          pricePerUnit: 10000,
        );

        // Ambil bahan yang baru ditambahkan
        final original = (await repo.watchAll().first).first;

        // Update harga
        await repo.update(original.copyWith(pricePerUnit: 15000));

        final updated = (await repo.watchAll().first).first;
        expect(updated.pricePerUnit, equals(15000));
        // Nama tidak berubah
        expect(updated.name, equals('Tepung beras'));
      });
    });

    // ─────────────────────────────────────────────
    // delete()
    // ─────────────────────────────────────────────
    group('delete()', () {
      test('bahan yang dihapus tidak lagi muncul di watchAll()', () async {
        final id = await repo.add(
          name: 'Susu cair',
          unit: 'ml',
          pricePerUnit: 18000,
        );

        await repo.delete(id);

        final list = await repo.watchAll().first;
        expect(list, isEmpty);
      });

      test('hanya bahan dengan ID yang dituju yang terhapus', () async {
        final id1 =
            await repo.add(name: 'Telur', unit: 'pcs', pricePerUnit: 2500);
        await repo.add(name: 'Minyak goreng', unit: 'ml', pricePerUnit: 20000);

        // Hapus hanya id1
        await repo.delete(id1);

        final list = await repo.watchAll().first;
        expect(list, hasLength(1));
        expect(list.first.name, equals('Minyak goreng'));
      });

      test('delete ID yang tidak ada tidak melempar exception', () async {
        // Harusnya selesai tanpa error (0 baris terpengaruh, bukan crash)
        await expectLater(repo.delete(9999), completes);
      });
    });
  });
}
