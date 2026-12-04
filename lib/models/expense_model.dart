import 'package:rent_management_app/core/constants/app_enums.dart';

/// Property or room expense record stored in `expenses`.
class ExpenseModel {
  const ExpenseModel({
    required this.expenseId,
    required this.ownerId,
    required this.propertyId,
    this.roomId,
    required this.title,
    required this.category,
    required this.amountPaise,
    required this.expenseDate,
    required this.paymentMethod,
    this.description,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String expenseId;
  final String ownerId;
  final String propertyId;
  final String? roomId;
  final String title;
  final ExpenseCategory category;
  final int amountPaise;
  final int expenseDate;
  final PaymentMethod paymentMethod;
  final String? description;
  final String? notes;
  final int createdAt;
  final int updatedAt;

  factory ExpenseModel.fromMap(Map<String, Object?> map) {
    return ExpenseModel(
      expenseId: map['expense_id']! as String,
      ownerId: map['owner_id']! as String,
      propertyId: map['property_id']! as String,
      roomId: map['room_id'] as String?,
      title: map['title']! as String,
      category: ExpenseCategory.fromDb(map['category']! as String),
      amountPaise: map['amount_paise']! as int,
      expenseDate: map['expense_date']! as int,
      paymentMethod: PaymentMethod.fromDb(map['payment_method']! as String),
      description: map['description'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['created_at']! as int,
      updatedAt: map['updated_at']! as int,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'expense_id': expenseId,
      'owner_id': ownerId,
      'property_id': propertyId,
      'room_id': roomId,
      'title': title,
      'category': category.dbValue,
      'amount_paise': amountPaise,
      'expense_date': expenseDate,
      'payment_method': paymentMethod.dbValue,
      'description': description,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  ExpenseModel copyWith({
    String? propertyId,
    String? roomId,
    bool clearRoomId = false,
    String? title,
    ExpenseCategory? category,
    int? amountPaise,
    int? expenseDate,
    PaymentMethod? paymentMethod,
    String? description,
    String? notes,
    int? updatedAt,
  }) {
    return ExpenseModel(
      expenseId: expenseId,
      ownerId: ownerId,
      propertyId: propertyId ?? this.propertyId,
      roomId: clearRoomId ? null : (roomId ?? this.roomId),
      title: title ?? this.title,
      category: category ?? this.category,
      amountPaise: amountPaise ?? this.amountPaise,
      expenseDate: expenseDate ?? this.expenseDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
