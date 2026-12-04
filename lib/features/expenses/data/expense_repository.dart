import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/database/local/app_database.dart';
import 'package:rent_management_app/models/expense_model.dart';
import 'package:uuid/uuid.dart';

class ExpenseListItem {
  const ExpenseListItem({
    required this.expense,
    required this.propertyName,
    this.roomNumber,
  });

  final ExpenseModel expense;
  final String propertyName;
  final String? roomNumber;
}

/// Owner-isolated repository for property and room expenses.
class ExpenseRepository {
  ExpenseRepository({required this.database});

  final AppDatabase database;
  static const Uuid _uuid = Uuid();

  Future<List<ExpenseListItem>> listExpenses({
    required String ownerId,
    String? propertyId,
    int? month,
    int? year,
    ExpenseCategory? category,
  }) async {
    final db = await database.database;
    final whereParts = <String>['e.owner_id = ?'];
    final args = <Object?>[ownerId];

    if (propertyId != null) {
      whereParts.add('e.property_id = ?');
      args.add(propertyId);
    }
    if (category != null) {
      whereParts.add('e.category = ?');
      args.add(category.dbValue);
    }
    if (year != null && month != null) {
      final start = DateTime.utc(year, month, 1).millisecondsSinceEpoch;
      final end = DateTime.utc(year, month + 1, 0, 23, 59, 59)
          .millisecondsSinceEpoch;
      whereParts.add('e.expense_date BETWEEN ? AND ?');
      args.add(start);
      args.add(end);
    } else if (year != null) {
      final start = DateTime.utc(year, 1, 1).millisecondsSinceEpoch;
      final end = DateTime.utc(year, 12, 31, 23, 59, 59).millisecondsSinceEpoch;
      whereParts.add('e.expense_date BETWEEN ? AND ?');
      args.add(start);
      args.add(end);
    }

    final rows = await db.rawQuery('''
      SELECT
        e.*,
        p.name AS property_name,
        r.room_number AS room_number
      FROM expenses e
      INNER JOIN properties p ON p.property_id = e.property_id
      LEFT JOIN rooms r ON r.room_id = e.room_id
      WHERE ${whereParts.join(' AND ')}
      ORDER BY e.expense_date DESC, e.created_at DESC
    ''', args);

    return rows
        .map(
          (r) => ExpenseListItem(
            expense: ExpenseModel.fromMap(r),
            propertyName: r['property_name']! as String,
            roomNumber: r['room_number'] as String?,
          ),
        )
        .toList();
  }

  Future<ExpenseModel> addExpense({
    required String ownerId,
    required String propertyId,
    String? roomId,
    required String title,
    required ExpenseCategory category,
    required int amountPaise,
    required int expenseDateEpochMs,
    required PaymentMethod paymentMethod,
    String? description,
    String? notes,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final expense = ExpenseModel(
      expenseId: _uuid.v4(),
      ownerId: ownerId,
      propertyId: propertyId,
      roomId: roomId,
      title: title.trim(),
      category: category,
      amountPaise: amountPaise < 0 ? 0 : amountPaise,
      expenseDate: expenseDateEpochMs,
      paymentMethod: paymentMethod,
      description: _nullIfBlank(description),
      notes: _nullIfBlank(notes),
      createdAt: now,
      updatedAt: now,
    );

    await db.transaction((txn) async {
      await txn.insert('expenses', expense.toMap());
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'expense',
        entityId: expense.expenseId,
        operation: 'upsert',
        payload: expense.toMap(),
      );
    });
    return expense;
  }

  Future<ExpenseModel> updateExpense({
    required String ownerId,
    required ExpenseModel updated,
  }) async {
    final db = await database.database;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final model = updated.copyWith(updatedAt: now);
    await db.transaction((txn) async {
      await txn.update(
        'expenses',
        model.toMap(),
        where: 'owner_id = ? AND expense_id = ?',
        whereArgs: <Object?>[ownerId, model.expenseId],
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'expense',
        entityId: model.expenseId,
        operation: 'upsert',
        payload: model.toMap(),
      );
    });
    return model;
  }

  Future<void> deleteExpense({
    required String ownerId,
    required String expenseId,
  }) async {
    final db = await database.database;
    await db.transaction((txn) async {
      await txn.delete(
        'expenses',
        where: 'owner_id = ? AND expense_id = ?',
        whereArgs: <Object?>[ownerId, expenseId],
      );
      await AppDatabase.enqueueSync(
        txn,
        ownerId: ownerId,
        entityType: 'expense',
        entityId: expenseId,
        operation: 'archive',
        payload: <String, Object?>{'expense_id': expenseId},
      );
    });
  }

  static String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
