// Domain enumerations shared across the Rent Management application.

enum PropertyType {
  residentialHouse('residential_house'),
  apartment('apartment'),
  building('building'),
  pg('pg'),
  hostel('hostel'),
  commercial('commercial'),
  individualRooms('individual_rooms'),
  other('other');

  const PropertyType(this.dbValue);
  final String dbValue;

  static PropertyType fromDb(String value) => PropertyType.values.firstWhere(
    (e) => e.dbValue == value,
    orElse: () => PropertyType.other,
  );
}

enum RoomType {
  singleOccupancy('single'),
  doubleSharing('double'),
  tripleSharing('triple'),
  multipleSharing('multiple'),
  familyRoom('family'),
  commercialRoom('commercial');

  const RoomType(this.dbValue);
  final String dbValue;

  static RoomType fromDb(String value) => RoomType.values.firstWhere(
    (e) => e.dbValue == value,
    orElse: () => RoomType.singleOccupancy,
  );
}

enum RoomOccupancyStatus {
  vacant,
  partiallyOccupied,
  fullyOccupied,
  maintenance,
}

enum RentPaymentStatus {
  paid,
  unpaid,
  partial,
  overdue,
}

enum PaymentMethod {
  cash('cash'),
  upi('upi'),
  bankTransfer('bank_transfer'),
  other('other');

  const PaymentMethod(this.dbValue);
  final String dbValue;

  static PaymentMethod fromDb(String value) => PaymentMethod.values.firstWhere(
    (e) => e.dbValue == value,
    orElse: () => PaymentMethod.cash,
  );
}

enum IdType {
  aadhaar('aadhaar'),
  panCard('pan_card'),
  voterId('voter_id'),
  drivingLicence('driving_licence'),
  passport('passport'),
  other('other');

  const IdType(this.dbValue);
  final String dbValue;

  static IdType fromDb(String value) => IdType.values.firstWhere(
    (e) => e.dbValue == value,
    orElse: () => IdType.other,
  );
}

enum ExpenseCategory {
  electricity('electricity'),
  water('water'),
  repairs('repairs'),
  maintenance('maintenance'),
  cleaning('cleaning'),
  painting('painting'),
  plumbing('plumbing'),
  security('security'),
  other('other');

  const ExpenseCategory(this.dbValue);
  final String dbValue;

  static ExpenseCategory fromDb(String value) =>
      ExpenseCategory.values.firstWhere(
        (e) => e.dbValue == value,
        orElse: () => ExpenseCategory.other,
      );
}
