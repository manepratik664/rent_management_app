import 'package:rent_management_app/models/notification_model.dart';
import 'package:rent_management_app/services/backup_service.dart';
import 'package:test/test.dart';

void main() {
  group('NotificationModel & BackupException Logic', () {
    test('NotificationModel serializes and deserializes flags accurately', () {
      const now = 1700000000000;
      const item = NotificationModel(
        notificationId: 'n1',
        ownerId: 'o1',
        tenancyId: 'tn1',
        type: 'overdue',
        title: 'Overdue Rent',
        body: 'Room 101 pending ₹3,000',
        scheduledAt: now,
        isRead: true,
        isDismissed: false,
        createdAt: now,
      );
      final decoded = NotificationModel.fromMap(item.toMap());
      expect(decoded.type, 'overdue');
      expect(decoded.isRead, isTrue);
      expect(decoded.isDismissed, isFalse);
    });

    test('BackupException enumerates expected error codes', () {
      const weak = BackupException(BackupErrorCode.weakPassphrase);
      const badPass = BackupException(BackupErrorCode.invalidPassphrase);
      expect(weak.code, BackupErrorCode.weakPassphrase);
      expect(badPass.code, BackupErrorCode.invalidPassphrase);
    });
  });
}
