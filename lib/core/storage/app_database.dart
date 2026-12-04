import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Persistent SQLite table for saved REST API collections & request presets.
class SavedApiRequests extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get collectionName => text().withDefault(const Constant('Default'))();
  TextColumn get method => text()();
  TextColumn get url => text()();
  TextColumn get queryParamsJson => text().withDefault(const Constant('{}'))();
  TextColumn get headersJson => text().withDefault(const Constant('{}'))();
  TextColumn get authType => text().withDefault(const Constant('none'))();
  TextColumn get secretKeyRef => text().nullable()();
  TextColumn get bodyType => text().withDefault(const Constant('none'))();
  TextColumn get bodyContent => text().nullable()();
  TextColumn get formFieldsJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Persistent SQLite table for LAN scan, port scan, and SSL/DNS inspection logs.
class DiagnosticHistoryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get module => text()();
  TextColumn get target => text()();
  TextColumn get summary => text()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local SQLite database powered by Drift.
@DriftDatabase(tables: [SavedApiRequests, DiagnosticHistoryEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'pocketnet_db');
  }
}
