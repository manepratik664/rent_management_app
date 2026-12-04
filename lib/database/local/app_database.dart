import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:rent_management_app/database/local/db_schema.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

typedef DbMigration = Future<void> Function(Database db);

/// Manages the offline-first SQLite database, foreign keys, migrations, and sync queue.
class AppDatabase {
  AppDatabase({
    required this.factory,
    this.customPath,
  });

  static const int currentVersion = 1;
  static const String defaultDatabaseName = 'rent_management.db';
  static const Uuid _uuid = Uuid();

  final DatabaseFactory factory;
  final String? customPath;
  Database? _db;

  /// Sequential schema migrations for future versions (> 1).
  static final Map<int, DbMigration> migrations = <int, DbMigration>{
    // Example for future releases:
    // 2: (db) async { ... },
  };

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final String resolvedPath;
    if (customPath != null) {
      resolvedPath = customPath!;
    } else {
      final dbDir = await factory.getDatabasesPath();
      resolvedPath = p.join(dbDir, defaultDatabaseName);
    }

    return factory.openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: currentVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          final batch = db.batch();
          for (final sql in DbSchema.createTableStatements) {
            batch.execute(sql);
          }
          for (final indexSql in DbSchema.createIndexStatements) {
            batch.execute(indexSql);
          }
          await batch.commit(noResult: true);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          for (var target = oldVersion + 1; target <= newVersion; target++) {
            final step = migrations[target];
            if (step != null) {
              await step(db);
            }
          }
        },
      ),
    );
  }

  /// Appends an idempotent sync record inside an active database transaction.
  static Future<void> enqueueSync(
    Transaction txn, {
    required String ownerId,
    required String entityType,
    required String entityId,
    required String operation,
    required Map<String, Object?> payload,
  }) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final queueId = _uuid.v4();
    await txn.insert('sync_queue', <String, Object?>{
      'queue_id': queueId,
      'owner_id': ownerId,
      'entity_type': entityType,
      'entity_id': entityId,
      'operation': operation,
      'payload_json': jsonEncode(payload),
      'idempotency_key': '$entityType:$entityId:$operation:$queueId',
      'status': 'pending',
      'retry_count': 0,
      'last_error': null,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }
}
