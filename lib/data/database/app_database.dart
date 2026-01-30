import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../domain/entities/todo.dart' as domain;
import '../../core/constants/app_constants.dart';

part 'app_database.g.dart';

@DataClassName('TodoTableData')
class Todos extends Table {
  IntColumn get id => integer()();
  TextColumn get todo => text()();
  BoolColumn get completed => boolean()();
  IntColumn get userId => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Todos])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations here if needed
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, AppConstants.databaseName));
    return NativeDatabase(file);
  });
}

// Extension to convert Drift TodoTableData to domain Todo
extension TodoTableDataExtension on TodoTableData {
  domain.Todo toDomainEntity() {
    return domain.Todo(
      id: id,
      todo: todo,
      completed: completed,
      userId: userId,
    );
  }
}
