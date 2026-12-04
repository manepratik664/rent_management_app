/// Reusable form input validators for authentication, properties, rooms, and tenants.
abstract final class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _indianMobileRegex = RegExp(r'^[6-9]\d{9}$');

  static String? requiredField(String? value, String errorMessage) {
    if (value == null || value.trim().isEmpty) {
      return errorMessage;
    }
    return null;
  }

  static String? email(
    String? value, {
    required String emptyError,
    required String invalidError,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return emptyError;
    if (!_emailRegex.hasMatch(trimmed)) return invalidError;
    return null;
  }

  static String? mobileNumber(
    String? value, {
    required String emptyError,
    required String invalidError,
    bool optional = false,
  }) {
    final trimmed = (value ?? '').replaceAll(RegExp(r'[\s\-]'), '');
    if (trimmed.isEmpty) {
      return optional ? null : emptyError;
    }
    final normalized = trimmed.startsWith('+91')
        ? trimmed.substring(3)
        : (trimmed.startsWith('91') && trimmed.length == 12
            ? trimmed.substring(2)
            : trimmed);
    if (!_indianMobileRegex.hasMatch(normalized)) {
      return invalidError;
    }
    return null;
  }

  static String? password(
    String? value, {
    required String emptyError,
    required String minLengthError,
    int minLength = 8,
  }) {
    if (value == null || value.isEmpty) return emptyError;
    if (value.length < minLength) return minLengthError;
    return null;
  }

  /// Normalizes a 10-digit Indian mobile number to `91XXXXXXXXXX` for WhatsApp links.
  static String normalizeIndianPhoneForWhatsApp(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return digits;
    return digits;
  }
}
