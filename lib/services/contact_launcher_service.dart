import 'package:rent_management_app/core/utils/validators.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches Android phone dialer or WhatsApp contact cleanly with zero paid APIs.
abstract final class ContactLauncherService {
  static String normalizeIndianPhone(String raw) =>
      AppValidators.normalizeIndianPhoneForWhatsApp(raw);

  static Future<bool> callNumber(String mobileNumber) async {
    final cleaned = mobileNumber.replaceAll(RegExp(r'[\s\-]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    return launchUrl(uri);
  }

  static Future<bool> openWhatsApp(String mobileNumber) async {
    final waNumber = normalizeIndianPhone(mobileNumber);
    if (waNumber.isEmpty) return false;
    final uri = Uri.parse('https://wa.me/$waNumber');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
