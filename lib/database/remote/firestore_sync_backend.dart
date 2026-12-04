import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rent_management_app/database/sync/sync_service.dart';
import 'package:rent_management_app/models/sync_queue_item.dart';

/// Optional Cloud Firestore sync backend that activates only when Firebase is configured.
class FirestoreSyncBackend implements SyncBackend {
  const FirestoreSyncBackend();

  @override
  bool get isConfigured =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  /// Safely attempts Firebase initialization; returns false when `google-services.json` is absent.
  static Future<bool> tryInitializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> pushQueueItem(SyncQueueItem item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (!isConfigured || user == null) {
      throw StateError('Firebase user is not authenticated.');
    }

    final payload = Map<String, Object?>.from(
      jsonDecode(item.payloadJson) as Map<String, dynamic>,
    );
    payload['idempotency_key'] = item.idempotencyKey;
    payload['synced_at'] = FieldValue.serverTimestamp();
    payload['operation'] = item.operation;

    final docRef = FirebaseFirestore.instance
        .collection('owners')
        .doc(user.uid)
        .collection(item.entityType)
        .doc(item.entityId);

    await docRef.set(payload, SetOptions(merge: true));
  }
}
