import 'package:rent_management_app/core/constants/app_enums.dart';

/// Pure-Dart final settlement calculator for tenant check-out.
class SettlementBreakdown {
  const SettlementBreakdown({
    required this.depositReceivedPaise,
    required this.deductionPaise,
    required this.refundAmountPaise,
    required this.balanceDueFromTenantPaise,
  });

  final int depositReceivedPaise;
  final int deductionPaise;
  final int refundAmountPaise;
  final int balanceDueFromTenantPaise;
}

/// Final checkout settlement record stored in the `settlements` table.
class SettlementModel {
  const SettlementModel({
    required this.settlementId,
    required this.tenancyId,
    required this.tenantId,
    required this.propertyId,
    required this.roomId,
    required this.ownerId,
    required this.checkoutDate,
    this.leaveReason,
    required this.pendingRentPaise,
    required this.depositReceivedPaise,
    required this.deductionPaise,
    this.deductionReason,
    required this.refundAmountPaise,
    this.refundDate,
    this.refundMethod,
    this.status = 'settled',
    required this.createdAt,
  });

  final String settlementId;
  final String tenancyId;
  final String tenantId;
  final String propertyId;
  final String roomId;
  final String ownerId;
  final int checkoutDate;
  final String? leaveReason;
  final int pendingRentPaise;
  final int depositReceivedPaise;
  final int deductionPaise;
  final String? deductionReason;
  final int refundAmountPaise;
  final int? refundDate;
  final PaymentMethod? refundMethod;
  final String status;
  final int createdAt;

  /// Computes `Refund = Security Deposit Received - Valid Deductions` in integer paise.
  static SettlementBreakdown calculate({
    required int depositReceivedPaise,
    required int validDeductionsPaise,
  }) {
    final safeDeposit = depositReceivedPaise < 0 ? 0 : depositReceivedPaise;
    final safeDeduction = validDeductionsPaise < 0 ? 0 : validDeductionsPaise;
    if (safeDeduction <= safeDeposit) {
      return SettlementBreakdown(
        depositReceivedPaise: safeDeposit,
        deductionPaise: safeDeduction,
        refundAmountPaise: safeDeposit - safeDeduction,
        balanceDueFromTenantPaise: 0,
      );
    }
    return SettlementBreakdown(
      depositReceivedPaise: safeDeposit,
      deductionPaise: safeDeduction,
      refundAmountPaise: 0,
      balanceDueFromTenantPaise: safeDeduction - safeDeposit,
    );
  }

  factory SettlementModel.fromMap(Map<String, Object?> map) {
    final methodStr = map['refund_method'] as String?;
    return SettlementModel(
      settlementId: map['settlement_id']! as String,
      tenancyId: map['tenancy_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id']! as String,
      ownerId: map['owner_id']! as String,
      checkoutDate: map['checkout_date']! as int,
      leaveReason: map['leave_reason'] as String?,
      pendingRentPaise: (map['pending_rent_paise'] as int?) ?? 0,
      depositReceivedPaise: (map['deposit_received_paise'] as int?) ?? 0,
      deductionPaise: (map['deduction_paise'] as int?) ?? 0,
      deductionReason: map['deduction_reason'] as String?,
      refundAmountPaise: (map['refund_amount_paise'] as int?) ?? 0,
      refundDate: map['refund_date'] as int?,
      refundMethod:
          methodStr != null ? PaymentMethod.fromDb(methodStr) : null,
      status: (map['status'] as String?) ?? 'settled',
      createdAt: map['created_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'settlement_id': settlementId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'room_id': roomId,
      'owner_id': ownerId,
      'checkout_date': checkoutDate,
      'leave_reason': leaveReason,
      'pending_rent_paise': pendingRentPaise,
      'deposit_received_paise': depositReceivedPaise,
      'deduction_paise': deductionPaise,
      'deduction_reason': deductionReason,
      'refund_amount_paise': refundAmountPaise,
      'refund_date': refundDate,
      'refund_method': refundMethod?.dbValue,
      'status': status,
      'created_at': createdAt,
    };
  }
}
