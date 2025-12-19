import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/database_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Books,
    Categories,
    PaymentModes,
    Contacts,
    Transactions,
    Attachments,
    RecurringTransactions,
    Budgets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations here in future versions
        // Example:
        // if (from < 2) {
        //   await m.addColumn(books, books.newColumn);
        // }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'cashbook', native: const DriftNativeOptions());
  }
}

// extension Migrations on GeneratedDatabase {
//   // Extracting the `stepByStep` call into a static field or method ensures that you're not
//   // accidentally referring to the current database schema (via a getter on the database class).
//   // This ensures that each step brings the database into the correct snapshot.
//   OnUpgrade get _schemaUpgrade => stepByStep(
//     from1To2: (m, schema) async {
//       await m.createTable(schema.groups);
//     },
//   );
// }
