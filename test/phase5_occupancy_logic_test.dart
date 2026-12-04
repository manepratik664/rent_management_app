import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/models/room_allocation_model.dart';
import 'package:rent_management_app/models/settlement_model.dart';
import 'package:test/test.dart';

void main() {
  group('SettlementModel & Refund Calculation', () {
    test('calculates refund = deposit received - valid deductions in paise', () {
      final standard = SettlementModel.calculate(
        depositReceivedPaise: 1000000, // ₹10,000
        validDeductionsPaise: 250000, // ₹2,500
      );
      expect(standard.refundAmountPaise, 750000); // ₹7,500
      expect(standard.balanceDueFromTenantPaise, 0);

      final excessDeduction = SettlementModel.calculate(
        depositReceivedPaise: 500000, // ₹5,000
        validDeductionsPaise: 650000, // ₹6,500
      );
      expect(excessDeduction.refundAmountPaise, 0);
      expect(excessDeduction.balanceDueFromTenantPaise, 150000);
    });

    test('serializes RoomAllocationModel and SettlementModel cleanly', () {
      const now = 1700000000000;
      const alloc = RoomAllocationModel(
        allocationId: 'a1',
        tenancyId: 'tn1',
        tenantId: 't1',
        propertyId: 'p1',
        roomId: 'r2',
        ownerId: 'o1',
        startDate: now,
        rentPaise: 350000,
        transferReason: 'Upgraded to single room',
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      final allocDecoded = RoomAllocationModel.fromMap(alloc.toMap());
      expect(allocDecoded.isActive, isTrue);
      expect(allocDecoded.rentPaise, 350000);

      const settlement = SettlementModel(
        settlementId: 's1',
        tenancyId: 'tn1',
        tenantId: 't1',
        propertyId: 'p1',
        roomId: 'r2',
        ownerId: 'o1',
        checkoutDate: now,
        pendingRentPaise: 0,
        depositReceivedPaise: 1000000,
        deductionPaise: 100000,
        refundAmountPaise: 900000,
        refundDate: now,
        refundMethod: PaymentMethod.upi,
        createdAt: now,
      );
      final sDecoded = SettlementModel.fromMap(settlement.toMap());
      expect(sDecoded.refundAmountPaise, 900000);
      expect(sDecoded.refundMethod, PaymentMethod.upi);
    });
  });
}
