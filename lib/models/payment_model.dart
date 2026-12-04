import 'package:rent_management_app/core/constants/app_enums.dart';

/// Immutable rent payment, reversal, or adjustment transaction in `payments`.
class PaymentModel {
  const PaymentModel({
    required this.paymentId,
    required this.tenancyId,
    required this.tenantId,
    required this.propertyId,
    required this.roomId,
    required this.ownerId,
    required this.amountPaise,
    required this.paymentDate,
    required this.paymentMonth,
    required this.paymentYear,
    required this.paymentMethod,
    this.transactionRef,
    this.entryType = 'payment',
    this.relatedPaymentId,
    required this.receiptNumber,
    this.notes,
    required this.createdAt,
  });

  final String paymentId;
  final String tenancyId;
  final String tenantId;
  final String propertyId;
  final String roomId;
  final String ownerId;
  final int amountPaise;
  final int paymentDate;
  final int paymentMonth;
  final int paymentYear;
  final PaymentMethod paymentMethod;
  final String? transactionRef;
  final String entryType; // 'payment' | 'reversal' | 'adjustment'
  final String? relatedPaymentId;
  final String receiptNumber;
  final String? notes;
  final int createdAt;

  bool get isReversal => entryType == 'reversal';

  factory PaymentModel.fromMap(Map<String, Object?> map) {
    return PaymentModel(
      paymentId: map['payment_id']! as String,
      tenancyId: map['tenancy_id']! as String,
      tenantId: map['tenant_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id']! as String,
      ownerId: map['owner_id']! as String,
      amountPaise: map['amount_paise']! as int,
      paymentDate: map['payment_date']! as int,
      paymentMonth: map['payment_month']! as int,
      paymentYear: map['payment_year']! as int,
      paymentMethod: PaymentMethod.fromDb(map['payment_method']! as String),
      transactionRef: map['transaction_ref'] as String?,
      entryType: (map['entry_type'] as String?) ?? 'payment',
      relatedPaymentId: map['related_payment_id'] as String?,
      receiptNumber: map['receipt_number']! as String,
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'payment_id': paymentId,
      'tenancy_id': tenancyId,
      'tenant_id': tenantId,
      'property_id': propertyId,
      'room_id': roomId,
      'owner_id': ownerId,
      'amount_paise': amountPaise,
      'payment_date': paymentDate,
      'payment_month': paymentMonth,
      'payment_year': paymentYear,
      'payment_method': paymentMethod.dbValue,
      'transaction_ref': transactionRef,
      'entry_type': entryType,
      'related_payment_id': relatedPaymentId,
      'receipt_number': receiptNumber,
      'notes': notes,
      'created_at': createdAt,
    };
  }
}

/// Allocates a payment transaction (or reversal) to one or more `rent_records`.
class PaymentAllocationModel {
  const PaymentAllocationModel({
    required this.allocationId,
    required this.paymentId,
    required this.rentId,
    required this.ownerId,
    required this.allocatedAmountPaise,
    required this.createdAt,
  });

  final String allocationId;
  final String paymentId;
  final String rentId;
  final String ownerId;
  final int allocatedAmountPaise;
  final int createdAt;

  factory PaymentAllocationModel.fromMap(Map<String, Object?> map) {
    return PaymentAllocationModel(
      allocationId: map['allocation_id']! as String,
      paymentId: map['payment_id']! as String,
      rentId: map['rent_id']! as String,
      ownerId: map['owner_id']! as String,
      allocatedAmountPaise: map['allocated_amount_paise']! as int,
      createdAt: map['created_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'allocation_id': allocationId,
      'payment_id': paymentId,
      'rent_id': rentId,
      'owner_id': ownerId,
      'allocated_amount_paise': allocatedAmountPaise,
      'created_at': createdAt,
    };
  }
}
