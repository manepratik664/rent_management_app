/// Represents an idempotent offline-first change queued for cloud synchronization.
class SyncQueueItem {
  const SyncQueueItem({
    required this.queueId,
    required this.ownerId,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    required this.idempotencyKey,
    required this.status,
    required this.retryCount,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });

  final String queueId;
  final String ownerId;
  final String entityType;
  final String entityId;
  final String operation;
  final String payloadJson;
  final String idempotencyKey;
  final String status;
  final int retryCount;
  final String? lastError;
  final int createdAt;
  final int updatedAt;

  factory SyncQueueItem.fromMap(Map<String, Object?> map) {
    return SyncQueueItem(
      queueId: map['queue_id']! as String,
      ownerId: map['owner_id']! as String,
      entityType: map['entity_type']! as String,
      entityId: map['entity_id']! as String,
      operation: map['operation']! as String,
      payloadJson: map['payload_json']! as String,
      idempotencyKey: map['idempotency_key']! as String,
      status: map['status']! as String,
      retryCount: (map['retry_count'] as int?) ?? 0,
      lastError: map['last_error'] as String?,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }
}
