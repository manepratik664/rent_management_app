# Database Schema Documentation

The Rent Management System uses **SQLite** as its primary offline-first database (`rent_management.db`, schema version `1`) with `PRAGMA foreign_keys = ON`.

## Key Design Invariants

1. **Integer Paise Money Storage**: Every financial column (`*_paise`) stores integer paise (`1 INR = 100 paise`) to prevent floating-point rounding drift.
2. **Strict Owner Isolation**: Every entity table carries an `owner_id` foreign key and index; all repository queries filter by `owner_id = ?`.
3. **Authoritative Occupancy**: Room occupancy is derived exclusively from `room_allocations` where `is_active = 1`.
4. **Immutable Financial Ledger**: Payments (`payments` + `payment_allocations`) and deposits (`deposits` + `deposit_transactions`) are never silently edited or deleted—even after tenant check-out. Corrections use `entry_type = 'reversal'` entries.
5. **No Duplicate Monthly Rent**: `rent_records` enforces `UNIQUE (tenancy_id, billing_month, billing_year)`.
6. **UIDAI & Privacy Compliance**: `tenant_documents` stores text metadata only (no scanned files). For Aadhaar, `encrypted_id_number` is always `NULL` and only masked trailing 4 digits (`XXXX-XXXX-1234`) are stored. Permitted IDs (PAN, Voter ID, Licence, Passport) are AES-GCM-256 encrypted locally.

## Tables (18 Normalized Tables)

| # | Table | Primary Key | Key Relationships & Purpose |
|---|---|---|---|
| 1 | `owners` | `owner_id` | Owner account, PBKDF2 password hash/salt, offline recovery hash, locale, default due day |
| 2 | `properties` | `property_id` | Owned properties (`residential_house`, `apartment`, `building`, `pg`, `hostel`, `commercial`, `individual_rooms`, `other`) |
| 3 | `buildings` | `building_id` | Buildings/wings inside a property (`property_id`) |
| 4 | `floors` | `floor_id` | Floors inside a property/building (`property_id`, optional `building_id`) |
| 5 | `rooms` | `room_id` | Rooms on a floor (`property_id`, `floor_id`), `max_capacity`, default rent/deposit/due day |
| 6 | `tenants` | `tenant_id` | Persistent tenant profile, local compressed `photo_path`, `consent_recorded_at`, address |
| 7 | `tenancies` | `tenancy_id` | Individual stay/rejoin periods (`tenant_id`, `property_id`, `room_id`, `agreed_rent_paise`) |
| 8 | `room_allocations` | `allocation_id` | Authoritative room occupancy history & transfers (`is_active`, `start_date`, `end_date`) |
| 9 | `rent_records` | `rent_id` | Monthly rent bills (`UNIQUE(tenancy_id, billing_month, billing_year)`, `is_prorated`) |
| 10 | `payments` | `payment_id` | Immutable rent payment & reversal transactions (`receipt_number`, `entry_type`, `related_payment_id`) |
| 11 | `payment_allocations` | `allocation_id` | Links `payments` -> `rent_records` so partial/multiple payments never double-count |
| 12 | `deposits` | `deposit_id` | Security deposit account separate from monthly rent income |
| 13 | `deposit_transactions` | `txn_id` | Deposit receipts, deductions, refunds, and adjustments |
| 14 | `settlements` | `settlement_id` | Final checkout statement (`deposit_received_paise - deduction_paise = refund_amount_paise`) |
| 15 | `expenses` | `expense_id` | Property and optional room expenses by category |
| 16 | `tenant_documents` | `doc_id` | Metadata-only ID records (`masked_id_number`, AES-GCM `encrypted_id_number` when non-Aadhaar) |
| 17 | `notifications` | `notification_id` | Rent due/overdue/expiry alerts and custom owner reminders |
| 18 | `sync_queue` | `queue_id` | Offline-first idempotent queue (`idempotency_key`, `status`, `retry_count`) |

DDL and indexes are defined in `lib/database/local/db_schema.dart`, and sequential migrations live in `lib/database/local/app_database.dart`.
