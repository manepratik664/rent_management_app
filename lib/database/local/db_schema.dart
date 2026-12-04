/// Normalized 18-table SQLite schema and indexes for the Rent Management System.
abstract final class DbSchema {
  static const List<String> createTableStatements = <String>[
    // 1. owners
    '''
    CREATE TABLE owners (
      owner_id TEXT PRIMARY KEY,
      full_name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      password_salt TEXT NOT NULL,
      recovery_question TEXT,
      recovery_answer_hash TEXT,
      recovery_answer_salt TEXT,
      firebase_uid TEXT,
      phone TEXT,
      preferred_locale TEXT NOT NULL DEFAULT 'en',
      currency_code TEXT NOT NULL DEFAULT 'INR',
      default_due_day INTEGER NOT NULL DEFAULT 5 CHECK (default_due_day BETWEEN 1 AND 28),
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    )
    ''',

    // 2. properties
    '''
    CREATE TABLE properties (
      property_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      name TEXT NOT NULL,
      property_type TEXT NOT NULL,
      address TEXT NOT NULL,
      city TEXT NOT NULL,
      state TEXT NOT NULL,
      pin_code TEXT NOT NULL,
      description TEXT,
      buildings_count INTEGER NOT NULL DEFAULT 1 CHECK (buildings_count >= 1),
      floors_count INTEGER NOT NULL DEFAULT 1 CHECK (floors_count >= 1),
      contact_details TEXT,
      status TEXT NOT NULL DEFAULT 'active',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      archived_at INTEGER,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 3. buildings
    '''
    CREATE TABLE buildings (
      building_id TEXT PRIMARY KEY,
      property_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      name TEXT NOT NULL,
      total_floors INTEGER NOT NULL DEFAULT 1 CHECK (total_floors >= 1),
      description TEXT,
      status TEXT NOT NULL DEFAULT 'active',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      archived_at INTEGER,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 4. floors
    '''
    CREATE TABLE floors (
      floor_id TEXT PRIMARY KEY,
      property_id TEXT NOT NULL,
      building_id TEXT,
      owner_id TEXT NOT NULL,
      floor_name TEXT NOT NULL,
      floor_number INTEGER NOT NULL DEFAULT 0,
      description TEXT,
      total_rooms INTEGER NOT NULL DEFAULT 0 CHECK (total_rooms >= 0),
      status TEXT NOT NULL DEFAULT 'active',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      archived_at INTEGER,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (building_id) REFERENCES buildings(building_id) ON DELETE SET NULL,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 5. rooms
    '''
    CREATE TABLE rooms (
      room_id TEXT PRIMARY KEY,
      property_id TEXT NOT NULL,
      floor_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      room_number TEXT NOT NULL,
      room_name TEXT,
      room_type TEXT NOT NULL,
      max_capacity INTEGER NOT NULL DEFAULT 1 CHECK (max_capacity >= 1),
      default_rent_paise INTEGER NOT NULL DEFAULT 0 CHECK (default_rent_paise >= 0),
      default_deposit_paise INTEGER NOT NULL DEFAULT 0 CHECK (default_deposit_paise >= 0),
      default_due_day INTEGER NOT NULL DEFAULT 5 CHECK (default_due_day BETWEEN 1 AND 28),
      manual_status TEXT NOT NULL DEFAULT 'normal',
      description TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      archived_at INTEGER,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (floor_id) REFERENCES floors(floor_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 6. tenants
    '''
    CREATE TABLE tenants (
      tenant_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      full_name TEXT NOT NULL,
      mobile_number TEXT NOT NULL,
      alternate_mobile TEXT,
      emergency_contact TEXT,
      dob TEXT,
      gender TEXT,
      photo_path TEXT,
      consent_recorded_at INTEGER,
      residential_address TEXT NOT NULL,
      city TEXT NOT NULL,
      state TEXT NOT NULL,
      pin_code TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      archived_at INTEGER,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 7. tenancies
    '''
    CREATE TABLE tenancies (
      tenancy_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      building_id TEXT,
      floor_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      joining_date INTEGER NOT NULL,
      checkout_date INTEGER,
      agreed_rent_paise INTEGER NOT NULL CHECK (agreed_rent_paise >= 0),
      agreed_deposit_paise INTEGER NOT NULL DEFAULT 0 CHECK (agreed_deposit_paise >= 0),
      rent_due_day INTEGER NOT NULL DEFAULT 5 CHECK (rent_due_day BETWEEN 1 AND 28),
      agreement_notes TEXT,
      agreement_expiry_date INTEGER,
      status TEXT NOT NULL DEFAULT 'active',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (building_id) REFERENCES buildings(building_id) ON DELETE SET NULL,
      FOREIGN KEY (floor_id) REFERENCES floors(floor_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT
    )
    ''',

    // 8. room_allocations (authoritative source of occupancy)
    '''
    CREATE TABLE room_allocations (
      allocation_id TEXT PRIMARY KEY,
      tenancy_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      start_date INTEGER NOT NULL,
      end_date INTEGER,
      rent_paise INTEGER NOT NULL CHECK (rent_paise >= 0),
      transfer_reason TEXT,
      is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 9. rent_records
    '''
    CREATE TABLE rent_records (
      rent_id TEXT PRIMARY KEY,
      tenancy_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      billing_month INTEGER NOT NULL CHECK (billing_month BETWEEN 1 AND 12),
      billing_year INTEGER NOT NULL CHECK (billing_year >= 2000),
      expected_amount_paise INTEGER NOT NULL CHECK (expected_amount_paise >= 0),
      due_date INTEGER NOT NULL,
      is_prorated INTEGER NOT NULL DEFAULT 0 CHECK (is_prorated IN (0, 1)),
      notes TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      UNIQUE (tenancy_id, billing_month, billing_year),
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 10. payments (immutable financial transactions)
    '''
    CREATE TABLE payments (
      payment_id TEXT PRIMARY KEY,
      tenancy_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      amount_paise INTEGER NOT NULL,
      payment_date INTEGER NOT NULL,
      payment_month INTEGER NOT NULL CHECK (payment_month BETWEEN 1 AND 12),
      payment_year INTEGER NOT NULL CHECK (payment_year >= 2000),
      payment_method TEXT NOT NULL,
      transaction_ref TEXT,
      entry_type TEXT NOT NULL DEFAULT 'payment',
      related_payment_id TEXT,
      receipt_number TEXT NOT NULL,
      notes TEXT,
      created_at INTEGER NOT NULL,
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 11. payment_allocations
    '''
    CREATE TABLE payment_allocations (
      allocation_id TEXT PRIMARY KEY,
      payment_id TEXT NOT NULL,
      rent_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      allocated_amount_paise INTEGER NOT NULL,
      created_at INTEGER NOT NULL,
      FOREIGN KEY (payment_id) REFERENCES payments(payment_id) ON DELETE RESTRICT,
      FOREIGN KEY (rent_id) REFERENCES rent_records(rent_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 12. deposits
    '''
    CREATE TABLE deposits (
      deposit_id TEXT PRIMARY KEY,
      tenancy_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      expected_amount_paise INTEGER NOT NULL DEFAULT 0 CHECK (expected_amount_paise >= 0),
      received_amount_paise INTEGER NOT NULL DEFAULT 0 CHECK (received_amount_paise >= 0),
      refunded_amount_paise INTEGER NOT NULL DEFAULT 0 CHECK (refunded_amount_paise >= 0),
      deducted_amount_paise INTEGER NOT NULL DEFAULT 0 CHECK (deducted_amount_paise >= 0),
      status TEXT NOT NULL DEFAULT 'pending',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 13. deposit_transactions
    '''
    CREATE TABLE deposit_transactions (
      txn_id TEXT PRIMARY KEY,
      deposit_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      txn_type TEXT NOT NULL,
      amount_paise INTEGER NOT NULL CHECK (amount_paise >= 0),
      txn_date INTEGER NOT NULL,
      payment_method TEXT NOT NULL,
      reason TEXT,
      notes TEXT,
      created_at INTEGER NOT NULL,
      FOREIGN KEY (deposit_id) REFERENCES deposits(deposit_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 14. settlements
    '''
    CREATE TABLE settlements (
      settlement_id TEXT PRIMARY KEY,
      tenancy_id TEXT NOT NULL,
      tenant_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      checkout_date INTEGER NOT NULL,
      leave_reason TEXT,
      pending_rent_paise INTEGER NOT NULL DEFAULT 0,
      deposit_received_paise INTEGER NOT NULL DEFAULT 0,
      deduction_paise INTEGER NOT NULL DEFAULT 0,
      deduction_reason TEXT,
      refund_amount_paise INTEGER NOT NULL DEFAULT 0,
      refund_date INTEGER,
      refund_method TEXT,
      status TEXT NOT NULL DEFAULT 'settled',
      created_at INTEGER NOT NULL,
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 15. expenses
    '''
    CREATE TABLE expenses (
      expense_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      property_id TEXT NOT NULL,
      room_id TEXT,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      amount_paise INTEGER NOT NULL CHECK (amount_paise >= 0),
      expense_date INTEGER NOT NULL,
      payment_method TEXT NOT NULL,
      description TEXT,
      notes TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT,
      FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE RESTRICT,
      FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE SET NULL
    )
    ''',

    // 16. tenant_documents (identification metadata only — NO document scans/images)
    '''
    CREATE TABLE tenant_documents (
      doc_id TEXT PRIMARY KEY,
      tenant_id TEXT NOT NULL,
      owner_id TEXT NOT NULL,
      id_type TEXT NOT NULL,
      encrypted_id_number TEXT,
      masked_id_number TEXT NOT NULL,
      verification_status TEXT NOT NULL DEFAULT 'unverified',
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id) ON DELETE RESTRICT,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',

    // 17. notifications
    '''
    CREATE TABLE notifications (
      notification_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      tenancy_id TEXT,
      type TEXT NOT NULL,
      title TEXT NOT NULL,
      body TEXT NOT NULL,
      scheduled_at INTEGER NOT NULL,
      is_read INTEGER NOT NULL DEFAULT 0 CHECK (is_read IN (0, 1)),
      is_dismissed INTEGER NOT NULL DEFAULT 0 CHECK (is_dismissed IN (0, 1)),
      created_at INTEGER NOT NULL,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT,
      FOREIGN KEY (tenancy_id) REFERENCES tenancies(tenancy_id) ON DELETE SET NULL
    )
    ''',

    // 18. sync_queue
    '''
    CREATE TABLE sync_queue (
      queue_id TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL,
      entity_type TEXT NOT NULL,
      entity_id TEXT NOT NULL,
      operation TEXT NOT NULL,
      payload_json TEXT NOT NULL,
      idempotency_key TEXT NOT NULL UNIQUE,
      status TEXT NOT NULL DEFAULT 'pending',
      retry_count INTEGER NOT NULL DEFAULT 0,
      last_error TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      FOREIGN KEY (owner_id) REFERENCES owners(owner_id) ON DELETE RESTRICT
    )
    ''',
  ];

  static const List<String> createIndexStatements = <String>[
    'CREATE INDEX idx_properties_owner ON properties(owner_id, status)',
    'CREATE INDEX idx_buildings_property ON buildings(owner_id, property_id)',
    'CREATE INDEX idx_floors_property ON floors(owner_id, property_id)',
    'CREATE INDEX idx_rooms_property_floor ON rooms(owner_id, property_id, floor_id)',
    'CREATE INDEX idx_tenants_owner_name ON tenants(owner_id, full_name)',
    'CREATE INDEX idx_tenants_owner_mobile ON tenants(owner_id, mobile_number)',
    'CREATE INDEX idx_tenancies_owner_status ON tenancies(owner_id, status, room_id)',
    'CREATE INDEX idx_room_allocations_active ON room_allocations(room_id, is_active)',
    'CREATE INDEX idx_room_allocations_tenancy ON room_allocations(tenancy_id, is_active)',
    'CREATE INDEX idx_rent_records_period ON rent_records(owner_id, billing_year, billing_month)',
    'CREATE INDEX idx_rent_records_tenancy ON rent_records(tenancy_id, billing_year, billing_month)',
    'CREATE INDEX idx_payments_owner_date ON payments(owner_id, payment_year, payment_month)',
    'CREATE INDEX idx_payments_tenancy ON payments(tenancy_id, payment_date)',
    'CREATE INDEX idx_payment_allocations_rent ON payment_allocations(rent_id)',
    'CREATE INDEX idx_payment_allocations_payment ON payment_allocations(payment_id)',
    'CREATE INDEX idx_deposits_tenancy ON deposits(owner_id, tenancy_id)',
    'CREATE INDEX idx_deposit_txns_deposit ON deposit_transactions(deposit_id)',
    'CREATE INDEX idx_settlements_owner ON settlements(owner_id, tenancy_id)',
    'CREATE INDEX idx_expenses_owner_date ON expenses(owner_id, property_id, expense_date)',
    'CREATE INDEX idx_tenant_docs_tenant ON tenant_documents(owner_id, tenant_id)',
    'CREATE INDEX idx_notifications_owner ON notifications(owner_id, is_read, scheduled_at)',
    'CREATE INDEX idx_sync_queue_status ON sync_queue(owner_id, status, created_at)',
  ];
}
