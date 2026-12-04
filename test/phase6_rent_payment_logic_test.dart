import 'package:rent_management_app/features/payments/data/rent_payment_repository.dart';
import 'package:rent_management_app/models/deposit_model.dart';
import 'package:rent_management_app/models/rent_record_model.dart';
import 'package:test/test.dart';

void main() {
  group('RentCalculator Proration & Due Dates', () {
    test('prorates mid-month joining, mid-month checkout, and full months accurately', () {
      // April has 30 days. Joining on April 16 => 15 billable days => half of ₹6,000 = ₹3,000.
      final joinMid = RentCalculator.calculateMonthlyRent(
        monthlyRentPaise: 600000,
        billingYear: 2026,
        billingMonth: 4,
        joiningDateEpochMs: DateTime.utc(2026, 4, 16).millisecondsSinceEpoch,
      );
      expect(joinMid.isProrated, isTrue);
      expect(joinMid.expectedPaise, 300000);

      // Full month when joined earlier.
      final fullMonth = RentCalculator.calculateMonthlyRent(
        monthlyRentPaise: 600000,
        billingYear: 2026,
        billingMonth: 5,
        joiningDateEpochMs: DateTime.utc(2026, 4, 16).millisecondsSinceEpoch,
      );
      expect(fullMonth.isProrated, isFalse);
      expect(fullMonth.expectedPaise, 600000);

      // Mid-month checkout on April 10 => 10/30 of ₹6,000 = ₹2,000.
      final checkoutMid = RentCalculator.calculateMonthlyRent(
        monthlyRentPaise: 600000,
        billingYear: 2026,
        billingMonth: 4,
        joiningDateEpochMs: DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
        checkoutDateEpochMs: DateTime.utc(2026, 4, 10).millisecondsSinceEpoch,
      );
      expect(checkoutMid.isProrated, isTrue);
      expect(checkoutMid.expectedPaise, 200000);
    });

    test('clamps due dates cleanly for February', () {
      final febDueMs = RentCalculator.computeDueDateEpochMs(
        billingYear: 2026,
        billingMonth: 2,
        dueDay: 28,
      );
      final febDt = DateTime.fromMillisecondsSinceEpoch(febDueMs, isUtc: true);
      expect(febDt.month, 2);
      expect(febDt.day, 28);
    });
  });

  group('PaymentAllocator FIFO & Partial Payments', () {
    test('allocates FIFO across oldest unpaid months without over-allocating', () {
      final plan = PaymentAllocator.planAllocations(
        amountPaise: 700000, // ₹7,000
        unpaidRentsOldestFirst: <({String rentId, int pendingPaise})>[
          (rentId: 'jan', pendingPaise: 500000),
          (rentId: 'feb', pendingPaise: 500000),
        ],
      );

      expect(plan.length, 2);
      expect(plan[0], (rentId: 'jan', allocatedPaise: 500000));
      expect(plan[1], (rentId: 'feb', allocatedPaise: 200000));
    });

    test('supports multiple partial payments summing to ₹5,000 and rejects excess', () {
      // Payment 1: ₹2,000 against ₹5,000
      final p1 = PaymentAllocator.planAllocations(
        amountPaise: 200000,
        unpaidRentsOldestFirst: [(rentId: 'r1', pendingPaise: 500000)],
      );
      expect(p1.single.allocatedPaise, 200000);

      // Payment 2: ₹1,000 against remaining ₹3,000
      final p2 = PaymentAllocator.planAllocations(
        amountPaise: 100000,
        unpaidRentsOldestFirst: [(rentId: 'r1', pendingPaise: 300000)],
      );
      expect(p2.single.allocatedPaise, 100000);

      // Payment 3: ₹2,000 against remaining ₹2,000
      final p3 = PaymentAllocator.planAllocations(
        amountPaise: 200000,
        unpaidRentsOldestFirst: [(rentId: 'r1', pendingPaise: 200000)],
      );
      expect(p3.single.allocatedPaise, 200000);

      // Reject amount exceeding pending
      expect(
        () => PaymentAllocator.planAllocations(
          amountPaise: 250000,
          unpaidRentsOldestFirst: [(rentId: 'r1', pendingPaise: 200000)],
        ),
        throwsA(
          isA<PaymentException>().having(
            (e) => e.code,
            'code',
            PaymentErrorCode.exceedsPendingRent,
          ),
        ),
      );
    });
  });

  group('PeriodRentSummary & DepositModel', () {
    test('separates current-month pending from previous outstanding', () {
      const summary = PeriodRentSummary(
        currentMonthExpectedPaise: 900000,
        currentMonthCollectedPaise: 600000,
        currentMonthPendingPaise: 300000,
        previousOutstandingPaise: 200000,
      );
      expect(summary.totalOutstandingPaise, 500000);
    });

    test('computes held deposit balance accurately', () {
      const dep = DepositModel(
        depositId: 'd1',
        tenancyId: 'tn1',
        tenantId: 't1',
        propertyId: 'p1',
        roomId: 'r1',
        ownerId: 'o1',
        expectedAmountPaise: 1000000,
        receivedAmountPaise: 1000000,
        refundedAmountPaise: 700000,
        deductedAmountPaise: 100000,
        status: 'partially_refunded',
        createdAt: 1,
        updatedAt: 1,
      );
      expect(dep.balanceHeldPaise, 200000);
    });
  });
}
