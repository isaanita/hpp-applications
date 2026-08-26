# HPP Kuliner

Aplikasi Flutter offline-first untuk menghitung **HPP (Harga Pokok Penjualan)**
produk makanan/minuman: kelola bahan baku, resep, biaya operasional, dan dapat
rekomendasi harga jual per produk. Semua data tersimpan **lokal di HP**
(tidak ada server/cloud) di database SQLite terenkripsi.

## Architecture

Pragmatic layered architecture — not full Clean Architecture with a model per
layer, since that's overkill for an app this size. Just enough separation
that business logic and the database are independently testable.

```
lib/
  domain/                 Pure Dart, zero Flutter/DB imports
    units.dart               unit conversion (g/kg, ml/l, pcs)
    hpp_calculator.dart       the actual HPP formula, unit-tested standalone

  data/
    local/database/
      tables/                 Drift table definitions
      app_database.dart       Drift database, SQLCipher connection setup
    local/secure_key_provider.dart   generates/stores the DB encryption key
    repositories/            DB-facing API used by providers; return Streams
                              for reactive UI, compose domain logic

  core/
    providers.dart           Riverpod providers wiring DB -> repositories
    currency.dart             Rupiah formatting

  features/<name>/
    <name>_providers.dart     Riverpod StreamProviders/FutureProviders
    <name>_screen.dart        UI (ConsumerWidget)

  routing/app_router.dart     go_router: bottom-nav shell + pushed routes
  app.dart, main.dart
```

**Data flow**: UI widgets watch Riverpod `StreamProvider`s → repositories →
Drift `.watch()` queries → SQLite. Any DB write shows up in the UI
automatically, no manual refresh logic.

**Domain model**:
- `Ingredients` (bahan baku) — priced per unit (e.g. Rp/kg).
- `Products` (produk/menu) — batch yield, packaging/labor cost, margin %.
- `ProductIngredients` — recipe lines (many-to-many, product ↔ ingredient),
  with its own unit that's converted to the ingredient's pricing unit.
- `OperationalCosts` (biaya operasional) — rent, electricity, etc., each with
  an estimated monthly batch volume used to allocate a per-batch overhead
  share (summed across all costs and applied flat to every product — see
  "Known simplifications" below).
- `HppCalculator` (domain/hpp_calculator.dart): `hppPerUnit = (ingredient
  cost + packaging + labor + overhead) / yieldQty`, and
  `sellingPrice = hppPerUnit / (1 - marginPercent)`.

## Storage: Drift + SQLCipher (not raw sqflite)

- **Drift** generates type-safe tables/queries and reactive `Stream`s from
  the table definitions in `lib/data/local/database/tables/`, instead of
  hand-written SQL strings — this matters once you have joins across
  ingredients/recipes/costs like this app does.
- **Encryption**: `pubspec.yaml` has a `hooks.user_defines.sqlite3.source:
  sqlcipher` entry — as of `sqlite3` v3.x / `drift` 2.32+, encryption is
  provisioned through Dart's native build-hooks system rather than the old
  `sqlcipher_flutter_libs` plugin (now a no-op stub — don't add it back).
  `AppDatabase.open()` opens the raw `sqlite3` connection and immediately
  runs `PRAGMA key = "x'<hex>'"` before handing it to Drift.
- **Key management**: the 256-bit encryption key is generated once with
  `Random.secure()` and stored via `flutter_secure_storage`, which is backed
  by the Android Keystore / iOS Keychain — never hardcoded, never in
  SharedPreferences/plist.
- Tests use `AppDatabase.forTesting()` — an in-memory, unencrypted DB, since
  encryption is a native-library concern, not something business-logic tests
  need to exercise.

## State management: Riverpod

Plain `flutter_riverpod` (no code generation) — `Provider` for
repositories/services, `StreamProvider`/`StreamProvider.family` for
DB-backed lists that need to stay live, `FutureProvider.family` for the HPP
calculation. Chosen over Bloc for less boilerplate at this scale.

## Platform scope

Targets **Android/iOS** (matches "handphone"). The project was scaffolded
for all Flutter platforms, but web/desktop aren't wired up here — web in
particular would need a different `sqlite3` backend (WASM + OPFS/IndexedDB)
and a different encryption story, so it's left out rather than half-built.

## Known simplifications / roadmap

- **Overhead allocation** is a flat per-batch amount applied identically to
  every product (sum of each operational cost's `amountPerMonth /
  estimatedBatchesPerMonth`). A more accurate model would allocate by each
  product's share of total production volume or revenue — left as a
  roadmap item since it needs real usage data to design well.
- **No price history** — `Ingredients.pricePerUnit` is the current price
  only, so HPP is always computed against today's prices. Adding a
  `IngredientPriceHistory` table would let you snapshot HPP as of a sale
  date.
- **No Sales/Purchases tracking or reports yet** — the app calculates HPP
  and suggested price, but doesn't yet log actual sales or ingredient
  purchases (which would also drive `stockQty`). Natural next feature slice,
  same layering: a table + repository + feature folder.
- **No backup/export.** Since data is local-only with no cloud sync, losing
  the phone means losing the data. Worth adding a "export to file"/"import"
  flow (e.g. JSON dump) before relying on this for a real business.

## Getting started

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerate Drift code after editing tables/
flutter test
flutter run
```
