import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/core/security/crypto_service.dart';
import 'package:rent_management_app/core/security/password_hasher.dart';
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/core/utils/validators.dart';
import 'package:test/test.dart';

void main() {
  group('MoneyUtils & AppValidators', () {
    test('parses and formats integer paise without floating-point error', () {
      expect(MoneyUtils.parseRupeesToPaise('5000'), 500000);
      expect(MoneyUtils.parseRupeesToPaise('5,000.50'), 500050);
      expect(MoneyUtils.parseRupeesToPaise('19.99'), 1999);
      expect(MoneyUtils.parseRupeesToPaise('125.5'), 12550);
      expect(MoneyUtils.parseRupeesToPaise('-100', allowNegative: false), isNull);
      expect(MoneyUtils.parseRupeesToPaise('-100', allowNegative: true), -10000);
      expect(MoneyUtils.parseRupeesToPaise('abc'), isNull);
      expect(MoneyUtils.formatPaise(0), '₹0');
      expect(MoneyUtils.formatPaise(500050), '₹5,000.50');
      expect(MoneyUtils.formatPaise(10000000), '₹1,00,000');
    });

    test('validates Indian mobile numbers, emails, and passwords', () {
      expect(
        AppValidators.email(
          'owner@example.com',
          emptyError: 'empty',
          invalidError: 'invalid',
        ),
        isNull,
      );
      expect(
        AppValidators.email(
          'bad-email',
          emptyError: 'empty',
          invalidError: 'invalid',
        ),
        'invalid',
      );
      expect(
        AppValidators.mobileNumber(
          '+91 9876543210',
          emptyError: 'empty',
          invalidError: 'invalid',
        ),
        isNull,
      );
      expect(
        AppValidators.mobileNumber(
          '12345',
          emptyError: 'empty',
          invalidError: 'invalid',
        ),
        'invalid',
      );
      expect(
        AppValidators.password(
          'short',
          emptyError: 'empty',
          minLengthError: 'min8',
        ),
        'min8',
      );
      expect(
        AppValidators.password(
          'ValidPass123',
          emptyError: 'empty',
          minLengthError: 'min8',
        ),
        isNull,
      );
    });
  });

  group('Security & UIDAI Compliance', () {
    test('PBKDF2 hashes secrets with unique salts and verifies accurately', () async {
      final hasher = PasswordHasher(iterations: 1000);
      final s1 = hasher.generateSalt();
      final s2 = hasher.generateSalt();
      expect(s1, isNot(s2));

      final h1 = await hasher.hashSecret('StrongPass123', s1);
      expect(
        await hasher.verifySecret(
          secret: 'StrongPass123',
          base64Salt: s1,
          expectedBase64Hash: h1,
        ),
        isTrue,
      );
      expect(
        await hasher.verifySecret(
          secret: 'WrongPass123',
          base64Salt: s1,
          expectedBase64Hash: h1,
        ),
        isFalse,
      );
    });

    test('CryptoService encrypts PAN but never stores full Aadhaar number', () async {
      final crypto = CryptoService(InMemorySecureKeyValueStore());

      final aadhaar = await crypto.prepareTenantIdForStorage(
        idType: IdType.aadhaar,
        rawIdNumber: '1234 5678 9012',
      );
      expect(aadhaar.maskedNumber, 'XXXX-XXXX-9012');
      expect(aadhaar.encryptedNumber, isNull);

      final pan = await crypto.prepareTenantIdForStorage(
        idType: IdType.panCard,
        rawIdNumber: 'ABCDE1234F',
      );
      expect(pan.maskedNumber, 'XXXXXX234F');
      expect(pan.encryptedNumber, isNotNull);
      expect(await crypto.decryptString(pan.encryptedNumber!), 'ABCDE1234F');
    });
  });
}
