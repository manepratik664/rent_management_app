// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rent Management System';

  @override
  String get welcomeTitle => 'Welcome to Rent Management';

  @override
  String get welcomeSubtitle =>
      'Manage properties, rooms, tenants, rent, deposits, and reports completely offline.';

  @override
  String get chooseLanguagePrompt => 'Choose your preferred language';

  @override
  String get continueButton => 'Continue';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProperties => 'Properties';

  @override
  String get navTenants => 'Tenants';

  @override
  String get navPayments => 'Payments';

  @override
  String get navReports => 'Reports';

  @override
  String get menuExpenses => 'Expenses';

  @override
  String get menuDeposits => 'Security Deposits';

  @override
  String get menuCheckIn => 'Tenant Check-In';

  @override
  String get menuCheckOut => 'Tenant Check-Out';

  @override
  String get menuRoomTransfer => 'Room Transfer';

  @override
  String get menuBackup => 'Backup & Restore';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuOwnerProfile => 'Owner Profile';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageSetting => 'Application Language';

  @override
  String get currencySetting => 'Currency';

  @override
  String get currencyInr => 'Indian Rupee (INR ₹)';

  @override
  String get defaultDueDateSetting => 'Default Rent Due Date';

  @override
  String get notificationsSetting => 'Notification Preferences';

  @override
  String get backupSetting => 'Backup & Restore';

  @override
  String get privacySetting => 'Privacy & Security';

  @override
  String get aboutSetting => 'About Application';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी (Marathi)';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageSavedMessage =>
      'Language updated. Existing data remains unchanged.';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusVacant => 'Vacant';

  @override
  String get statusPartiallyOccupied => 'Partially Occupied';

  @override
  String get statusFullyOccupied => 'Fully Occupied';

  @override
  String get statusMaintenance => 'Maintenance';

  @override
  String get dashboardSummaryTitle => 'Business Overview';

  @override
  String get kpiProperties => 'Properties';

  @override
  String get kpiRooms => 'Rooms';

  @override
  String get kpiTenants => 'Active Tenants';

  @override
  String get kpiExpectedRent => 'Expected Rent';

  @override
  String get kpiCollectedRent => 'Collected Rent';

  @override
  String get kpiPendingRent => 'Pending Rent';

  @override
  String get kpiPreviousOutstanding => 'Previous Outstanding';

  @override
  String get kpiTotalOutstanding => 'Total Outstanding';

  @override
  String get kpiDepositsHeld => 'Deposits Held';

  @override
  String get kpiTotalExpenses => 'Total Expenses';

  @override
  String get emptyPropertiesTitle => 'No properties added yet';

  @override
  String get emptyPropertiesSubtitle =>
      'Add your first house, apartment, PG, hostel, or commercial building to get started.';

  @override
  String get emptyTenantsTitle => 'No tenants registered yet';

  @override
  String get emptyTenantsSubtitle =>
      'Register tenants and assign them to rooms with independent rent tracking.';

  @override
  String get emptyPaymentsTitle => 'No payments recorded yet';

  @override
  String get emptyPaymentsSubtitle =>
      'Record Cash, UPI, or Bank Transfer rent payments here.';

  @override
  String get emptyReportsTitle => 'Reports ready once data is added';

  @override
  String get emptyReportsSubtitle =>
      'Monthly, yearly, tenant-wise, deposit, and PDF/Excel reports will appear here.';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionSearch => 'Search';

  @override
  String get offlineBadge => 'Offline-First SQLite Storage Active';

  @override
  String get authLoginTitle => 'Owner Sign In';

  @override
  String get authLoginSubtitle =>
      'Sign in to manage your properties, rooms, tenants, and rent records.';

  @override
  String get authRegisterTitle => 'Create Owner Account';

  @override
  String get authRegisterSubtitle =>
      'Each owner account keeps property and financial records isolated on this device.';

  @override
  String get authForgotPasswordTitle => 'Reset Password';

  @override
  String get authEmailLabel => 'Email Address';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authConfirmPasswordLabel => 'Confirm Password';

  @override
  String get authFullNameLabel => 'Full Name';

  @override
  String get authPhoneLabel => 'Mobile Number (Optional)';

  @override
  String get authRecoveryQuestionLabel => 'Offline Recovery Question';

  @override
  String get authRecoveryAnswerLabel => 'Recovery Answer';

  @override
  String get authRecoveryHint =>
      'Used to reset your password offline without paid SMS.';

  @override
  String get authSignInButton => 'Sign In';

  @override
  String get authCreateAccountButton => 'Create Account';

  @override
  String get authForgotPasswordLink => 'Forgot Password?';

  @override
  String get authNoAccountPrompt => 'New owner? Create an account';

  @override
  String get authHasAccountPrompt => 'Already registered? Sign in';

  @override
  String get authFindAccountButton => 'Find Account';

  @override
  String get authResetPasswordButton => 'Reset Password';

  @override
  String get authNewPasswordLabel => 'New Password';

  @override
  String get authCurrentPasswordLabel => 'Current Password';

  @override
  String get authChangePasswordTitle => 'Change Password';

  @override
  String get authLogoutButton => 'Log Out';

  @override
  String get authLogoutConfirmTitle => 'Log out?';

  @override
  String get authLogoutConfirmBody =>
      'Your local offline records remain safely stored on this device.';

  @override
  String get authProfileUpdated => 'Owner profile updated.';

  @override
  String get authPasswordChanged => 'Password updated successfully.';

  @override
  String get authPasswordResetSuccess =>
      'Password reset successfully. Please sign in.';

  @override
  String get valRequired => 'This field is required';

  @override
  String get valEmailEmpty => 'Please enter your email address';

  @override
  String get valEmailInvalid => 'Please enter a valid email address';

  @override
  String get valMobileEmpty => 'Please enter mobile number';

  @override
  String get valMobileInvalid => 'Enter a valid 10-digit Indian mobile number';

  @override
  String get valPasswordEmpty => 'Please enter a password';

  @override
  String get valPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get valPasswordsMismatch => 'Passwords do not match';

  @override
  String get errEmailExists => 'An account with this email already exists.';

  @override
  String get errInvalidCredentials => 'Invalid email or password.';

  @override
  String get errOwnerNotFound => 'No owner account found with this email.';

  @override
  String get errRecoveryNotConfigured =>
      'Offline recovery question was not set for this account.';

  @override
  String get errInvalidRecoveryAnswer => 'Recovery answer does not match.';

  @override
  String get errWrongCurrentPassword => 'Current password is incorrect.';

  @override
  String get propTypeHouse => 'Residential House';

  @override
  String get propTypeApartment => 'Apartment';

  @override
  String get propTypeBuilding => 'Building';

  @override
  String get propTypePg => 'PG';

  @override
  String get propTypeHostel => 'Hostel';

  @override
  String get propTypeCommercial => 'Commercial Property';

  @override
  String get propTypeIndividualRooms => 'Individual Rooms';

  @override
  String get propTypeOther => 'Other';

  @override
  String get roomTypeSingle => 'Single Occupancy';

  @override
  String get roomTypeDouble => 'Double Sharing';

  @override
  String get roomTypeTriple => 'Triple Sharing';

  @override
  String get roomTypeMultiple => 'Multiple Sharing';

  @override
  String get roomTypeFamily => 'Family Room';

  @override
  String get roomTypeCommercial => 'Commercial Room';

  @override
  String get propAddTitle => 'Add Property';

  @override
  String get propEditTitle => 'Edit Property';

  @override
  String get propNameLabel => 'Property Name';

  @override
  String get propTypeLabel => 'Property Type';

  @override
  String get propAddressLabel => 'Address';

  @override
  String get propCityLabel => 'City';

  @override
  String get propStateLabel => 'State';

  @override
  String get propPinCodeLabel => 'PIN Code';

  @override
  String get propDescriptionLabel => 'Description (Optional)';

  @override
  String get propBuildingsCountLabel => 'Number of Buildings';

  @override
  String get propFloorsCountLabel => 'Number of Floors';

  @override
  String get propContactLabel => 'Property Contact Details (Optional)';

  @override
  String get propShowArchived => 'Show Archived';

  @override
  String get propArchivedBadge => 'Archived';

  @override
  String get propArchiveAction => 'Archive Property';

  @override
  String get propUnarchiveAction => 'Restore Property';

  @override
  String get propDeleteAction => 'Delete Property';

  @override
  String get propDeleteConfirmTitle => 'Delete property permanently?';

  @override
  String get propDeleteConfirmBody =>
      'This can only succeed when no rooms, tenants, or financial records depend on this property.';

  @override
  String get propArchiveConfirmTitle => 'Archive property?';

  @override
  String get propArchiveConfirmBody =>
      'Archived properties remain hidden from active lists while preserving all history.';

  @override
  String get buildingAddTitle => 'Add Building';

  @override
  String get buildingEditTitle => 'Edit Building';

  @override
  String get buildingNameLabel => 'Building Name';

  @override
  String get buildingsSectionTitle => 'Buildings';

  @override
  String get floorAddTitle => 'Add Floor';

  @override
  String get floorEditTitle => 'Edit Floor';

  @override
  String get floorNameLabel => 'Floor Name (e.g. Ground Floor)';

  @override
  String get floorNumberLabel => 'Floor Number';

  @override
  String get floorsSectionTitle => 'Floors';

  @override
  String get defaultGroundFloorName => 'Ground Floor';

  @override
  String get roomAddTitle => 'Add Room';

  @override
  String get roomEditTitle => 'Edit Room';

  @override
  String get roomNumberLabel => 'Room Number';

  @override
  String get roomNameLabel => 'Room Name (Optional)';

  @override
  String get roomTypeLabel => 'Room Type';

  @override
  String get roomCapacityLabel => 'Max Occupancy Capacity';

  @override
  String get roomMonthlyRentLabel => 'Default Monthly Rent (₹)';

  @override
  String get roomDepositLabel => 'Default Security Deposit (₹)';

  @override
  String get roomDueDayLabel => 'Due Day of Month (1–28)';

  @override
  String get roomMaintenanceToggle => 'Under Maintenance';

  @override
  String get roomsSectionTitle => 'Rooms';

  @override
  String roomOccupancySummary(int occupied, int capacity) {
    return '$occupied / $capacity occupied';
  }

  @override
  String get roomCurrentOccupantsTitle => 'Current Occupants';

  @override
  String get roomNoOccupants =>
      'No active tenants currently assigned to this room.';

  @override
  String get roomDeleteConfirmTitle => 'Delete room?';

  @override
  String get roomDeleteConfirmBody =>
      'Only unused rooms with no rental history can be deleted.';

  @override
  String get valInvalidPin => 'Enter a valid 6-digit PIN code';

  @override
  String get valInvalidAmount => 'Enter a valid non-negative amount';

  @override
  String get valPositiveInt => 'Enter a whole number of 1 or more';

  @override
  String get valDueDayRange => 'Due day must be between 1 and 28';

  @override
  String get errPropActiveTenantsArchive =>
      'Cannot archive property while active tenants occupy its rooms.';

  @override
  String get errCannotDeleteDependencies =>
      'Cannot delete: linked rooms, tenancies, or financial records exist. Archive it instead.';

  @override
  String get errCapacityBelowOccupancy =>
      'Maximum capacity cannot be less than currently occupied beds/slots.';

  @override
  String get errDuplicateRoomNumber =>
      'A room with this room number already exists in this property.';

  @override
  String get tenantRegisterTitle => 'Register Tenant';

  @override
  String get tenantEditTitle => 'Edit Tenant';

  @override
  String get tenantProfileTitle => 'Tenant Profile';

  @override
  String get tenantFilterAll => 'All';

  @override
  String get tenantFilterActive => 'Active';

  @override
  String get tenantFilterPrevious => 'Previous';

  @override
  String get tenantFilterProperty => 'All Properties';

  @override
  String get tenantFilterRoom => 'All Rooms';

  @override
  String get tenantPhotoLabel => 'Profile Photo (Not ID Document)';

  @override
  String get tenantTakePhoto => 'Take Photo';

  @override
  String get tenantChooseGallery => 'Gallery';

  @override
  String get tenantRemovePhoto => 'Remove';

  @override
  String get tenantAltMobileLabel => 'Alternate Mobile (Optional)';

  @override
  String get tenantEmergencyContactLabel => 'Emergency Contact (Optional)';

  @override
  String get tenantDobLabel => 'Date of Birth (Optional)';

  @override
  String get tenantGenderLabel => 'Gender (Optional)';

  @override
  String get tenantAddressLabel => 'Residential Address';

  @override
  String get tenantIdSectionTitle => 'Identification Metadata (Text Only)';

  @override
  String get tenantIdTypeLabel => 'ID Document Type';

  @override
  String get tenantIdNumberLabel => 'Identification Number';

  @override
  String get tenantIdVerifiedLabel => 'Verified';

  @override
  String get tenantIdUnverifiedLabel => 'Unverified';

  @override
  String get tenantAadhaarNotice =>
      'UIDAI privacy: Only the last 4 digits are kept as a masked reference (XXXX-XXXX-1234). Never upload ID scans.';

  @override
  String get tenantConsentLabel =>
      'Tenant consented to profile photo & personal information storage for rental management.';

  @override
  String get tenantConsentRequired =>
      'Please confirm tenant consent before saving.';

  @override
  String get tenantAssignRoomToggle => 'Assign Room / Check-In Now';

  @override
  String get tenantJoiningDateLabel => 'Date of Joining';

  @override
  String get tenantAgreedRentLabel => 'Monthly Rent (₹)';

  @override
  String get tenantAgreedDepositLabel => 'Security Deposit (₹)';

  @override
  String get tenantCallAction => 'Call';

  @override
  String get tenantWhatsAppAction => 'WhatsApp';

  @override
  String get tenantHistoryTitle => 'Tenancy History';

  @override
  String get tenantNoHistory => 'No room tenancies recorded yet.';

  @override
  String get tenantRevealId => 'Show Full ID';

  @override
  String get tenantHideId => 'Mask ID';

  @override
  String get tenantActiveBadge => 'Active';

  @override
  String get tenantPastBadge => 'Previous';

  @override
  String get tenantMonthlyLabel => 'Rent';

  @override
  String get tenantReceivedLabel => 'Received';

  @override
  String get tenantPendingLabel => 'Pending';

  @override
  String get idTypeAadhaar => 'Aadhaar (Masked Ref Only)';

  @override
  String get idTypePan => 'PAN Card';

  @override
  String get idTypeVoterId => 'Voter ID';

  @override
  String get idTypeDrivingLicence => 'Driving Licence';

  @override
  String get idTypePassport => 'Passport';

  @override
  String get idTypeOther => 'Other Permitted ID';

  @override
  String get errRoomMaintenance => 'This room is currently under maintenance.';

  @override
  String get errRoomFull => 'This room has reached maximum occupancy capacity.';

  @override
  String get errTenantAlreadyActive =>
      'This tenant already has an active tenancy.';

  @override
  String get errCameraDenied =>
      'Camera permission is required to take a profile photo.';

  @override
  String get checkInSelectTenant => 'Select Tenant (New or Rejoining)';

  @override
  String get checkInNoEligibleTenants =>
      'No unassigned tenants available. Register a tenant first.';

  @override
  String get checkInSelectRoom => 'Select Property & Room';

  @override
  String get checkInDepositPaidNow => 'Deposit Received Now (₹)';

  @override
  String get checkInAgreementNotes => 'Agreement Notes (Optional)';

  @override
  String get checkInSuccess => 'Tenant checked in successfully.';

  @override
  String get checkInRejoinAction => 'Check In / Rejoin';

  @override
  String get checkOutSelectTenancy => 'Select Active Tenant';

  @override
  String get checkOutNoActiveTenancies =>
      'No active tenancies available to check out.';

  @override
  String get checkOutDateLabel => 'Check-Out Date';

  @override
  String get checkOutReasonLabel => 'Reason for Leaving (Optional)';

  @override
  String get checkOutPendingRentLabel => 'Pending Rent';

  @override
  String get checkOutDepositHeldLabel => 'Security Deposit Received';

  @override
  String get checkOutDeductionsLabel => 'Valid Deductions (₹)';

  @override
  String get checkOutDeductionReasonLabel => 'Deduction Reason (Optional)';

  @override
  String get checkOutRefundAmountLabel => 'Refund Amount';

  @override
  String get checkOutRefundDateLabel => 'Refund Date';

  @override
  String get checkOutRefundMethodLabel => 'Refund Payment Method';

  @override
  String get checkOutConfirmButton => 'Complete Check-Out & Settlement';

  @override
  String get checkOutSuccess =>
      'Check-out completed. Rental & payment history preserved.';

  @override
  String get transferOldRoomLabel => 'Current Room';

  @override
  String get transferNewRoomLabel => 'New Property & Room';

  @override
  String get transferDateLabel => 'Transfer Date';

  @override
  String get transferNewRentLabel => 'New Monthly Rent (₹)';

  @override
  String get transferReasonLabel => 'Reason for Transfer (Optional)';

  @override
  String get transferConfirmButton => 'Transfer Room';

  @override
  String get transferSuccess => 'Room transferred successfully.';

  @override
  String get payMethodCash => 'Cash';

  @override
  String get payMethodUpi => 'UPI';

  @override
  String get payMethodBank => 'Bank Transfer';

  @override
  String get payMethodOther => 'Other';

  @override
  String get errSameRoomTransfer =>
      'Select a different room from the tenant\'s current room.';

  @override
  String get errAlreadyCheckedOut => 'This tenancy is already closed.';

  @override
  String get rentGenerateButton => 'Generate Rent';

  @override
  String get rentProrateOption => 'Prorate mid-month join / check-out';

  @override
  String rentGeneratedCount(int count) {
    return '$count monthly rent records generated.';
  }

  @override
  String get rentDuesTab => 'Monthly Dues';

  @override
  String get paymentHistoryTab => 'Payment History';

  @override
  String get paymentRecordTitle => 'Record Payment';

  @override
  String get paymentAmountLabel => 'Amount Received (₹)';

  @override
  String get paymentDateLabel => 'Payment Date';

  @override
  String get paymentMethodLabel => 'Payment Method';

  @override
  String get paymentReferenceLabel => 'Transaction Ref / UPI ID (Optional)';

  @override
  String get paymentNotesLabel => 'Notes (Optional)';

  @override
  String get paymentTargetRentLabel => 'Allocate To';

  @override
  String get paymentAutoFifoOption =>
      'Auto-allocate oldest unpaid bills (FIFO)';

  @override
  String get paymentRecordedSuccess => 'Payment recorded successfully.';

  @override
  String get paymentReverseAction => 'Reverse';

  @override
  String get paymentReverseConfirmTitle => 'Reverse this payment?';

  @override
  String get paymentReverseConfirmBody =>
      'This creates a reversal entry and restores the pending rent balance without deleting history.';

  @override
  String get paymentReversalReasonLabel => 'Reason for Reversal';

  @override
  String get paymentReversedSuccess => 'Payment reversal recorded.';

  @override
  String get paymentReversedBadge => 'Reversed';

  @override
  String get paymentReversalEntryBadge => 'Reversal';

  @override
  String get payNowButton => 'Pay';

  @override
  String get rentProratedBadge => 'Prorated';

  @override
  String get rentDueDateLabel => 'Due';

  @override
  String get depositExpectedLabel => 'Expected';

  @override
  String get depositReceivedLabel => 'Received';

  @override
  String get depositHeldLabel => 'Held Balance';

  @override
  String get depositRefundedLabel => 'Refunded';

  @override
  String get depositDeductedLabel => 'Deducted';

  @override
  String get depositRecordTxnButton => 'Record Deposit Entry';

  @override
  String get depositTxnTypeReceived => 'Received';

  @override
  String get depositTxnTypeDeduction => 'Deduction';

  @override
  String get depositTxnTypeRefund => 'Refund';

  @override
  String get depositEmptyTitle => 'No security deposits yet';

  @override
  String get depositEmptySubtitle =>
      'Security deposit ledgers are created automatically when tenants check in.';

  @override
  String get errExceedsPendingRent =>
      'Payment amount exceeds total pending rent for this tenancy.';

  @override
  String get errNoPendingRent =>
      'No pending rent records found to allocate this payment.';

  @override
  String get errAlreadyReversed => 'This payment has already been reversed.';

  @override
  String get kpiBuildings => 'Buildings';

  @override
  String get kpiFloors => 'Floors';

  @override
  String get kpiTotalCapacity => 'Total Capacity';

  @override
  String get kpiOccupiedRooms => 'Occupied Rooms';

  @override
  String get kpiVacantRooms => 'Vacant Rooms';

  @override
  String get chartMonthlyCollection => 'Monthly Collection (Last 6 Months)';

  @override
  String get chartYearlyCollection => 'Yearly Collection';

  @override
  String get chartOccupancy => 'Room Occupancy';

  @override
  String get chartExpectedLegend => 'Expected';

  @override
  String get chartCollectedLegend => 'Collected';

  @override
  String get sectionRecentPayments => 'Recent Payments';

  @override
  String get sectionRecentTenants => 'Recent Tenant Registrations';

  @override
  String get sectionUpcomingDue => 'Upcoming Rent Due (Next 7 Days)';

  @override
  String get sectionOverdueAlerts => 'Overdue Rent Alerts';

  @override
  String get noAlertsMessage => 'No overdue or upcoming alerts.';

  @override
  String get expenseAddTitle => 'Add Expense';

  @override
  String get expenseEditTitle => 'Edit Expense';

  @override
  String get expenseTitleLabel => 'Expense Title';

  @override
  String get expenseCategoryLabel => 'Category';

  @override
  String get expenseDateLabel => 'Expense Date';

  @override
  String get expenseRoomOptionalLabel => 'Room (Optional)';

  @override
  String get expenseAllRoomsOption => 'Whole Property';

  @override
  String get expenseEmptyTitle => 'No expenses recorded yet';

  @override
  String get expenseEmptySubtitle =>
      'Track electricity, water, repairs, maintenance, and other property costs.';

  @override
  String get expenseCatElectricity => 'Electricity';

  @override
  String get expenseCatWater => 'Water';

  @override
  String get expenseCatRepairs => 'Repairs';

  @override
  String get expenseCatMaintenance => 'Maintenance';

  @override
  String get expenseCatCleaning => 'Cleaning';

  @override
  String get expenseCatPainting => 'Painting';

  @override
  String get expenseCatPlumbing => 'Plumbing';

  @override
  String get expenseCatSecurity => 'Security';

  @override
  String get expenseCatOther => 'Other';

  @override
  String get receiptViewAction => 'Receipt';

  @override
  String get receiptPreviewTitle => 'Rent Receipt';

  @override
  String get shareAction => 'Share';

  @override
  String get exportPdfAction => 'Export PDF';

  @override
  String get exportExcelAction => 'Export Excel';

  @override
  String get reportEmptyData => 'No records match the selected filters.';

  @override
  String get reportAllYears => 'All Years';

  @override
  String get reportAllMonths => 'All Months';

  @override
  String get reportDateRangeLabel => 'Custom Date Range';

  @override
  String get repMonthlyRent => 'Monthly Rent Collection';

  @override
  String get repYearlyRent => 'Yearly Rent Collection';

  @override
  String get repPaidRent => 'Paid Rent Report';

  @override
  String get repUnpaidRent => 'Unpaid Rent Report';

  @override
  String get repPartialPayment => 'Partial Payment Report';

  @override
  String get repOverdueRent => 'Overdue Rent Report';

  @override
  String get repTenantWise => 'Tenant-Wise Rent Report';

  @override
  String get repPropertyWise => 'Property-Wise Collection';

  @override
  String get repRoomWise => 'Room-Wise Collection';

  @override
  String get repOutstanding => 'Outstanding Balance Report';

  @override
  String get repDeposit => 'Security Deposit Report';

  @override
  String get repExpense => 'Expense Report';

  @override
  String get repCheckIn => 'Check-In Report';

  @override
  String get repCheckOut => 'Check-Out Report';

  @override
  String get repTenantHistory => 'Tenant History Report';

  @override
  String get repFinalSettlement => 'Final Settlement Report';

  @override
  String get syncStatusTitle => 'Cloud Sync & Offline Queue';

  @override
  String get syncModeOfflineOnly =>
      'Offline-First Local Mode (Firebase not configured)';

  @override
  String get syncModeCloudReady => 'Cloud Sync Ready';

  @override
  String get syncPendingCountLabel => 'Pending Sync Items';

  @override
  String get syncFailedCountLabel => 'Failed (Will Retry)';

  @override
  String get syncSyncedCountLabel => 'Synced Items';

  @override
  String get syncNowButton => 'Sync Now';

  @override
  String syncCompletedMessage(int pushed, int failed) {
    return 'Sync completed: $pushed pushed, $failed failed.';
  }

  @override
  String get syncSkippedOfflineMessage =>
      'Running in offline local mode. Local SQLite records remain safe.';

  @override
  String get notifRefreshButton => 'Check Rent Alerts Now';

  @override
  String get notifAddCustomTitle => 'Add Custom Reminder';

  @override
  String get notifTitleLabel => 'Reminder Title';

  @override
  String get notifBodyLabel => 'Reminder Details';

  @override
  String get notifPrefDueSoon => 'Upcoming Rent Due (3 Days Before)';

  @override
  String get notifPrefDueToday => 'Rent Due Today';

  @override
  String get notifPrefOverdue => 'Overdue Rent';

  @override
  String get notifPrefPartial => 'Partial Payment Pending';

  @override
  String get notifPrefAgreement => 'Agreement Expiry (15 Days)';

  @override
  String get notifEmptyTitle => 'No notifications or reminders';

  @override
  String get notifEmptySubtitle =>
      'Tap Check Rent Alerts or add your own custom reminder.';

  @override
  String get backupExportTitle => 'Export Encrypted Backup';

  @override
  String get backupRestoreTitle => 'Restore Encrypted Backup';

  @override
  String get backupPassphraseLabel => 'Backup Passphrase (min 6 chars)';

  @override
  String get backupExportButton => 'Create & Share Backup';

  @override
  String get backupRestoreButton => 'Select Backup File & Restore';

  @override
  String backupRestoredSuccess(int count) {
    return 'Restored $count records safely.';
  }

  @override
  String get backupPhoneTransferTitle => 'How to Transfer Data to a New Phone';

  @override
  String get backupPhoneTransferSteps =>
      '1. Tap \'Create & Share Backup\' and choose a strong passphrase.\n2. Save the encrypted .rmsbackup file to Google Drive, email, or USB.\n3. Install Rent Management on your new phone and register/sign in.\n4. Open Backup & Restore -> Select Backup File -> enter the same passphrase.';

  @override
  String get errBackupWeakPassphrase =>
      'Passphrase must be at least 6 characters.';

  @override
  String get errBackupInvalidPassphrase =>
      'Incorrect passphrase or unreadable backup.';

  @override
  String get errBackupCorruptFile => 'Invalid backup file selected.';

  @override
  String get privacySummaryTitle => 'Privacy & Data Protection';

  @override
  String get privacyBulletLocal =>
      '• Offline-first SQLite storage keeps your business usable without internet.';

  @override
  String get privacyBulletEncryption =>
      '• Permitted ID numbers (PAN, Voter ID, Licence, Passport) are AES-GCM-256 encrypted locally.';

  @override
  String get privacyBulletAadhaar =>
      '• UIDAI compliance: Full Aadhaar numbers and ID document scans are never stored.';

  @override
  String get privacyBulletBackup =>
      '• Backups are PBKDF2 + AES-GCM encrypted and exclude unencrypted ID numbers.';

  @override
  String get privacyBulletZeroPaid =>
      '• Zero paid SMS, WhatsApp Business, or third-party tracking APIs.';
}
