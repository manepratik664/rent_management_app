/// Local notification and reminder record stored in the `notifications` table.
class NotificationModel {
  const NotificationModel({
    required this.notificationId,
    required this.ownerId,
    this.tenancyId,
    required this.type,
    required this.title,
    required this.body,
    required this.scheduledAt,
    this.isRead = false,
    this.isDismissed = false,
    required this.createdAt,
  });

  final String notificationId;
  final String ownerId;
  final String? tenancyId;
  final String type; // 'due_soon' | 'due_today' | 'overdue' | 'partial' | 'agreement_expiry' | 'custom'
  final String title;
  final String body;
  final int scheduledAt;
  final bool isRead;
  final bool isDismissed;
  final int createdAt;

  factory NotificationModel.fromMap(Map<String, Object?> map) {
    return NotificationModel(
      notificationId: map['notification_id']! as String,
      ownerId: map['owner_id']! as String,
      tenancyId: map['tenancy_id'] as String?,
      type: map['type']! as String,
      title: map['title']! as String,
      body: map['body']! as String,
      scheduledAt: map['scheduled_at']! as int,
      isRead: ((map['is_read'] as int?) ?? 0) == 1,
      isDismissed: ((map['is_dismissed'] as int?) ?? 0) == 1,
      createdAt: map['created_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'notification_id': notificationId,
      'owner_id': ownerId,
      'tenancy_id': tenancyId,
      'type': type,
      'title': title,
      'body': body,
      'scheduled_at': scheduledAt,
      'is_read': isRead ? 1 : 0,
      'is_dismissed': isDismissed ? 1 : 0,
      'created_at': createdAt,
    };
  }
}
