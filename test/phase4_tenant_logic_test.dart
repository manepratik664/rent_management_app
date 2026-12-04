import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:rent_management_app/features/tenants/data/tenant_repository.dart';
import 'package:rent_management_app/models/tenancy_model.dart';
import 'package:rent_management_app/models/tenant_document_model.dart';
import 'package:rent_management_app/models/tenant_model.dart';
import 'package:test/test.dart';

void main() {
  group('TenantRepository.computePaymentStatus', () {
    const dueDate = 1700000000000;
    const beforeDue = dueDate - 86400000;
    const afterDue = dueDate + 86400000;

    test('returns Paid when expected is zero or fully settled', () {
      expect(
        TenantRepository.computePaymentStatus(
          expectedPaise: 0,
          receivedPaise: 0,
          earliestUnpaidDueDate: null,
          nowEpochMs: beforeDue,
        ),
        RentPaymentStatus.paid,
      );
      expect(
        TenantRepository.computePaymentStatus(
          expectedPaise: 500000,
          receivedPaise: 500000,
          earliestUnpaidDueDate: null,
          nowEpochMs: afterDue,
        ),
        RentPaymentStatus.paid,
      );
    });

    test('returns Unpaid before due date with zero payments', () {
      expect(
        TenantRepository.computePaymentStatus(
          expectedPaise: 500000,
          receivedPaise: 0,
          earliestUnpaidDueDate: dueDate,
          nowEpochMs: beforeDue,
        ),
        RentPaymentStatus.unpaid,
      );
    });

    test('returns Partial before due date with partial payment', () {
      expect(
        TenantRepository.computePaymentStatus(
          expectedPaise: 500000,
          receivedPaise: 200000,
          earliestUnpaidDueDate: dueDate,
          nowEpochMs: beforeDue,
        ),
        RentPaymentStatus.partial,
      );
    });

    test('returns Overdue after due date even when partial payment was received', () {
      expect(
        TenantRepository.computePaymentStatus(
          expectedPaise: 500000,
          receivedPaise: 200000,
          earliestUnpaidDueDate: dueDate,
          nowEpochMs: afterDue,
        ),
        RentPaymentStatus.overdue,
      );
    });
  });

  group('Tenant Models & Contact Normalization', () {
    const now = 1700000000000;

    test('TenantModel, TenantDocumentModel, TenancyModel serialize cleanly', () {
      const tenant = TenantModel(
        tenantId: 't1',
        ownerId: 'o1',
        fullName: 'Amit Deshmukh',
        mobileNumber: '9876543210',
        residentialAddress: 'Flat 3',
        city: 'Pune',
        state: 'Maharashtra',
        pinCode: '411001',
        consentRecordedAt: now,
        createdAt: now,
        updatedAt: now,
      );
      final t2 = TenantModel.fromMap(tenant.toMap());
      expect(t2.fullName, 'Amit Deshmukh');
      expect(t2.consentRecordedAt, now);

      const doc = TenantDocumentModel(
        docId: 'd1',
        tenantId: 't1',
        ownerId: 'o1',
        idType: IdType.aadhaar,
        encryptedIdNumber: null,
        maskedIdNumber: 'XXXX-XXXX-9012',
        verificationStatus: 'verified',
        createdAt: now,
        updatedAt: now,
      );
      final d2 = TenantDocumentModel.fromMap(doc.toMap());
      expect(d2.encryptedIdNumber, isNull);
      expect(d2.maskedIdNumber, 'XXXX-XXXX-9012');

      const tenancy = TenancyModel(
        tenancyId: 'tn1',
        ownerId: 'o1',
        tenantId: 't1',
        propertyId: 'p1',
        floorId: 'f1',
        roomId: 'r1',
        joiningDate: now,
        agreedRentPaise: 300000,
        createdAt: now,
        updatedAt: now,
      );
      expect(TenancyModel.fromMap(tenancy.toMap()).isActive, isTrue);
    });

    test('normalizes Indian mobile numbers for WhatsApp links', () {
      expect(
        AppValidators.normalizeIndianPhoneForWhatsApp('9876543210'),
        '919876543210',
      );
      expect(
        AppValidators.normalizeIndianPhoneForWhatsApp('+91 98765-43210'),
        '919876543210',
      );
    });
  });
}
