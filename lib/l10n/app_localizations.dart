import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rent Management System'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Rent Management'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage properties, rooms, tenants, rent, deposits, and reports completely offline.'**
  String get welcomeSubtitle;

  /// No description provided for @chooseLanguagePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get chooseLanguagePrompt;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get navProperties;

  /// No description provided for @navTenants.
  ///
  /// In en, this message translates to:
  /// **'Tenants'**
  String get navTenants;

  /// No description provided for @navPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get navPayments;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @menuExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get menuExpenses;

  /// No description provided for @menuDeposits.
  ///
  /// In en, this message translates to:
  /// **'Security Deposits'**
  String get menuDeposits;

  /// No description provided for @menuCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Tenant Check-In'**
  String get menuCheckIn;

  /// No description provided for @menuCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Tenant Check-Out'**
  String get menuCheckOut;

  /// No description provided for @menuRoomTransfer.
  ///
  /// In en, this message translates to:
  /// **'Room Transfer'**
  String get menuRoomTransfer;

  /// No description provided for @menuBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get menuBackup;

  /// No description provided for @menuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get menuSettings;

  /// No description provided for @menuOwnerProfile.
  ///
  /// In en, this message translates to:
  /// **'Owner Profile'**
  String get menuOwnerProfile;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageSetting.
  ///
  /// In en, this message translates to:
  /// **'Application Language'**
  String get languageSetting;

  /// No description provided for @currencySetting.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencySetting;

  /// No description provided for @currencyInr.
  ///
  /// In en, this message translates to:
  /// **'Indian Rupee (INR ₹)'**
  String get currencyInr;

  /// No description provided for @defaultDueDateSetting.
  ///
  /// In en, this message translates to:
  /// **'Default Rent Due Date'**
  String get defaultDueDateSetting;

  /// No description provided for @notificationsSetting.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationsSetting;

  /// No description provided for @backupSetting.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupSetting;

  /// No description provided for @privacySetting.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacySetting;

  /// No description provided for @aboutSetting.
  ///
  /// In en, this message translates to:
  /// **'About Application'**
  String get aboutSetting;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी (Marathi)'**
  String get languageMarathi;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @languageSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Language updated. Existing data remains unchanged.'**
  String get languageSavedMessage;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get statusPartial;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusVacant.
  ///
  /// In en, this message translates to:
  /// **'Vacant'**
  String get statusVacant;

  /// No description provided for @statusPartiallyOccupied.
  ///
  /// In en, this message translates to:
  /// **'Partially Occupied'**
  String get statusPartiallyOccupied;

  /// No description provided for @statusFullyOccupied.
  ///
  /// In en, this message translates to:
  /// **'Fully Occupied'**
  String get statusFullyOccupied;

  /// No description provided for @statusMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get statusMaintenance;

  /// No description provided for @dashboardSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Business Overview'**
  String get dashboardSummaryTitle;

  /// No description provided for @kpiProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get kpiProperties;

  /// No description provided for @kpiRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get kpiRooms;

  /// No description provided for @kpiTenants.
  ///
  /// In en, this message translates to:
  /// **'Active Tenants'**
  String get kpiTenants;

  /// No description provided for @kpiExpectedRent.
  ///
  /// In en, this message translates to:
  /// **'Expected Rent'**
  String get kpiExpectedRent;

  /// No description provided for @kpiCollectedRent.
  ///
  /// In en, this message translates to:
  /// **'Collected Rent'**
  String get kpiCollectedRent;

  /// No description provided for @kpiPendingRent.
  ///
  /// In en, this message translates to:
  /// **'Pending Rent'**
  String get kpiPendingRent;

  /// No description provided for @kpiPreviousOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Previous Outstanding'**
  String get kpiPreviousOutstanding;

  /// No description provided for @kpiTotalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total Outstanding'**
  String get kpiTotalOutstanding;

  /// No description provided for @kpiDepositsHeld.
  ///
  /// In en, this message translates to:
  /// **'Deposits Held'**
  String get kpiDepositsHeld;

  /// No description provided for @kpiTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get kpiTotalExpenses;

  /// No description provided for @emptyPropertiesTitle.
  ///
  /// In en, this message translates to:
  /// **'No properties added yet'**
  String get emptyPropertiesTitle;

  /// No description provided for @emptyPropertiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first house, apartment, PG, hostel, or commercial building to get started.'**
  String get emptyPropertiesSubtitle;

  /// No description provided for @emptyTenantsTitle.
  ///
  /// In en, this message translates to:
  /// **'No tenants registered yet'**
  String get emptyTenantsTitle;

  /// No description provided for @emptyTenantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register tenants and assign them to rooms with independent rent tracking.'**
  String get emptyTenantsSubtitle;

  /// No description provided for @emptyPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet'**
  String get emptyPaymentsTitle;

  /// No description provided for @emptyPaymentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record Cash, UPI, or Bank Transfer rent payments here.'**
  String get emptyPaymentsSubtitle;

  /// No description provided for @emptyReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports ready once data is added'**
  String get emptyReportsTitle;

  /// No description provided for @emptyReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly, yearly, tenant-wise, deposit, and PDF/Excel reports will appear here.'**
  String get emptyReportsSubtitle;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @offlineBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline-First SQLite Storage Active'**
  String get offlineBadge;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Owner Sign In'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your properties, rooms, tenants, and rent records.'**
  String get authLoginSubtitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Owner Account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Each owner account keeps property and financial records isolated on this device.'**
  String get authRegisterSubtitle;

  /// No description provided for @authForgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authForgotPasswordTitle;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get authFullNameLabel;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number (Optional)'**
  String get authPhoneLabel;

  /// No description provided for @authRecoveryQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline Recovery Question'**
  String get authRecoveryQuestionLabel;

  /// No description provided for @authRecoveryAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Recovery Answer'**
  String get authRecoveryAnswerLabel;

  /// No description provided for @authRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Used to reset your password offline without paid SMS.'**
  String get authRecoveryHint;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInButton;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authCreateAccountButton;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New owner? Create an account'**
  String get authNoAccountPrompt;

  /// No description provided for @authHasAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Sign in'**
  String get authHasAccountPrompt;

  /// No description provided for @authFindAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Find Account'**
  String get authFindAccountButton;

  /// No description provided for @authResetPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get authResetPasswordButton;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get authNewPasswordLabel;

  /// No description provided for @authCurrentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get authCurrentPasswordLabel;

  /// No description provided for @authChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get authChangePasswordTitle;

  /// No description provided for @authLogoutButton.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get authLogoutButton;

  /// No description provided for @authLogoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get authLogoutConfirmTitle;

  /// No description provided for @authLogoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your local offline records remain safely stored on this device.'**
  String get authLogoutConfirmBody;

  /// No description provided for @authProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Owner profile updated.'**
  String get authProfileUpdated;

  /// No description provided for @authPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password updated successfully.'**
  String get authPasswordChanged;

  /// No description provided for @authPasswordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password reset successfully. Please sign in.'**
  String get authPasswordResetSuccess;

  /// No description provided for @valRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get valRequired;

  /// No description provided for @valEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address'**
  String get valEmailEmpty;

  /// No description provided for @valEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get valEmailInvalid;

  /// No description provided for @valMobileEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter mobile number'**
  String get valMobileEmpty;

  /// No description provided for @valMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number'**
  String get valMobileInvalid;

  /// No description provided for @valPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password'**
  String get valPasswordEmpty;

  /// No description provided for @valPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get valPasswordMinLength;

  /// No description provided for @valPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get valPasswordsMismatch;

  /// No description provided for @errEmailExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get errEmailExists;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errInvalidCredentials;

  /// No description provided for @errOwnerNotFound.
  ///
  /// In en, this message translates to:
  /// **'No owner account found with this email.'**
  String get errOwnerNotFound;

  /// No description provided for @errRecoveryNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Offline recovery question was not set for this account.'**
  String get errRecoveryNotConfigured;

  /// No description provided for @errInvalidRecoveryAnswer.
  ///
  /// In en, this message translates to:
  /// **'Recovery answer does not match.'**
  String get errInvalidRecoveryAnswer;

  /// No description provided for @errWrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is incorrect.'**
  String get errWrongCurrentPassword;

  /// No description provided for @propTypeHouse.
  ///
  /// In en, this message translates to:
  /// **'Residential House'**
  String get propTypeHouse;

  /// No description provided for @propTypeApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get propTypeApartment;

  /// No description provided for @propTypeBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get propTypeBuilding;

  /// No description provided for @propTypePg.
  ///
  /// In en, this message translates to:
  /// **'PG'**
  String get propTypePg;

  /// No description provided for @propTypeHostel.
  ///
  /// In en, this message translates to:
  /// **'Hostel'**
  String get propTypeHostel;

  /// No description provided for @propTypeCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial Property'**
  String get propTypeCommercial;

  /// No description provided for @propTypeIndividualRooms.
  ///
  /// In en, this message translates to:
  /// **'Individual Rooms'**
  String get propTypeIndividualRooms;

  /// No description provided for @propTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get propTypeOther;

  /// No description provided for @roomTypeSingle.
  ///
  /// In en, this message translates to:
  /// **'Single Occupancy'**
  String get roomTypeSingle;

  /// No description provided for @roomTypeDouble.
  ///
  /// In en, this message translates to:
  /// **'Double Sharing'**
  String get roomTypeDouble;

  /// No description provided for @roomTypeTriple.
  ///
  /// In en, this message translates to:
  /// **'Triple Sharing'**
  String get roomTypeTriple;

  /// No description provided for @roomTypeMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple Sharing'**
  String get roomTypeMultiple;

  /// No description provided for @roomTypeFamily.
  ///
  /// In en, this message translates to:
  /// **'Family Room'**
  String get roomTypeFamily;

  /// No description provided for @roomTypeCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial Room'**
  String get roomTypeCommercial;

  /// No description provided for @propAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Property'**
  String get propAddTitle;

  /// No description provided for @propEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Property'**
  String get propEditTitle;

  /// No description provided for @propNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Name'**
  String get propNameLabel;

  /// No description provided for @propTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Type'**
  String get propTypeLabel;

  /// No description provided for @propAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get propAddressLabel;

  /// No description provided for @propCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get propCityLabel;

  /// No description provided for @propStateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get propStateLabel;

  /// No description provided for @propPinCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN Code'**
  String get propPinCodeLabel;

  /// No description provided for @propDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get propDescriptionLabel;

  /// No description provided for @propBuildingsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Buildings'**
  String get propBuildingsCountLabel;

  /// No description provided for @propFloorsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Floors'**
  String get propFloorsCountLabel;

  /// No description provided for @propContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Property Contact Details (Optional)'**
  String get propContactLabel;

  /// No description provided for @propShowArchived.
  ///
  /// In en, this message translates to:
  /// **'Show Archived'**
  String get propShowArchived;

  /// No description provided for @propArchivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get propArchivedBadge;

  /// No description provided for @propArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archive Property'**
  String get propArchiveAction;

  /// No description provided for @propUnarchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Restore Property'**
  String get propUnarchiveAction;

  /// No description provided for @propDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Property'**
  String get propDeleteAction;

  /// No description provided for @propDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete property permanently?'**
  String get propDeleteConfirmTitle;

  /// No description provided for @propDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This can only succeed when no rooms, tenants, or financial records depend on this property.'**
  String get propDeleteConfirmBody;

  /// No description provided for @propArchiveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive property?'**
  String get propArchiveConfirmTitle;

  /// No description provided for @propArchiveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Archived properties remain hidden from active lists while preserving all history.'**
  String get propArchiveConfirmBody;

  /// No description provided for @buildingAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Building'**
  String get buildingAddTitle;

  /// No description provided for @buildingEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Building'**
  String get buildingEditTitle;

  /// No description provided for @buildingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Building Name'**
  String get buildingNameLabel;

  /// No description provided for @buildingsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get buildingsSectionTitle;

  /// No description provided for @floorAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Floor'**
  String get floorAddTitle;

  /// No description provided for @floorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Floor'**
  String get floorEditTitle;

  /// No description provided for @floorNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor Name (e.g. Ground Floor)'**
  String get floorNameLabel;

  /// No description provided for @floorNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor Number'**
  String get floorNumberLabel;

  /// No description provided for @floorsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Floors'**
  String get floorsSectionTitle;

  /// No description provided for @defaultGroundFloorName.
  ///
  /// In en, this message translates to:
  /// **'Ground Floor'**
  String get defaultGroundFloorName;

  /// No description provided for @roomAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Room'**
  String get roomAddTitle;

  /// No description provided for @roomEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Room'**
  String get roomEditTitle;

  /// No description provided for @roomNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Room Number'**
  String get roomNumberLabel;

  /// No description provided for @roomNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Room Name (Optional)'**
  String get roomNameLabel;

  /// No description provided for @roomTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Room Type'**
  String get roomTypeLabel;

  /// No description provided for @roomCapacityLabel.
  ///
  /// In en, this message translates to:
  /// **'Max Occupancy Capacity'**
  String get roomCapacityLabel;

  /// No description provided for @roomMonthlyRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Monthly Rent (₹)'**
  String get roomMonthlyRentLabel;

  /// No description provided for @roomDepositLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Security Deposit (₹)'**
  String get roomDepositLabel;

  /// No description provided for @roomDueDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Day of Month (1–28)'**
  String get roomDueDayLabel;

  /// No description provided for @roomMaintenanceToggle.
  ///
  /// In en, this message translates to:
  /// **'Under Maintenance'**
  String get roomMaintenanceToggle;

  /// No description provided for @roomsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsSectionTitle;

  /// No description provided for @roomOccupancySummary.
  ///
  /// In en, this message translates to:
  /// **'{occupied} / {capacity} occupied'**
  String roomOccupancySummary(int occupied, int capacity);

  /// No description provided for @roomCurrentOccupantsTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Occupants'**
  String get roomCurrentOccupantsTitle;

  /// No description provided for @roomNoOccupants.
  ///
  /// In en, this message translates to:
  /// **'No active tenants currently assigned to this room.'**
  String get roomNoOccupants;

  /// No description provided for @roomDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete room?'**
  String get roomDeleteConfirmTitle;

  /// No description provided for @roomDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Only unused rooms with no rental history can be deleted.'**
  String get roomDeleteConfirmBody;

  /// No description provided for @valInvalidPin.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 6-digit PIN code'**
  String get valInvalidPin;

  /// No description provided for @valInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount'**
  String get valInvalidAmount;

  /// No description provided for @valPositiveInt.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of 1 or more'**
  String get valPositiveInt;

  /// No description provided for @valDueDayRange.
  ///
  /// In en, this message translates to:
  /// **'Due day must be between 1 and 28'**
  String get valDueDayRange;

  /// No description provided for @errPropActiveTenantsArchive.
  ///
  /// In en, this message translates to:
  /// **'Cannot archive property while active tenants occupy its rooms.'**
  String get errPropActiveTenantsArchive;

  /// No description provided for @errCannotDeleteDependencies.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete: linked rooms, tenancies, or financial records exist. Archive it instead.'**
  String get errCannotDeleteDependencies;

  /// No description provided for @errCapacityBelowOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Maximum capacity cannot be less than currently occupied beds/slots.'**
  String get errCapacityBelowOccupancy;

  /// No description provided for @errDuplicateRoomNumber.
  ///
  /// In en, this message translates to:
  /// **'A room with this room number already exists in this property.'**
  String get errDuplicateRoomNumber;

  /// No description provided for @tenantRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Register Tenant'**
  String get tenantRegisterTitle;

  /// No description provided for @tenantEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tenant'**
  String get tenantEditTitle;

  /// No description provided for @tenantProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Tenant Profile'**
  String get tenantProfileTitle;

  /// No description provided for @tenantFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get tenantFilterAll;

  /// No description provided for @tenantFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tenantFilterActive;

  /// No description provided for @tenantFilterPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tenantFilterPrevious;

  /// No description provided for @tenantFilterProperty.
  ///
  /// In en, this message translates to:
  /// **'All Properties'**
  String get tenantFilterProperty;

  /// No description provided for @tenantFilterRoom.
  ///
  /// In en, this message translates to:
  /// **'All Rooms'**
  String get tenantFilterRoom;

  /// No description provided for @tenantPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile Photo (Not ID Document)'**
  String get tenantPhotoLabel;

  /// No description provided for @tenantTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get tenantTakePhoto;

  /// No description provided for @tenantChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get tenantChooseGallery;

  /// No description provided for @tenantRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get tenantRemovePhoto;

  /// No description provided for @tenantAltMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Alternate Mobile (Optional)'**
  String get tenantAltMobileLabel;

  /// No description provided for @tenantEmergencyContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contact (Optional)'**
  String get tenantEmergencyContactLabel;

  /// No description provided for @tenantDobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth (Optional)'**
  String get tenantDobLabel;

  /// No description provided for @tenantGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender (Optional)'**
  String get tenantGenderLabel;

  /// No description provided for @tenantAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Residential Address'**
  String get tenantAddressLabel;

  /// No description provided for @tenantIdSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Identification Metadata (Text Only)'**
  String get tenantIdSectionTitle;

  /// No description provided for @tenantIdTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'ID Document Type'**
  String get tenantIdTypeLabel;

  /// No description provided for @tenantIdNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Identification Number'**
  String get tenantIdNumberLabel;

  /// No description provided for @tenantIdVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get tenantIdVerifiedLabel;

  /// No description provided for @tenantIdUnverifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get tenantIdUnverifiedLabel;

  /// No description provided for @tenantAadhaarNotice.
  ///
  /// In en, this message translates to:
  /// **'UIDAI privacy: Only the last 4 digits are kept as a masked reference (XXXX-XXXX-1234). Never upload ID scans.'**
  String get tenantAadhaarNotice;

  /// No description provided for @tenantConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Tenant consented to profile photo & personal information storage for rental management.'**
  String get tenantConsentLabel;

  /// No description provided for @tenantConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm tenant consent before saving.'**
  String get tenantConsentRequired;

  /// No description provided for @tenantAssignRoomToggle.
  ///
  /// In en, this message translates to:
  /// **'Assign Room / Check-In Now'**
  String get tenantAssignRoomToggle;

  /// No description provided for @tenantJoiningDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Joining'**
  String get tenantJoiningDateLabel;

  /// No description provided for @tenantAgreedRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent (₹)'**
  String get tenantAgreedRentLabel;

  /// No description provided for @tenantAgreedDepositLabel.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit (₹)'**
  String get tenantAgreedDepositLabel;

  /// No description provided for @tenantCallAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get tenantCallAction;

  /// No description provided for @tenantWhatsAppAction.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get tenantWhatsAppAction;

  /// No description provided for @tenantHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Tenancy History'**
  String get tenantHistoryTitle;

  /// No description provided for @tenantNoHistory.
  ///
  /// In en, this message translates to:
  /// **'No room tenancies recorded yet.'**
  String get tenantNoHistory;

  /// No description provided for @tenantRevealId.
  ///
  /// In en, this message translates to:
  /// **'Show Full ID'**
  String get tenantRevealId;

  /// No description provided for @tenantHideId.
  ///
  /// In en, this message translates to:
  /// **'Mask ID'**
  String get tenantHideId;

  /// No description provided for @tenantActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tenantActiveBadge;

  /// No description provided for @tenantPastBadge.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get tenantPastBadge;

  /// No description provided for @tenantMonthlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get tenantMonthlyLabel;

  /// No description provided for @tenantReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get tenantReceivedLabel;

  /// No description provided for @tenantPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tenantPendingLabel;

  /// No description provided for @idTypeAadhaar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar (Masked Ref Only)'**
  String get idTypeAadhaar;

  /// No description provided for @idTypePan.
  ///
  /// In en, this message translates to:
  /// **'PAN Card'**
  String get idTypePan;

  /// No description provided for @idTypeVoterId.
  ///
  /// In en, this message translates to:
  /// **'Voter ID'**
  String get idTypeVoterId;

  /// No description provided for @idTypeDrivingLicence.
  ///
  /// In en, this message translates to:
  /// **'Driving Licence'**
  String get idTypeDrivingLicence;

  /// No description provided for @idTypePassport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get idTypePassport;

  /// No description provided for @idTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other Permitted ID'**
  String get idTypeOther;

  /// No description provided for @errRoomMaintenance.
  ///
  /// In en, this message translates to:
  /// **'This room is currently under maintenance.'**
  String get errRoomMaintenance;

  /// No description provided for @errRoomFull.
  ///
  /// In en, this message translates to:
  /// **'This room has reached maximum occupancy capacity.'**
  String get errRoomFull;

  /// No description provided for @errTenantAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'This tenant already has an active tenancy.'**
  String get errTenantAlreadyActive;

  /// No description provided for @errCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to take a profile photo.'**
  String get errCameraDenied;

  /// No description provided for @checkInSelectTenant.
  ///
  /// In en, this message translates to:
  /// **'Select Tenant (New or Rejoining)'**
  String get checkInSelectTenant;

  /// No description provided for @checkInNoEligibleTenants.
  ///
  /// In en, this message translates to:
  /// **'No unassigned tenants available. Register a tenant first.'**
  String get checkInNoEligibleTenants;

  /// No description provided for @checkInSelectRoom.
  ///
  /// In en, this message translates to:
  /// **'Select Property & Room'**
  String get checkInSelectRoom;

  /// No description provided for @checkInDepositPaidNow.
  ///
  /// In en, this message translates to:
  /// **'Deposit Received Now (₹)'**
  String get checkInDepositPaidNow;

  /// No description provided for @checkInAgreementNotes.
  ///
  /// In en, this message translates to:
  /// **'Agreement Notes (Optional)'**
  String get checkInAgreementNotes;

  /// No description provided for @checkInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tenant checked in successfully.'**
  String get checkInSuccess;

  /// No description provided for @checkInRejoinAction.
  ///
  /// In en, this message translates to:
  /// **'Check In / Rejoin'**
  String get checkInRejoinAction;

  /// No description provided for @checkOutSelectTenancy.
  ///
  /// In en, this message translates to:
  /// **'Select Active Tenant'**
  String get checkOutSelectTenancy;

  /// No description provided for @checkOutNoActiveTenancies.
  ///
  /// In en, this message translates to:
  /// **'No active tenancies available to check out.'**
  String get checkOutNoActiveTenancies;

  /// No description provided for @checkOutDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-Out Date'**
  String get checkOutDateLabel;

  /// No description provided for @checkOutReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for Leaving (Optional)'**
  String get checkOutReasonLabel;

  /// No description provided for @checkOutPendingRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending Rent'**
  String get checkOutPendingRentLabel;

  /// No description provided for @checkOutDepositHeldLabel.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit Received'**
  String get checkOutDepositHeldLabel;

  /// No description provided for @checkOutDeductionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Valid Deductions (₹)'**
  String get checkOutDeductionsLabel;

  /// No description provided for @checkOutDeductionReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Deduction Reason (Optional)'**
  String get checkOutDeductionReasonLabel;

  /// No description provided for @checkOutRefundAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund Amount'**
  String get checkOutRefundAmountLabel;

  /// No description provided for @checkOutRefundDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund Date'**
  String get checkOutRefundDateLabel;

  /// No description provided for @checkOutRefundMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund Payment Method'**
  String get checkOutRefundMethodLabel;

  /// No description provided for @checkOutConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Check-Out & Settlement'**
  String get checkOutConfirmButton;

  /// No description provided for @checkOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Check-out completed. Rental & payment history preserved.'**
  String get checkOutSuccess;

  /// No description provided for @transferOldRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Room'**
  String get transferOldRoomLabel;

  /// No description provided for @transferNewRoomLabel.
  ///
  /// In en, this message translates to:
  /// **'New Property & Room'**
  String get transferNewRoomLabel;

  /// No description provided for @transferDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer Date'**
  String get transferDateLabel;

  /// No description provided for @transferNewRentLabel.
  ///
  /// In en, this message translates to:
  /// **'New Monthly Rent (₹)'**
  String get transferNewRentLabel;

  /// No description provided for @transferReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for Transfer (Optional)'**
  String get transferReasonLabel;

  /// No description provided for @transferConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer Room'**
  String get transferConfirmButton;

  /// No description provided for @transferSuccess.
  ///
  /// In en, this message translates to:
  /// **'Room transferred successfully.'**
  String get transferSuccess;

  /// No description provided for @payMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payMethodCash;

  /// No description provided for @payMethodUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get payMethodUpi;

  /// No description provided for @payMethodBank.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer'**
  String get payMethodBank;

  /// No description provided for @payMethodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get payMethodOther;

  /// No description provided for @errSameRoomTransfer.
  ///
  /// In en, this message translates to:
  /// **'Select a different room from the tenant\'s current room.'**
  String get errSameRoomTransfer;

  /// No description provided for @errAlreadyCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'This tenancy is already closed.'**
  String get errAlreadyCheckedOut;

  /// No description provided for @rentGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Rent'**
  String get rentGenerateButton;

  /// No description provided for @rentProrateOption.
  ///
  /// In en, this message translates to:
  /// **'Prorate mid-month join / check-out'**
  String get rentProrateOption;

  /// No description provided for @rentGeneratedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} monthly rent records generated.'**
  String rentGeneratedCount(int count);

  /// No description provided for @rentDuesTab.
  ///
  /// In en, this message translates to:
  /// **'Monthly Dues'**
  String get rentDuesTab;

  /// No description provided for @paymentHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistoryTab;

  /// No description provided for @paymentRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get paymentRecordTitle;

  /// No description provided for @paymentAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount Received (₹)'**
  String get paymentAmountLabel;

  /// No description provided for @paymentDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Date'**
  String get paymentDateLabel;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Transaction Ref / UPI ID (Optional)'**
  String get paymentReferenceLabel;

  /// No description provided for @paymentNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get paymentNotesLabel;

  /// No description provided for @paymentTargetRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Allocate To'**
  String get paymentTargetRentLabel;

  /// No description provided for @paymentAutoFifoOption.
  ///
  /// In en, this message translates to:
  /// **'Auto-allocate oldest unpaid bills (FIFO)'**
  String get paymentAutoFifoOption;

  /// No description provided for @paymentRecordedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded successfully.'**
  String get paymentRecordedSuccess;

  /// No description provided for @paymentReverseAction.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get paymentReverseAction;

  /// No description provided for @paymentReverseConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this payment?'**
  String get paymentReverseConfirmTitle;

  /// No description provided for @paymentReverseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This creates a reversal entry and restores the pending rent balance without deleting history.'**
  String get paymentReverseConfirmBody;

  /// No description provided for @paymentReversalReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for Reversal'**
  String get paymentReversalReasonLabel;

  /// No description provided for @paymentReversedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment reversal recorded.'**
  String get paymentReversedSuccess;

  /// No description provided for @paymentReversedBadge.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get paymentReversedBadge;

  /// No description provided for @paymentReversalEntryBadge.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get paymentReversalEntryBadge;

  /// No description provided for @payNowButton.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payNowButton;

  /// No description provided for @rentProratedBadge.
  ///
  /// In en, this message translates to:
  /// **'Prorated'**
  String get rentProratedBadge;

  /// No description provided for @rentDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get rentDueDateLabel;

  /// No description provided for @depositExpectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get depositExpectedLabel;

  /// No description provided for @depositReceivedLabel.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get depositReceivedLabel;

  /// No description provided for @depositHeldLabel.
  ///
  /// In en, this message translates to:
  /// **'Held Balance'**
  String get depositHeldLabel;

  /// No description provided for @depositRefundedLabel.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get depositRefundedLabel;

  /// No description provided for @depositDeductedLabel.
  ///
  /// In en, this message translates to:
  /// **'Deducted'**
  String get depositDeductedLabel;

  /// No description provided for @depositRecordTxnButton.
  ///
  /// In en, this message translates to:
  /// **'Record Deposit Entry'**
  String get depositRecordTxnButton;

  /// No description provided for @depositTxnTypeReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get depositTxnTypeReceived;

  /// No description provided for @depositTxnTypeDeduction.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get depositTxnTypeDeduction;

  /// No description provided for @depositTxnTypeRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get depositTxnTypeRefund;

  /// No description provided for @depositEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No security deposits yet'**
  String get depositEmptyTitle;

  /// No description provided for @depositEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Security deposit ledgers are created automatically when tenants check in.'**
  String get depositEmptySubtitle;

  /// No description provided for @errExceedsPendingRent.
  ///
  /// In en, this message translates to:
  /// **'Payment amount exceeds total pending rent for this tenancy.'**
  String get errExceedsPendingRent;

  /// No description provided for @errNoPendingRent.
  ///
  /// In en, this message translates to:
  /// **'No pending rent records found to allocate this payment.'**
  String get errNoPendingRent;

  /// No description provided for @errAlreadyReversed.
  ///
  /// In en, this message translates to:
  /// **'This payment has already been reversed.'**
  String get errAlreadyReversed;

  /// No description provided for @kpiBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get kpiBuildings;

  /// No description provided for @kpiFloors.
  ///
  /// In en, this message translates to:
  /// **'Floors'**
  String get kpiFloors;

  /// No description provided for @kpiTotalCapacity.
  ///
  /// In en, this message translates to:
  /// **'Total Capacity'**
  String get kpiTotalCapacity;

  /// No description provided for @kpiOccupiedRooms.
  ///
  /// In en, this message translates to:
  /// **'Occupied Rooms'**
  String get kpiOccupiedRooms;

  /// No description provided for @kpiVacantRooms.
  ///
  /// In en, this message translates to:
  /// **'Vacant Rooms'**
  String get kpiVacantRooms;

  /// No description provided for @chartMonthlyCollection.
  ///
  /// In en, this message translates to:
  /// **'Monthly Collection (Last 6 Months)'**
  String get chartMonthlyCollection;

  /// No description provided for @chartYearlyCollection.
  ///
  /// In en, this message translates to:
  /// **'Yearly Collection'**
  String get chartYearlyCollection;

  /// No description provided for @chartOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Room Occupancy'**
  String get chartOccupancy;

  /// No description provided for @chartExpectedLegend.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get chartExpectedLegend;

  /// No description provided for @chartCollectedLegend.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get chartCollectedLegend;

  /// No description provided for @sectionRecentPayments.
  ///
  /// In en, this message translates to:
  /// **'Recent Payments'**
  String get sectionRecentPayments;

  /// No description provided for @sectionRecentTenants.
  ///
  /// In en, this message translates to:
  /// **'Recent Tenant Registrations'**
  String get sectionRecentTenants;

  /// No description provided for @sectionUpcomingDue.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Rent Due (Next 7 Days)'**
  String get sectionUpcomingDue;

  /// No description provided for @sectionOverdueAlerts.
  ///
  /// In en, this message translates to:
  /// **'Overdue Rent Alerts'**
  String get sectionOverdueAlerts;

  /// No description provided for @noAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'No overdue or upcoming alerts.'**
  String get noAlertsMessage;

  /// No description provided for @expenseAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get expenseAddTitle;

  /// No description provided for @expenseEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get expenseEditTitle;

  /// No description provided for @expenseTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Title'**
  String get expenseTitleLabel;

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategoryLabel;

  /// No description provided for @expenseDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expense Date'**
  String get expenseDateLabel;

  /// No description provided for @expenseRoomOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Room (Optional)'**
  String get expenseRoomOptionalLabel;

  /// No description provided for @expenseAllRoomsOption.
  ///
  /// In en, this message translates to:
  /// **'Whole Property'**
  String get expenseAllRoomsOption;

  /// No description provided for @expenseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded yet'**
  String get expenseEmptyTitle;

  /// No description provided for @expenseEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track electricity, water, repairs, maintenance, and other property costs.'**
  String get expenseEmptySubtitle;

  /// No description provided for @expenseCatElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get expenseCatElectricity;

  /// No description provided for @expenseCatWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get expenseCatWater;

  /// No description provided for @expenseCatRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get expenseCatRepairs;

  /// No description provided for @expenseCatMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseCatMaintenance;

  /// No description provided for @expenseCatCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get expenseCatCleaning;

  /// No description provided for @expenseCatPainting.
  ///
  /// In en, this message translates to:
  /// **'Painting'**
  String get expenseCatPainting;

  /// No description provided for @expenseCatPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get expenseCatPlumbing;

  /// No description provided for @expenseCatSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get expenseCatSecurity;

  /// No description provided for @expenseCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCatOther;

  /// No description provided for @receiptViewAction.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptViewAction;

  /// No description provided for @receiptPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Rent Receipt'**
  String get receiptPreviewTitle;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @exportPdfAction.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdfAction;

  /// No description provided for @exportExcelAction.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcelAction;

  /// No description provided for @reportEmptyData.
  ///
  /// In en, this message translates to:
  /// **'No records match the selected filters.'**
  String get reportEmptyData;

  /// No description provided for @reportAllYears.
  ///
  /// In en, this message translates to:
  /// **'All Years'**
  String get reportAllYears;

  /// No description provided for @reportAllMonths.
  ///
  /// In en, this message translates to:
  /// **'All Months'**
  String get reportAllMonths;

  /// No description provided for @reportDateRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom Date Range'**
  String get reportDateRangeLabel;

  /// No description provided for @repMonthlyRent.
  ///
  /// In en, this message translates to:
  /// **'Monthly Rent Collection'**
  String get repMonthlyRent;

  /// No description provided for @repYearlyRent.
  ///
  /// In en, this message translates to:
  /// **'Yearly Rent Collection'**
  String get repYearlyRent;

  /// No description provided for @repPaidRent.
  ///
  /// In en, this message translates to:
  /// **'Paid Rent Report'**
  String get repPaidRent;

  /// No description provided for @repUnpaidRent.
  ///
  /// In en, this message translates to:
  /// **'Unpaid Rent Report'**
  String get repUnpaidRent;

  /// No description provided for @repPartialPayment.
  ///
  /// In en, this message translates to:
  /// **'Partial Payment Report'**
  String get repPartialPayment;

  /// No description provided for @repOverdueRent.
  ///
  /// In en, this message translates to:
  /// **'Overdue Rent Report'**
  String get repOverdueRent;

  /// No description provided for @repTenantWise.
  ///
  /// In en, this message translates to:
  /// **'Tenant-Wise Rent Report'**
  String get repTenantWise;

  /// No description provided for @repPropertyWise.
  ///
  /// In en, this message translates to:
  /// **'Property-Wise Collection'**
  String get repPropertyWise;

  /// No description provided for @repRoomWise.
  ///
  /// In en, this message translates to:
  /// **'Room-Wise Collection'**
  String get repRoomWise;

  /// No description provided for @repOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Balance Report'**
  String get repOutstanding;

  /// No description provided for @repDeposit.
  ///
  /// In en, this message translates to:
  /// **'Security Deposit Report'**
  String get repDeposit;

  /// No description provided for @repExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense Report'**
  String get repExpense;

  /// No description provided for @repCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In Report'**
  String get repCheckIn;

  /// No description provided for @repCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check-Out Report'**
  String get repCheckOut;

  /// No description provided for @repTenantHistory.
  ///
  /// In en, this message translates to:
  /// **'Tenant History Report'**
  String get repTenantHistory;

  /// No description provided for @repFinalSettlement.
  ///
  /// In en, this message translates to:
  /// **'Final Settlement Report'**
  String get repFinalSettlement;

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync & Offline Queue'**
  String get syncStatusTitle;

  /// No description provided for @syncModeOfflineOnly.
  ///
  /// In en, this message translates to:
  /// **'Offline-First Local Mode (Firebase not configured)'**
  String get syncModeOfflineOnly;

  /// No description provided for @syncModeCloudReady.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Ready'**
  String get syncModeCloudReady;

  /// No description provided for @syncPendingCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending Sync Items'**
  String get syncPendingCountLabel;

  /// No description provided for @syncFailedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Failed (Will Retry)'**
  String get syncFailedCountLabel;

  /// No description provided for @syncSyncedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Synced Items'**
  String get syncSyncedCountLabel;

  /// No description provided for @syncNowButton.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNowButton;

  /// No description provided for @syncCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync completed: {pushed} pushed, {failed} failed.'**
  String syncCompletedMessage(int pushed, int failed);

  /// No description provided for @syncSkippedOfflineMessage.
  ///
  /// In en, this message translates to:
  /// **'Running in offline local mode. Local SQLite records remain safe.'**
  String get syncSkippedOfflineMessage;

  /// No description provided for @notifRefreshButton.
  ///
  /// In en, this message translates to:
  /// **'Check Rent Alerts Now'**
  String get notifRefreshButton;

  /// No description provided for @notifAddCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Reminder'**
  String get notifAddCustomTitle;

  /// No description provided for @notifTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder Title'**
  String get notifTitleLabel;

  /// No description provided for @notifBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder Details'**
  String get notifBodyLabel;

  /// No description provided for @notifPrefDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Rent Due (3 Days Before)'**
  String get notifPrefDueSoon;

  /// No description provided for @notifPrefDueToday.
  ///
  /// In en, this message translates to:
  /// **'Rent Due Today'**
  String get notifPrefDueToday;

  /// No description provided for @notifPrefOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue Rent'**
  String get notifPrefOverdue;

  /// No description provided for @notifPrefPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial Payment Pending'**
  String get notifPrefPartial;

  /// No description provided for @notifPrefAgreement.
  ///
  /// In en, this message translates to:
  /// **'Agreement Expiry (15 Days)'**
  String get notifPrefAgreement;

  /// No description provided for @notifEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications or reminders'**
  String get notifEmptyTitle;

  /// No description provided for @notifEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap Check Rent Alerts or add your own custom reminder.'**
  String get notifEmptySubtitle;

  /// No description provided for @backupExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Encrypted Backup'**
  String get backupExportTitle;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore Encrypted Backup'**
  String get backupRestoreTitle;

  /// No description provided for @backupPassphraseLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup Passphrase (min 6 chars)'**
  String get backupPassphraseLabel;

  /// No description provided for @backupExportButton.
  ///
  /// In en, this message translates to:
  /// **'Create & Share Backup'**
  String get backupExportButton;

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Select Backup File & Restore'**
  String get backupRestoreButton;

  /// No description provided for @backupRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} records safely.'**
  String backupRestoredSuccess(int count);

  /// No description provided for @backupPhoneTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Transfer Data to a New Phone'**
  String get backupPhoneTransferTitle;

  /// No description provided for @backupPhoneTransferSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Tap \'Create & Share Backup\' and choose a strong passphrase.\n2. Save the encrypted .rmsbackup file to Google Drive, email, or USB.\n3. Install Rent Management on your new phone and register/sign in.\n4. Open Backup & Restore -> Select Backup File -> enter the same passphrase.'**
  String get backupPhoneTransferSteps;

  /// No description provided for @errBackupWeakPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase must be at least 6 characters.'**
  String get errBackupWeakPassphrase;

  /// No description provided for @errBackupInvalidPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Incorrect passphrase or unreadable backup.'**
  String get errBackupInvalidPassphrase;

  /// No description provided for @errBackupCorruptFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file selected.'**
  String get errBackupCorruptFile;

  /// No description provided for @privacySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Data Protection'**
  String get privacySummaryTitle;

  /// No description provided for @privacyBulletLocal.
  ///
  /// In en, this message translates to:
  /// **'• Offline-first SQLite storage keeps your business usable without internet.'**
  String get privacyBulletLocal;

  /// No description provided for @privacyBulletEncryption.
  ///
  /// In en, this message translates to:
  /// **'• Permitted ID numbers (PAN, Voter ID, Licence, Passport) are AES-GCM-256 encrypted locally.'**
  String get privacyBulletEncryption;

  /// No description provided for @privacyBulletAadhaar.
  ///
  /// In en, this message translates to:
  /// **'• UIDAI compliance: Full Aadhaar numbers and ID document scans are never stored.'**
  String get privacyBulletAadhaar;

  /// No description provided for @privacyBulletBackup.
  ///
  /// In en, this message translates to:
  /// **'• Backups are PBKDF2 + AES-GCM encrypted and exclude unencrypted ID numbers.'**
  String get privacyBulletBackup;

  /// No description provided for @privacyBulletZeroPaid.
  ///
  /// In en, this message translates to:
  /// **'• Zero paid SMS, WhatsApp Business, or third-party tracking APIs.'**
  String get privacyBulletZeroPaid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
