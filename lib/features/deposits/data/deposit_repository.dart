import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/deposit_model.dart';
import 'package:uuid/uuid.dart';

class DepositSummary {
  const DepositSummary({
    required this.deposit,
    required this.tenantName,
    required this.tenantMobile,
    required this.propertyName,
    required this.roomNumber,
    required this.tenancyStatus,
  });

  final DepositModel deposit;
  final String tenantName;
  final String tenantMobile;
  final String propertyName;
  final String roomNumber;
  final String tenancyStatus;
}

/// Owner-isolated security deposit ledger kept strictly separate from rental income.
class DepositRepository {
  DepositRepository({required this.database});

  final AppDatabase database;
  static const Uuid _uuid = Uuid();

  Future<List<DepositSummary>> listDeposits({
    required String ownerId,
    String? propertyId,
  }) async {
    final db = await database.database;
    final whereClause = propertyId != null
        ? 'd.owner_id = ? AND d.property_id = ?'
        : 'd.owner_id = ?';
    final args = propertyId != null
        ? <Object?>[ownerId, propertyId]
        : <Object?>[ownerId];

    final rows = await db.rawQuery('''
      SELECT
        d.*,
        t.full_name AS tenant_name,
        t.mobile_number AS tenant_mobile,
        p.name AS property_name,
        r.room_number AS room_number,
        tn.status AS tenancy_status
      FROM deposits d
      INNER JOIN tenants t ON t.tenant_id = d.tenant_id
      INNER JOIN properties p ON p.property_id = d.property_id
      INNER JOIN rooms r ON r.room_id = d.room_id
      INNER JOIN tenancies tn ON tn.tenancy_id = d.tenancy_id
      WHERE $whereClause
      ORDER BY d.updated_at DESC
    ''', args);

    return rows
        .map(
          (r) => DepositSummary(
            deposit: DepositModel.fromMap(r),
            tenantName: r['tenant_name']! as String,
            tenantMobile: r['tenant_mobile']! as String,
            propertyName: r['property_name']! as String,
            roomNumber: r['room_number']! as String,
            tenancyStatus: r['tenancy_status']! as String,
          ),
        )
        .toList();
  }

  Future<List<DepositTransactionModel>> listTransactions({
    required String ownerId,
    required String depositId,
  }) async {
    final db = await database.database;
    final rows = await db.query(
      'deposit_transactions',
      where: 'owner_id = ? AND deposit_id = ?',
      whereArgs: <Object?>[ownerId, depositId],
      orderBy: 'txn_date DESC, created_at DESC',
    );
    return rows.map(DepositTransactionModel.fromMap).toList();
  }

  Future<void> recordTransaction({
    required String ownerId,
    required String depositId,
    required String txnType, // 'received' | 'deduction' | 'refund'
    required int amountPaise,
    required int txnDateEpochMs,
    required PaymentMethod paymentMethod,
    String? reason,
    String? notes,
  }) async {
    if (amountPaise <= 0) {
      throw ArgumentError('Deposit transaction amount must be positive.');
    }

    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      final rows = await txn.query(
        'deposits',
        where: 'owner_id = ? AND deposit_id = ?',
        whereArgs: <Object?>[ownerId, depositId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw StateError('Deposit record not found.');
      }
      final deposit = DepositModel.fromMap(rows.first);

      final txnId = _uuid.v4();
      final txnMap = <String, Object?>{
        'txn_id': txnId,
        'deposit_id': depositId,
        'owner_id': ownerId,
        'txn_type': txnType,
        'amount_paise': amountPaise,
        'txn_date': txnDateEpochMs,
        'payment_method': paymentMethod.dbValue,
        'reason': reason?.trim().isEmpty ?? true ? null : reason!.trim(),
        'notes': notes?.trim().isEmpty ?? true ? null : notes!.trim(),
        'created_at': now,
      };
      await txn.insert('deposit_transactions', txnMap);

      var received = deposit.receivedAmountPaise;
      var deducted = deposit.deductedAmountPaise;
      var refunded = deposit.refundedAmountPaise;

      if (txnType == 'received') {
        received += amountPaise;
      } else if (txnType == 'deduction') {
        deducted += amountPaise;
      } else if (txnType == 'refund') {
        refunded += amountPaise;
      }

      final heldBalance = received - deducted - refunded;
      final newStatus = heldBalance <= 0 && (refunded > 0 || deducted > 0)
          ? 'settled'
          : (received > 0 ? 'held' : 'pending');

      await txn.update(
        'deposits',
        <String, Object?>{
          'received_amount_paise': received,
          'deducted_amount_paise': deducted,
          'refunded_amount_paise': refunded,
          'status': newStatus,
          'updated_at': now,
        },
        where: 'deposit_id = ?',
        whereArgs: <Object?>[depositId],
      );

      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'deposit_transaction',
        entityId: txnId,
        operation: 'upsert',
        payload: txnMap,
      );
    });
  }
}
