import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/sync_queue_item.dart';

/// Abstraction for pushing an idempotent queue record to an optional cloud backend.
abstract class SyncBackend {
  bool get isConfigured;
  Future<void> pushQueueItem(SyncQueueItem item);
}

/// Offline-only no-op backend used when Firebase is not configured.
class UnconfiguredSyncBackend implements SyncBackend {
  const UnconfiguredSyncBackend();

  @override
  bool get isConfigured => false;

  @override
  Future<void> pushQueueItem(SyncQueueItem item) async {
    // Intentionally a no-op; items remain queued safely in SQLite.
  }
}

class SyncStats {
  const SyncStats({
    required this.pendingCount,
    required this.failedCount,
    required this.syncedCount,
    required this.isCloudConfigured,
  });

  final int pendingCount;
  final int failedCount;
  final int syncedCount;
  final bool isCloudConfigured;
}

class SyncRunResult {
  const SyncRunResult({
    required this.pushedCount,
    required this.failedCount,
    required this.skippedBecauseUnconfigured,
  });

  final int pushedCount;
  final int failedCount;
  final bool skippedBecauseUnconfigured;
}

/// Pure-Dart idempotent sync queue processor supporting offline-first writes & retries.
class SyncService {
  SyncService({
    required this.database,
    required this.backend,
    this.maxRetries = 5,
  });

  final AppDatabase database;
  final SyncBackend backend;
  final int maxRetries;

  Future<SyncStats> getStats({required String ownerId}) async {
    final db = await database.database;
    final rows = await db.rawQuery('''
      SELECT status, COUNT(*) AS cnt
      FROM sync_queue
      WHERE owner_id = ?
      GROUP BY status
    ''', <Object?>[ownerId]);

    var pending = 0;
    var failed = 0;
    var synced = 0;
    for (final r in rows) {
      final status = r['status'] as String?;
      final cnt = (r['cnt'] as int?) ?? 0;
      if (status == 'pending') pending = cnt;
      if (status == 'failed') failed = cnt;
      if (status == 'synced') synced = cnt;
    }

    return SyncStats(
      pendingCount: pending,
      failedCount: failed,
      syncedCount: synced,
      isCloudConfigured: backend.isConfigured,
    );
  }

  /// Pushes pending/retryable items to [backend] idempotently without ever losing local records.
  Future<SyncRunResult> processQueue({required String ownerId}) async {
    if (!backend.isConfigured) {
      return const SyncRunResult(
        pushedCount: 0,
        failedCount: 0,
        skippedBecauseUnconfigured: true,
      );
    }

    final db = await database.database;
    final rows = await db.query(
      'sync_queue',
      where:
          "owner_id = ? AND status IN ('pending', 'failed') AND retry_count < ?",
      whereArgs: <Object?>[ownerId, maxRetries],
      orderBy: 'created_at ASC',
      limit: 100,
    );

    var pushed = 0;
    var failed = 0;

    for (final row in rows) {
      final item = SyncQueueItem.fromMap(row);
      final now = DateTime.now().toUtc().millisecondsSinceEpoch;
      try {
        await backend.pushQueueItem(item);
        await db.update(
          'sync_queue',
          <String, Object?>{
            'status': 'synced',
            'last_error': null,
            'updated_at': now,
          },
          where: 'queue_id = ?',
          whereArgs: <Object?>[item.queueId],
        );
        pushed++;
      } catch (e) {
        await db.update(
          'sync_queue',
          <String, Object?>{
            'status': 'failed',
            'retry_count': item.retryCount + 1,
            'last_error': e.toString(),
            'updated_at': now,
          },
          where: 'queue_id = ?',
          whereArgs: <Object?>[item.queueId],
        );
        failed++;
      }
    }

    return SyncRunResult(
      pushedCount: pushed,
      failedCount: failed,
      skippedBecauseUnconfigured: false,
    );
  }
}
