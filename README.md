# Rent Management System (Android)

An offline-first, multilingual (**English**, **Marathi / मराठी**, **Hindi / हिन्दी**) Android application built with **Flutter**, **Riverpod**, **SQLite**, and **Material Design 3** for landlords, PG/hostel owners, apartment owners, and commercial property owners.

## Key Features

- **Offline-First SQLite Storage (18 Normalized Tables)** with versioned migrations and optional idempotent Cloud Firestore sync queue (`firestore.rules` included).
- **Owner Authentication & Isolation**: Local PBKDF2-HMAC-SHA256 login, offline recovery question reset, profile editing, password change, and strict `owner_id` data isolation.
- **Multi-Property Hierarchy**: Properties -> Buildings -> Floors -> Rooms with multi-tenant capacity tracking derived from active `room_allocations`.
- **Tenant Management**: Compressed local profile photos (`flutter_image_compress`), UIDAI-compliant metadata-only IDs (never uploads ID scans; never stores full Aadhaar; AES-GCM encrypts permitted IDs), Call & WhatsApp shortcuts, and permanent tenancy history.
- **Occupancy Lifecycle**: Atomic Check-In, Room Transfer, Check-Out with Final Settlement (`Refund = Deposit Received - Valid Deductions`), and Rejoining.
- **Financial Integrity (Integer Paise)**: Idempotent monthly rent generation with mid-month proration, multiple/partial FIFO or targeted payments, reversal audit trail, and separate Security Deposit ledger.
- **Dashboard, 16 Reports & Offline UTF-8 Exports**: 15 separated KPIs, `fl_chart` visualizations, all 16 filterable reports, offline Devanagari-compatible PDF receipts/reports, `.xlsx` Excel export, and Android share.
- **Local Notifications & Encrypted Backups**: Offline reminder evaluation + custom reminders, plus PBKDF2 + AES-GCM-256 `.rmsbackup` export/restore for phone transfers.

## Documentation

- [Application Architecture](docs/ARCHITECTURE.md)
- [18-Table Database Schema](docs/DATABASE_SCHEMA.md)

## Windows 11 Setup & Development Commands

1. **Verify Flutter & Android Toolchain:**
   ```powershell
   flutter doctor -v
   ```
   If Android SDK licenses are not accepted yet, run:
   ```powershell
   flutter doctor --android-licenses
   ```
2. **Install Dependencies & Generate Localizations:**
   ```powershell
   cd E:\rent_management_app
   flutter pub get
   flutter gen-l10n
   ```
3. **Static Analysis:**
   ```powershell
   flutter analyze
   ```
4. **Run Pure-Dart Unit Tests:**
   ```powershell
   dart test test/phase2_security_and_utils_test.dart test/phase3_property_logic_test.dart test/phase4_tenant_logic_test.dart test/phase5_occupancy_logic_test.dart test/phase6_rent_payment_logic_test.dart test/phase7_reports_export_test.dart test/phase8_sync_backup_notif_test.dart
   ```
5. **Run Full SQLite + On-Device Tests on a Connected Android Phone:**
   ```powershell
   adb devices
   flutter test integration_test/app_test.dart -d <DEVICE_ID>
   ```
   *(If Windows Smart App Control is disabled or excludes `C:\src\flutter\flutter`, you can also run `flutter test` and `dart test test/phase9_e2e_scenarios_test.dart` directly on Windows.)*

## Production Signing & Building the Release APK

1. **Generate an Upload Keystore (keep private, never commit `.jks` or `key.properties`):**
   ```powershell
   keytool -genkey -v -keystore C:\Users\<YOUR_USER>\upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. **Create `android/key.properties`** from `android/key.properties.example`:
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=C:/Users/<YOUR_USER>/upload-keystore.jks
   ```
3. **Build the Release APK:**
   ```powershell
   flutter clean
   flutter pub get
   flutter build apk --release
   ```
   Output APK location:
   `build/app/outputs/flutter-apk/app-release.apk`

4. **Install on a Physical Android Smartphone:**
   - Via USB (`adb`):
     ```powershell
     adb install build\app\outputs\flutter-apk\app-release.apk
     ```
   - Or copy `app-release.apk` to your phone and open it to install (allow "Install unknown apps" when prompted).

## Optional Firebase Setup (Free Spark Tier)

The app works completely offline without Firebase. To enable optional Cloud Firestore synchronization:
1. Create a free Firebase project and enable **Authentication (Email/Password)** and **Cloud Firestore**.
2. Deploy `firestore.rules` to your Firestore database.
3. Place your Android `google-services.json` inside `android/app/` and enable the Google Services plugin in Gradle.
