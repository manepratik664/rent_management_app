# Application Architecture

## Layered Feature-First Structure

- **`lib/core/`**: Cross-cutting constants (`app_enums.dart`), Material Design 3 theme (`app_theme.dart`), 5-tab navigation shell (`app_shell.dart`), localization state (`locale_provider.dart`), PBKDF2/AES-GCM security (`password_hasher.dart`, `crypto_service.dart`, `flutter_secure_key_value_store.dart`), integer-paise formatting (`money_utils.dart`), and validators (`validators.dart`).
- **`lib/models/`**: Immutable pure-Dart domain models (`OwnerModel`, `PropertyModel`, `BuildingModel`, `FloorModel`, `RoomModel`, `TenantModel`, `TenantDocumentModel`, `TenancyModel`, `RoomAllocationModel`, `RentRecordModel`, `PaymentModel`, `PaymentAllocationModel`, `DepositModel`, `SettlementModel`, `ExpenseModel`, `NotificationModel`, `SyncQueueItem`).
- **`lib/database/`**:
  - `local/`: `db_schema.dart`, `app_database.dart` (foreign keys + versioned migrations), `database_providers.dart`
  - `sync/`: `sync_service.dart` (pure-Dart idempotent retryable queue processor)
  - `remote/`: `firestore_sync_backend.dart` (optional Firebase Cloud Firestore integration)
- **`lib/features/`**: Feature-isolated data repositories, Riverpod `Notifier`/`FutureProvider` controllers, and Material 3 screens for Authentication, Dashboard, Properties/Buildings/Floors/Rooms, Tenants, Check-In, Check-Out, Room Transfer, Rent & Payments, Deposits, Expenses, 16 Reports, PDF Receipts, Notifications, Encrypted Backup/Restore, and Settings.
- **`lib/services/`**: `TenantPhotoService` (camera/gallery compression into private storage), `ContactLauncherService` (zero-cost `tel:` / `wa.me` launch), `PdfExportService`, `ExcelExportService`, `ExportPlatformHelper` (bundled offline `NotoSans` + `NotoSansDevanagari` fonts), `LocalNotificationService`, and `BackupService` (PBKDF2 + AES-GCM-256).
- **`lib/l10n/`**: English (`app_en.arb`), Marathi (`app_mr.arb`), and Hindi (`app_hi.arb`) ARB translations.

## Offline-First & Zero-Cost Design

- All core workflows (owner login, property/room setup, tenant registration, photo capture, check-in/out/transfer, rent generation, multi/partial payments, deposits, expenses, dashboard charts, 16 reports, PDF/Excel exports, and encrypted backups) run **100% offline** with zero paid APIs.
- Cloud sync (`FirestoreSyncBackend`) activates only if the owner configures Firebase (`google-services.json`); security is enforced via `firestore.rules`.
