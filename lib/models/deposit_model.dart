import 'package:rent_management_app/core/constants/app_enums.dart';

/// Security deposit ledger entry kept separate from monthly rent income.
class DepositModel {
  const DepositModel({
    required this.depositId,
    required this.tenancyId,
    required this.tenantId,
    required this.propertyId,
    required this.roomId,
    required this.ownerId,
    required this.expectedAmountPaise,
    required this.receivedAmountPaise,
    required this.refundedAmountPaise,
    required this.deductedAmountPaise,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String depositId;
  final String tenancyId;
  final String tenantId;
  final String propertyId;
  final String roomId;
  final String ownerId;
  final int expectedAmountPaise;
  final int receivedAmountPaise;
  final int refundedAmountPaise;
  final int deductedAmountPaise;
  final String status; // 'pending' | 'held' | 'partially_refunded' | 'settled'
  final int createdAt;
  final int updatedAt;

  int get balanceHeldPaise =>
      (receivedAmountPaise - refundedAmountPaise - deductedAmountPaise)
          .clamp(0, receivedAmountPaise);

  factory DepositModel.fromMap(Map<String, Object?> map) {
    return DepositModel(
      depositId: map['deposit_id']! as String,
      tenancyId: map['tenancy_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id']! as String,
      ownerId: map['owner_id']! as String,
      expectedAmountPaise: (map['expected_amount_paise'] as int?) ?? 0,
      receivedAmountPaise: (map['received_amount_paise'] as int?) ?? 0,
      refundedAmountPaise: (map['refunded_amount_paise'] as int?) ?? 0,
      deductedAmountPaise: (map['deducted_amount_paise'] as int?) ?? 0,
      status: (map['status'] as String?) ?? 'pending',
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }
}

class DepositTransactionModel {
  const DepositTransactionModel({
    required this.txnId,
    required this.depositId,
    required this.ownerId,
    required this.txnType,
    required this.amountPaise,
    required this.txnDate,
    required this.paymentMethod,
    this.reason,
    this.notes,
    required this.createdAt,
  });

  final String txnId;
  final String depositId;
  final String ownerId;
  final String txnType; // 'received' | 'deduction' | 'refund' | 'adjustment'
  final int amountPaise;
  final int txnDate;
  final PaymentMethod paymentMethod;
  final String? reason;
  final String? notes;
  final int createdAt;

  factory DepositTransactionModel.fromMap(Map<String, Object?> map) {
    return DepositTransactionModel(
      txnId: map['txn_id']! as String,
      depositId: map['deposit_id']! as String,
      ownerId: map['owner_id']! as String,
      txnType: map['txn_type']! as String,
      amountPaise: map['amount_paise']! as int,
      txnDate: map['txn_date']! as int,
      paymentMethod: PaymentMethod.fromDb(map['payment_method']! as String),
      reason: map['reason'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as int,
    );
  }
}
