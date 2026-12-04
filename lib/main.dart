import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rent_management_app/app.dart';
import 'package:rent_management_app/core/localization/locale_provider.dart';
import 'package:rent_management_app/database/remote/firestore_sync_backend.dart';
import 'package:rent_management_app/services/local_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Initialize optional Firebase (gracefully skipped when google-services.json is absent)
  // and offline local notifications.
  await FirestoreSyncBackend.tryInitializeFirebase();
  await LocalNotificationService.instance.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const RentManagementApp(),
    ),
  );
}
