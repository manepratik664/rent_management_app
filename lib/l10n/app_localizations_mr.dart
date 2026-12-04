// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'भाडे व्यवस्थापन प्रणाली';

  @override
  String get welcomeTitle => 'भाडे व्यवस्थापनात आपले स्वागत आहे';

  @override
  String get welcomeSubtitle =>
      'मालमत्ता, खोल्या, भाडेकरू, भाडे, अनामत रक्कम आणि अहवाल पूर्णपणे ऑफलाइन व्यवस्थापित करा.';

  @override
  String get chooseLanguagePrompt => 'तुमची पसंतीची भाषा निवडा';

  @override
  String get continueButton => 'पुढे जा';

  @override
  String get navDashboard => 'डॅशबोर्ड';

  @override
  String get navProperties => 'मालमत्ता';

  @override
  String get navTenants => 'भाडेकरू';

  @override
  String get navPayments => 'देयके';

  @override
  String get navReports => 'अहवाल';

  @override
  String get menuExpenses => 'खर्च';

  @override
  String get menuDeposits => 'अनामत रक्कम';

  @override
  String get menuCheckIn => 'भाडेकरू चेक-इन';

  @override
  String get menuCheckOut => 'भाडेकरू चेक-आउट';

  @override
  String get menuRoomTransfer => 'खोली बदल';

  @override
  String get menuBackup => 'बॅकअप आणि पुनर्संचयित';

  @override
  String get menuSettings => 'सेटिंग्ज';

  @override
  String get menuOwnerProfile => 'मालक प्रोफाइल';

  @override
  String get settingsTitle => 'सेटिंग्ज';

  @override
  String get languageSetting => 'ॲपची भाषा';

  @override
  String get currencySetting => 'चलन';

  @override
  String get currencyInr => 'भारतीय रुपया (INR ₹)';

  @override
  String get defaultDueDateSetting => 'डीफॉल्ट भाडे देय तारीख';

  @override
  String get notificationsSetting => 'सूचना सेटिंग्ज';

  @override
  String get backupSetting => 'बॅकअप आणि पुनर्संचयित';

  @override
  String get privacySetting => 'गोपनीयता आणि सुरक्षा';

  @override
  String get aboutSetting => 'ॲपबद्दल माहिती';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी (Marathi)';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get languageSavedMessage =>
      'भाषा अद्ययावत केली आहे. विद्यमान डेटा सुरक्षित आहे.';

  @override
  String get statusPaid => 'भरलेले';

  @override
  String get statusUnpaid => 'न भरलेले';

  @override
  String get statusPartial => 'आंशिक';

  @override
  String get statusOverdue => 'थकित';

  @override
  String get statusVacant => 'रिकामी';

  @override
  String get statusPartiallyOccupied => 'अंशतः व्यापलेली';

  @override
  String get statusFullyOccupied => 'पूर्ण व्यापलेली';

  @override
  String get statusMaintenance => 'देखभाल सुरू';

  @override
  String get dashboardSummaryTitle => 'व्यवसाय सारांश';

  @override
  String get kpiProperties => 'मालमत्ता';

  @override
  String get kpiRooms => 'खोल्या';

  @override
  String get kpiTenants => 'सक्रिय भाडेकरू';

  @override
  String get kpiExpectedRent => 'अपेक्षित भाडे';

  @override
  String get kpiCollectedRent => 'जमा भाडे';

  @override
  String get kpiPendingRent => 'प्रलंबित भाडे';

  @override
  String get kpiPreviousOutstanding => 'मागील थकबाकी';

  @override
  String get kpiTotalOutstanding => 'एकूण थकबाकी';

  @override
  String get kpiDepositsHeld => 'ठेवलेली अनामत';

  @override
  String get kpiTotalExpenses => 'एकूण खर्च';

  @override
  String get emptyPropertiesTitle => 'अद्याप कोणतीही मालमत्ता जोडलेली नाही';

  @override
  String get emptyPropertiesSubtitle =>
      'सुरू करण्यासाठी तुमचे पहिले घर, फ्लॅट, पीजी, हॉस्टेल किंवा व्यावसायिक इमारत जोडा.';

  @override
  String get emptyTenantsTitle => 'अद्याप कोणताही भाडेकरू नोंदवलेला नाही';

  @override
  String get emptyTenantsSubtitle =>
      'भाडेकरू नोंदवा आणि स्वतंत्र भाडे नोंदीसह खोल्यांमध्ये नेमा.';

  @override
  String get emptyPaymentsTitle => 'अद्याप कोणतीही देयके नोंदवलेली नाहीत';

  @override
  String get emptyPaymentsSubtitle =>
      'रोख, UPI किंवा बँक ट्रान्सफरद्वारे मिळालेले भाडे येथे नोंदवा.';

  @override
  String get emptyReportsTitle => 'डेटा जोडल्यानंतर अहवाल उपलब्ध होतील';

  @override
  String get emptyReportsSubtitle =>
      'मासिक, वार्षिक, भाडेकरू-निहाय, अनामत आणि PDF/Excel अहवाल येथे दिसतील.';

  @override
  String get actionAdd => 'जोडा';

  @override
  String get actionSave => 'जतन करा';

  @override
  String get actionCancel => 'रद्द करा';

  @override
  String get actionDelete => 'हटवा';

  @override
  String get actionEdit => 'संपादित करा';

  @override
  String get actionConfirm => 'निश्चित करा';

  @override
  String get actionSearch => 'शोधा';

  @override
  String get offlineBadge => 'ऑफलाइन-फर्स्ट SQLite संग्रहण सक्रिय';

  @override
  String get authLoginTitle => 'मालक लॉगिन';

  @override
  String get authLoginSubtitle =>
      'तुमच्या मालमत्ता, खोल्या, भाडेकरू आणि भाडे नोंदी पाहण्यासाठी साइन इन करा.';

  @override
  String get authRegisterTitle => 'मालक खाते तयार करा';

  @override
  String get authRegisterSubtitle =>
      'प्रत्येक मालकाची मालमत्ता आणि आर्थिक माहिती या डिव्हाइसवर स्वतंत्रपणे सुरक्षित राहते.';

  @override
  String get authForgotPasswordTitle => 'पासवर्ड रीसेट करा';

  @override
  String get authEmailLabel => 'ईमेल पत्ता';

  @override
  String get authPasswordLabel => 'पासवर्ड';

  @override
  String get authConfirmPasswordLabel => 'पासवर्डची पुष्टी करा';

  @override
  String get authFullNameLabel => 'पूर्ण नाव';

  @override
  String get authPhoneLabel => 'मोबाईल क्रमांक (ऐच्छिक)';

  @override
  String get authRecoveryQuestionLabel => 'ऑफलाइन पुनर्प्राप्ती प्रश्न';

  @override
  String get authRecoveryAnswerLabel => 'पुनर्प्राप्ती उत्तर';

  @override
  String get authRecoveryHint =>
      'सशुल्क SMS शिवाय ऑफलाइन पासवर्ड रीसेट करण्यासाठी वापरले जाते.';

  @override
  String get authSignInButton => 'साइन इन करा';

  @override
  String get authCreateAccountButton => 'खाते तयार करा';

  @override
  String get authForgotPasswordLink => 'पासवर्ड विसरलात?';

  @override
  String get authNoAccountPrompt => 'नवीन मालक आहात? खाते तयार करा';

  @override
  String get authHasAccountPrompt => 'आधीच नोंदणी केली आहे? साइन इन करा';

  @override
  String get authFindAccountButton => 'खाते शोधा';

  @override
  String get authResetPasswordButton => 'पासवर्ड रीसेट करा';

  @override
  String get authNewPasswordLabel => 'नवीन पासवर्ड';

  @override
  String get authCurrentPasswordLabel => 'सध्याचा पासवर्ड';

  @override
  String get authChangePasswordTitle => 'पासवर्ड बदला';

  @override
  String get authLogoutButton => 'लॉग आउट';

  @override
  String get authLogoutConfirmTitle => 'लॉग आउट करायचे का?';

  @override
  String get authLogoutConfirmBody =>
      'तुमच्या स्थानिक ऑफलाइन नोंदी या डिव्हाइसवर सुरक्षित राहतील.';

  @override
  String get authProfileUpdated => 'मालक प्रोफाइल अद्ययावत झाले.';

  @override
  String get authPasswordChanged => 'पासवर्ड यशस्वीरित्या बदलला.';

  @override
  String get authPasswordResetSuccess =>
      'पासवर्ड यशस्वीरित्या रीसेट झाला. कृपया साइन इन करा.';

  @override
  String get valRequired => 'हे क्षेत्र आवश्यक आहे';

  @override
  String get valEmailEmpty => 'कृपया तुमचा ईमेल पत्ता प्रविष्ट करा';

  @override
  String get valEmailInvalid => 'कृपया वैध ईमेल पत्ता प्रविष्ट करा';

  @override
  String get valMobileEmpty => 'कृपया मोबाईल क्रमांक प्रविष्ट करा';

  @override
  String get valMobileInvalid =>
      'वैध १०-अंकी भारतीय मोबाईल क्रमांक प्रविष्ट करा';

  @override
  String get valPasswordEmpty => 'कृपया पासवर्ड प्रविष्ट करा';

  @override
  String get valPasswordMinLength => 'पासवर्ड किमान ८ अक्षरांचा असावा';

  @override
  String get valPasswordsMismatch => 'पासवर्ड जुळत नाहीत';

  @override
  String get errEmailExists => 'या ईमेलसह खाते आधीच अस्तित्वात आहे.';

  @override
  String get errInvalidCredentials => 'चुकीचा ईमेल किंवा पासवर्ड.';

  @override
  String get errOwnerNotFound => 'या ईमेलसह कोणतेही मालक खाते सापडले नाही.';

  @override
  String get errRecoveryNotConfigured =>
      'या खात्यासाठी ऑफलाइन पुनर्प्राप्ती प्रश्न सेट केलेला नाही.';

  @override
  String get errInvalidRecoveryAnswer => 'पुनर्प्राप्ती उत्तर जुळत नाही.';

  @override
  String get errWrongCurrentPassword => 'सध्याचा पासवर्ड चुकीचा आहे.';

  @override
  String get propTypeHouse => 'निवासी घर';

  @override
  String get propTypeApartment => 'फ्लॅट / अपार्टमेंट';

  @override
  String get propTypeBuilding => 'इमारत';

  @override
  String get propTypePg => 'पीजी (PG)';

  @override
  String get propTypeHostel => 'हॉस्टेल';

  @override
  String get propTypeCommercial => 'व्यावसायिक मालमत्ता';

  @override
  String get propTypeIndividualRooms => 'स्वतंत्र खोल्या';

  @override
  String get propTypeOther => 'इतर';

  @override
  String get roomTypeSingle => 'सिंगल खोली';

  @override
  String get roomTypeDouble => 'डबल शेअरिंग';

  @override
  String get roomTypeTriple => 'ट्रिपल शेअरिंग';

  @override
  String get roomTypeMultiple => 'मल्टीपल शेअरिंग';

  @override
  String get roomTypeFamily => 'कुटुंब खोली';

  @override
  String get roomTypeCommercial => 'व्यावसायिक खोली';

  @override
  String get propAddTitle => 'मालमत्ता जोडा';

  @override
  String get propEditTitle => 'मालमत्ता संपादित करा';

  @override
  String get propNameLabel => 'मालमत्तेचे नाव';

  @override
  String get propTypeLabel => 'मालमत्तेचा प्रकार';

  @override
  String get propAddressLabel => 'पत्ता';

  @override
  String get propCityLabel => 'शहर';

  @override
  String get propStateLabel => 'राज्य';

  @override
  String get propPinCodeLabel => 'पिन कोड';

  @override
  String get propDescriptionLabel => 'वर्णन (ऐच्छिक)';

  @override
  String get propBuildingsCountLabel => 'इमारतींची संख्या';

  @override
  String get propFloorsCountLabel => 'मजल्यांची संख्या';

  @override
  String get propContactLabel => 'संपर्क तपशील (ऐच्छिक)';

  @override
  String get propShowArchived => 'संग्रहित दाखवा';

  @override
  String get propArchivedBadge => 'संग्रहित';

  @override
  String get propArchiveAction => 'मालमत्ता संग्रहित करा';

  @override
  String get propUnarchiveAction => 'मालमत्ता पुनर्संचयित करा';

  @override
  String get propDeleteAction => 'मालमत्ता हटवा';

  @override
  String get propDeleteConfirmTitle => 'मालमत्ता कायमची हटवायची का?';

  @override
  String get propDeleteConfirmBody =>
      'कोणत्याही खोल्या, भाडेकरू किंवा आर्थिक नोंदी नसतील तरच हटवता येईल.';

  @override
  String get propArchiveConfirmTitle => 'मालमत्ता संग्रहित करायची का?';

  @override
  String get propArchiveConfirmBody =>
      'संग्रहित मालमत्ता सक्रिय यादीतून लपवली जाते, पण सर्व इतिहास सुरक्षित राहतो.';

  @override
  String get buildingAddTitle => 'इमारत जोडा';

  @override
  String get buildingEditTitle => 'इमारत संपादित करा';

  @override
  String get buildingNameLabel => 'इमारतीचे नाव';

  @override
  String get buildingsSectionTitle => 'इमारती';

  @override
  String get floorAddTitle => 'मजला जोडा';

  @override
  String get floorEditTitle => 'मजला संपादित करा';

  @override
  String get floorNameLabel => 'मजल्याचे नाव (उदा. तळमजला)';

  @override
  String get floorNumberLabel => 'मजला क्रमांक';

  @override
  String get floorsSectionTitle => 'मजले';

  @override
  String get defaultGroundFloorName => 'तळमजला';

  @override
  String get roomAddTitle => 'खोली जोडा';

  @override
  String get roomEditTitle => 'खोली संपादित करा';

  @override
  String get roomNumberLabel => 'खोली क्रमांक';

  @override
  String get roomNameLabel => 'खोलीचे नाव (ऐच्छिक)';

  @override
  String get roomTypeLabel => 'खोलीचा प्रकार';

  @override
  String get roomCapacityLabel => 'कमाल भाडेकरू क्षमता';

  @override
  String get roomMonthlyRentLabel => 'डीफॉल्ट मासिक भाडे (₹)';

  @override
  String get roomDepositLabel => 'डीफॉल्ट अनामत रक्कम (₹)';

  @override
  String get roomDueDayLabel => 'दरमहा देय दिवस (१–२८)';

  @override
  String get roomMaintenanceToggle => 'देखभाल सुरू आहे';

  @override
  String get roomsSectionTitle => 'खोल्या';

  @override
  String roomOccupancySummary(int occupied, int capacity) {
    return '$occupied / $capacity व्यापलेले';
  }

  @override
  String get roomCurrentOccupantsTitle => 'सध्याचे भाडेकरू';

  @override
  String get roomNoOccupants => 'सध्या या खोलीत कोणतेही सक्रिय भाडेकरू नाहीत.';

  @override
  String get roomDeleteConfirmTitle => 'खोली हटवायची का?';

  @override
  String get roomDeleteConfirmBody =>
      'कोणताही भाडे इतिहास नसलेल्या खोल्याच हटवता येतात.';

  @override
  String get valInvalidPin => 'वैध ६-अंकी पिन कोड प्रविष्ट करा';

  @override
  String get valInvalidAmount => 'वैध रक्कम प्रविष्ट करा';

  @override
  String get valPositiveInt => 'किमान १ किंवा अधिक पूर्ण संख्या प्रविष्ट करा';

  @override
  String get valDueDayRange => 'देय दिवस १ ते २८ दरम्यान असावा';

  @override
  String get errPropActiveTenantsArchive =>
      'सक्रिय भाडेकरू असताना मालमत्ता संग्रहित करता येत नाही.';

  @override
  String get errCannotDeleteDependencies =>
      'हटवता येत नाही: संबंधित खोल्या किंवा आर्थिक नोंदी अस्तित्वात आहेत.';

  @override
  String get errCapacityBelowOccupancy =>
      'कमाल क्षमता सध्याच्या भाडेकरूंच्या संख्येपेक्षा कमी असू शकत नाही.';

  @override
  String get errDuplicateRoomNumber =>
      'या मालमत्तेत हा खोली क्रमांक आधीच अस्तित्वात आहे.';

  @override
  String get tenantRegisterTitle => 'भाडेकरू नोंदवा';

  @override
  String get tenantEditTitle => 'भाडेकरू संपादित करा';

  @override
  String get tenantProfileTitle => 'भाडेकरू प्रोफाइल';

  @override
  String get tenantFilterAll => 'सर्व';

  @override
  String get tenantFilterActive => 'सक्रिय';

  @override
  String get tenantFilterPrevious => 'मागील';

  @override
  String get tenantFilterProperty => 'सर्व मालमत्ता';

  @override
  String get tenantFilterRoom => 'सर्व खोल्या';

  @override
  String get tenantPhotoLabel => 'प्रोफाइल फोटो (ओळखपत्र फोटो नाही)';

  @override
  String get tenantTakePhoto => 'फोटो काढा';

  @override
  String get tenantChooseGallery => 'गॅलरी';

  @override
  String get tenantRemovePhoto => 'काढा';

  @override
  String get tenantAltMobileLabel => 'पर्यायी मोबाईल (ऐच्छिक)';

  @override
  String get tenantEmergencyContactLabel => 'आपत्कालीन संपर्क (ऐच्छिक)';

  @override
  String get tenantDobLabel => 'जन्मतारीख (ऐच्छिक)';

  @override
  String get tenantGenderLabel => 'लिंग (ऐच्छिक)';

  @override
  String get tenantAddressLabel => 'निवासी पत्ता';

  @override
  String get tenantIdSectionTitle => 'ओळखपत्र माहिती (फक्त मजकूर)';

  @override
  String get tenantIdTypeLabel => 'ओळखपत्राचा प्रकार';

  @override
  String get tenantIdNumberLabel => 'ओळखपत्र क्रमांक';

  @override
  String get tenantIdVerifiedLabel => 'पडताळणी पूर्ण';

  @override
  String get tenantIdUnverifiedLabel => 'पडताळणी प्रलंबित';

  @override
  String get tenantAadhaarNotice =>
      'UIDAI गोपनीयता: आधारचे फक्त शेवटचे ४ अंक (XXXX-XXXX-1234) जतन केले जातात. कागदपत्र फोटो अपलोड करू नका.';

  @override
  String get tenantConsentLabel =>
      'भाडे व्यवस्थापनासाठी प्रोफाइल फोटो आणि वैयक्तिक माहिती साठवण्यास भाडेकरूची संमती आहे.';

  @override
  String get tenantConsentRequired =>
      'जतन करण्यापूर्वी भाडेकरूची संमती निश्चित करा.';

  @override
  String get tenantAssignRoomToggle => 'आत्ताच खोली नेमा (चेक-इन)';

  @override
  String get tenantJoiningDateLabel => 'सामील होण्याची तारीख';

  @override
  String get tenantAgreedRentLabel => 'मासिक भाडे (₹)';

  @override
  String get tenantAgreedDepositLabel => 'अनामत रक्कम (₹)';

  @override
  String get tenantCallAction => 'कॉल करा';

  @override
  String get tenantWhatsAppAction => 'WhatsApp';

  @override
  String get tenantHistoryTitle => 'भाडेकरू इतिहास';

  @override
  String get tenantNoHistory => 'अद्याप कोणत्याही खोलीचा भाडे इतिहास नाही.';

  @override
  String get tenantRevealId => 'पूर्ण क्रमांक पहा';

  @override
  String get tenantHideId => 'लपवा';

  @override
  String get tenantActiveBadge => 'सक्रिय';

  @override
  String get tenantPastBadge => 'मागील';

  @override
  String get tenantMonthlyLabel => 'भाडे';

  @override
  String get tenantReceivedLabel => 'जमा';

  @override
  String get tenantPendingLabel => 'बाकी';

  @override
  String get idTypeAadhaar => 'आधार (फक्त मास्क संदर्भ)';

  @override
  String get idTypePan => 'पॅन कार्ड';

  @override
  String get idTypeVoterId => 'मतदार ओळखपत्र';

  @override
  String get idTypeDrivingLicence => 'ड्रायव्हिंग लायसन्स';

  @override
  String get idTypePassport => 'पासपोर्ट';

  @override
  String get idTypeOther => 'इतर अनुमत ओळखपत्र';

  @override
  String get errRoomMaintenance => 'ही खोली सध्या देखभालीखाली आहे.';

  @override
  String get errRoomFull => 'या खोलीची कमाल क्षमता पूर्ण झाली आहे.';

  @override
  String get errTenantAlreadyActive => 'हा भाडेकरू आधीच एका सक्रिय खोलीत आहे.';

  @override
  String get errCameraDenied => 'फोटो काढण्यासाठी कॅमेरा परवानगी आवश्यक आहे.';

  @override
  String get checkInSelectTenant => 'भाडेकरू निवडा (नवीन किंवा पुन्हा सामील)';

  @override
  String get checkInNoEligibleTenants =>
      'कोणताही मोकळा भाडेकरू उपलब्ध नाही. प्रथम भाडेकरू नोंदवा.';

  @override
  String get checkInSelectRoom => 'मालमत्ता आणि खोली निवडा';

  @override
  String get checkInDepositPaidNow => 'आत्ता मिळालेली अनामत (₹)';

  @override
  String get checkInAgreementNotes => 'करार टीप (ऐच्छिक)';

  @override
  String get checkInSuccess => 'भाडेकरूचे चेक-इन यशस्वी झाले.';

  @override
  String get checkInRejoinAction => 'चेक-इन / पुन्हा सामील';

  @override
  String get checkOutSelectTenancy => 'सक्रिय भाडेकरू निवडा';

  @override
  String get checkOutNoActiveTenancies =>
      'चेक-आउट करण्यासाठी कोणताही सक्रिय भाडेकरू नाही.';

  @override
  String get checkOutDateLabel => 'चेक-आउट तारीख';

  @override
  String get checkOutReasonLabel => 'सोडण्याचे कारण (ऐच्छिक)';

  @override
  String get checkOutPendingRentLabel => 'प्रलंबित भाडे';

  @override
  String get checkOutDepositHeldLabel => 'जमा असलेली अनामत रक्कम';

  @override
  String get checkOutDeductionsLabel => 'वजावट रक्कम (₹)';

  @override
  String get checkOutDeductionReasonLabel => 'वजावटीचे कारण (ऐच्छिक)';

  @override
  String get checkOutRefundAmountLabel => 'परतावा रक्कम';

  @override
  String get checkOutRefundDateLabel => 'परतावा तारीख';

  @override
  String get checkOutRefundMethodLabel => 'परतावा पद्धत';

  @override
  String get checkOutConfirmButton => 'चेक-आउट आणि अंतिम हिशोब पूर्ण करा';

  @override
  String get checkOutSuccess =>
      'चेक-आउट पूर्ण झाले. सर्व आर्थिक इतिहास सुरक्षित आहे.';

  @override
  String get transferOldRoomLabel => 'सध्याची खोली';

  @override
  String get transferNewRoomLabel => 'नवीन मालमत्ता आणि खोली';

  @override
  String get transferDateLabel => 'बदलाची तारीख';

  @override
  String get transferNewRentLabel => 'नवीन मासिक भाडे (₹)';

  @override
  String get transferReasonLabel => 'खोली बदलण्याचे कारण (ऐच्छिक)';

  @override
  String get transferConfirmButton => 'खोली बदला';

  @override
  String get transferSuccess => 'खोली यशस्वीरित्या बदलली.';

  @override
  String get payMethodCash => 'रोख';

  @override
  String get payMethodUpi => 'UPI';

  @override
  String get payMethodBank => 'बँक ट्रान्सफर';

  @override
  String get payMethodOther => 'इतर';

  @override
  String get errSameRoomTransfer =>
      'कृपया सध्याच्या खोलीपेक्षा वेगळी खोली निवडा.';

  @override
  String get errAlreadyCheckedOut => 'हा भाडेकरार आधीच बंद झाला आहे.';

  @override
  String get rentGenerateButton => 'भाडे तयार करा';

  @override
  String get rentProrateOption =>
      'महिन्यामधील प्रवेश / चेक-आउट प्रमाणे प्रमाणबद्ध गणना करा';

  @override
  String rentGeneratedCount(int count) {
    return '$count मासिक भाडे नोंदी तयार केल्या.';
  }

  @override
  String get rentDuesTab => 'मासिक येणे';

  @override
  String get paymentHistoryTab => 'देयक इतिहास';

  @override
  String get paymentRecordTitle => 'देयक नोंदवा';

  @override
  String get paymentAmountLabel => 'प्राप्त रक्कम (₹)';

  @override
  String get paymentDateLabel => 'देयक तारीख';

  @override
  String get paymentMethodLabel => 'देयक पद्धत';

  @override
  String get paymentReferenceLabel => 'व्यवहार संदर्भ / UPI आयडी (ऐच्छिक)';

  @override
  String get paymentNotesLabel => 'टीप (ऐच्छिक)';

  @override
  String get paymentTargetRentLabel => 'येथे समायोजित करा';

  @override
  String get paymentAutoFifoOption =>
      'सर्वात जुन्या बाकी बिलांवर आपोआप लागू करा (FIFO)';

  @override
  String get paymentRecordedSuccess => 'देयक यशस्वीरित्या नोंदवले.';

  @override
  String get paymentReverseAction => 'रद्द नोंद (Reverse)';

  @override
  String get paymentReverseConfirmTitle => 'हे देयक रिव्हर्स करायचे का?';

  @override
  String get paymentReverseConfirmBody =>
      'यामुळे इतिहास न पुसता रिव्हर्सल नोंद तयार होईल आणि बाकी रक्कम पुन्हा दिसेल.';

  @override
  String get paymentReversalReasonLabel => 'रिव्हर्सलचे कारण';

  @override
  String get paymentReversedSuccess => 'रिव्हर्सल नोंद जतन केली.';

  @override
  String get paymentReversedBadge => 'रिव्हर्स केलेले';

  @override
  String get paymentReversalEntryBadge => 'रिव्हर्सल';

  @override
  String get payNowButton => 'भरा';

  @override
  String get rentProratedBadge => 'प्रमाणबद्ध';

  @override
  String get rentDueDateLabel => 'देय';

  @override
  String get depositExpectedLabel => 'अपेक्षित';

  @override
  String get depositReceivedLabel => 'प्राप्त';

  @override
  String get depositHeldLabel => 'ठेवलेली शिल्लक';

  @override
  String get depositRefundedLabel => 'परतावा';

  @override
  String get depositDeductedLabel => 'वजावट';

  @override
  String get depositRecordTxnButton => 'अनामत व्यवहार नोंदवा';

  @override
  String get depositTxnTypeReceived => 'प्राप्त';

  @override
  String get depositTxnTypeDeduction => 'वजावट';

  @override
  String get depositTxnTypeRefund => 'परतावा';

  @override
  String get depositEmptyTitle => 'अद्याप कोणतीही अनामत नोंद नाही';

  @override
  String get depositEmptySubtitle =>
      'भाडेकरू चेक-इन केल्यावर अनामत खाते आपोआप तयार होते.';

  @override
  String get errExceedsPendingRent =>
      'देयक रक्कम एकूण प्रलंबित भाड्यापेक्षा जास्त आहे.';

  @override
  String get errNoPendingRent =>
      'समायोजित करण्यासाठी कोणतेही प्रलंबित भाडे नाही.';

  @override
  String get errAlreadyReversed => 'हे देयक आधीच रिव्हर्स केलेले आहे.';

  @override
  String get kpiBuildings => 'इमारती';

  @override
  String get kpiFloors => 'मजले';

  @override
  String get kpiTotalCapacity => 'एकूण क्षमता';

  @override
  String get kpiOccupiedRooms => 'व्यापलेल्या खोल्या';

  @override
  String get kpiVacantRooms => 'रिकाम्या खोल्या';

  @override
  String get chartMonthlyCollection => 'मासिक वसुली (मागील ६ महिने)';

  @override
  String get chartYearlyCollection => 'वार्षिक वसुली';

  @override
  String get chartOccupancy => 'खोली वापर स्थिती';

  @override
  String get chartExpectedLegend => 'अपेक्षित';

  @override
  String get chartCollectedLegend => 'जमा';

  @override
  String get sectionRecentPayments => 'अलीकडील देयके';

  @override
  String get sectionRecentTenants => 'अलीकडील भाडेकरू नोंदणी';

  @override
  String get sectionUpcomingDue => 'येणाऱ्या भाडे देय तारखा (७ दिवस)';

  @override
  String get sectionOverdueAlerts => 'थकित भाडे सूचना';

  @override
  String get noAlertsMessage => 'कोणतीही थकित किंवा येणारी सूचना नाही.';

  @override
  String get expenseAddTitle => 'खर्च जोडा';

  @override
  String get expenseEditTitle => 'खर्च संपादित करा';

  @override
  String get expenseTitleLabel => 'खर्चाचे शीर्षक';

  @override
  String get expenseCategoryLabel => 'प्रकार';

  @override
  String get expenseDateLabel => 'खर्चाची तारीख';

  @override
  String get expenseRoomOptionalLabel => 'खोली (ऐच्छिक)';

  @override
  String get expenseAllRoomsOption => 'संपूर्ण मालमत्ता';

  @override
  String get expenseEmptyTitle => 'अद्याप कोणताही खर्च नोंदवलेला नाही';

  @override
  String get expenseEmptySubtitle =>
      'वीज, पाणी, दुरुस्ती, देखभाल आणि इतर मालमत्ता खर्च येथे नोंदवा.';

  @override
  String get expenseCatElectricity => 'वीज';

  @override
  String get expenseCatWater => 'पाणी';

  @override
  String get expenseCatRepairs => 'दुरुस्ती';

  @override
  String get expenseCatMaintenance => 'देखभाल';

  @override
  String get expenseCatCleaning => 'स्वच्छता';

  @override
  String get expenseCatPainting => 'रंगकाम';

  @override
  String get expenseCatPlumbing => 'प्लंबिंग';

  @override
  String get expenseCatSecurity => 'सुरक्षा';

  @override
  String get expenseCatOther => 'इतर';

  @override
  String get receiptViewAction => 'पावती';

  @override
  String get receiptPreviewTitle => 'भाडे पावती';

  @override
  String get shareAction => 'शेअर करा';

  @override
  String get exportPdfAction => 'PDF निर्यात';

  @override
  String get exportExcelAction => 'Excel निर्यात';

  @override
  String get reportEmptyData => 'निवडलेल्या फिल्टरशी जुळणारा डेटा नाही.';

  @override
  String get reportAllYears => 'सर्व वर्षे';

  @override
  String get reportAllMonths => 'सर्व महिने';

  @override
  String get reportDateRangeLabel => 'सानुकूल तारीख कालावधी';

  @override
  String get repMonthlyRent => 'मासिक भाडे वसुली';

  @override
  String get repYearlyRent => 'वार्षिक भाडे वसुली';

  @override
  String get repPaidRent => 'भरलेले भाडे अहवाल';

  @override
  String get repUnpaidRent => 'न भरलेले भाडे अहवाल';

  @override
  String get repPartialPayment => 'आंशिक देयक अहवाल';

  @override
  String get repOverdueRent => 'थकित भाडे अहवाल';

  @override
  String get repTenantWise => 'भाडेकरू-निहाय अहवाल';

  @override
  String get repPropertyWise => 'मालमत्ता-निहाय वसुली';

  @override
  String get repRoomWise => 'खोली-निहाय वसुली';

  @override
  String get repOutstanding => 'थकबाकी अहवाल';

  @override
  String get repDeposit => 'अनामत रक्कम अहवाल';

  @override
  String get repExpense => 'खर्च अहवाल';

  @override
  String get repCheckIn => 'चेक-इन अहवाल';

  @override
  String get repCheckOut => 'चेक-आउट अहवाल';

  @override
  String get repTenantHistory => 'भाडेकरू इतिहास अहवाल';

  @override
  String get repFinalSettlement => 'अंतिम हिशोब अहवाल';

  @override
  String get syncStatusTitle => 'क्लाउड सिंक आणि ऑफलाइन रांग';

  @override
  String get syncModeOfflineOnly =>
      'ऑफलाइन-फर्स्ट स्थानिक मोड (Firebase कॉन्फिगर केलेले नाही)';

  @override
  String get syncModeCloudReady => 'क्लाउड सिंक तयार';

  @override
  String get syncPendingCountLabel => 'प्रलंबित सिंक नोंदी';

  @override
  String get syncFailedCountLabel => 'अयशस्वी (पुन्हा प्रयत्न होईल)';

  @override
  String get syncSyncedCountLabel => 'सिंक झालेल्या नोंदी';

  @override
  String get syncNowButton => 'आत्ता सिंक करा';

  @override
  String syncCompletedMessage(int pushed, int failed) {
    return 'सिंक पूर्ण: $pushed पाठवले, $failed अयशस्वी.';
  }

  @override
  String get syncSkippedOfflineMessage =>
      'सध्या ऑफलाइन स्थानिक मोड सुरू आहे. तुमचा SQLite डेटा सुरक्षित आहे.';

  @override
  String get notifRefreshButton => 'भाडे सूचना तपासा';

  @override
  String get notifAddCustomTitle => 'स्वतःची आठवण जोडा';

  @override
  String get notifTitleLabel => 'सूचना शीर्षक';

  @override
  String get notifBodyLabel => 'तपशील';

  @override
  String get notifPrefDueSoon => 'आगामी भाडे देय (३ दिवस आधी)';

  @override
  String get notifPrefDueToday => 'आज भाडे देय आहे';

  @override
  String get notifPrefOverdue => 'थकित भाडे';

  @override
  String get notifPrefPartial => 'आंशिक देयक प्रलंबित';

  @override
  String get notifPrefAgreement => 'करार समाप्ती (१५ दिवस आधी)';

  @override
  String get notifEmptyTitle => 'कोणत्याही सूचना नाहीत';

  @override
  String get notifEmptySubtitle => 'भाडे सूचना तपासा किंवा स्वतःची आठवण जोडा.';

  @override
  String get backupExportTitle => 'एनक्रिप्टेड बॅकअप तयार करा';

  @override
  String get backupRestoreTitle => 'एनक्रिप्टेड बॅकअप पुनर्संचयित करा';

  @override
  String get backupPassphraseLabel => 'बॅकअप पासफ्रेज (किमान ६ अक्षरे)';

  @override
  String get backupExportButton => 'बॅकअप तयार करून शेअर करा';

  @override
  String get backupRestoreButton => 'बॅकअप फाइल निवडा व पुनर्संचयित करा';

  @override
  String backupRestoredSuccess(int count) {
    return '$count नोंदी यशस्वीरित्या पुनर्संचयित झाल्या.';
  }

  @override
  String get backupPhoneTransferTitle => 'नवीन फोनवर डेटा कसा ट्रान्सफर करावा';

  @override
  String get backupPhoneTransferSteps =>
      '१. मजबूत पासफ्रेज देऊन \'बॅकअप तयार करून शेअर करा\' दाबा.\n२. .rmsbackup फाइल Google Drive किंवा USB वर जतन करा.\n३. नवीन फोनवर ॲप इन्स्टॉल करून लॉगिन करा.\n४. बॅकअप आणि पुनर्संचयित मधून फाइल निवडा आणि तोच पासफ्रेज टाका.';

  @override
  String get errBackupWeakPassphrase => 'पासफ्रेज किमान ६ अक्षरांचा असावा.';

  @override
  String get errBackupInvalidPassphrase =>
      'चुकीचा पासफ्रेज किंवा खराब झालेली बॅकअप फाइल.';

  @override
  String get errBackupCorruptFile => 'अवैध बॅकअप फाइल निवडली आहे.';

  @override
  String get privacySummaryTitle => 'गोपनीयता आणि डेटा सुरक्षा';

  @override
  String get privacyBulletLocal =>
      '• ऑफलाइन-फर्स्ट SQLite मुळे इंटरनेटशिवाय संपूर्ण काम चालते.';

  @override
  String get privacyBulletEncryption =>
      '• अनुमत ओळखपत्र क्रमांक (PAN, मतदार कार्ड, लायसन्स, पासपोर्ट) AES-GCM-256 ने एनक्रिप्टेड आहेत.';

  @override
  String get privacyBulletAadhaar =>
      '• UIDAI नियमांनुसार पूर्ण आधार क्रमांक किंवा ओळखपत्रांचे फोटो कधीही साठवले जात नाहीत.';

  @override
  String get privacyBulletBackup =>
      '• बॅकअप फाइल PBKDF2 + AES-GCM ने एनक्रिप्टेड असते.';

  @override
  String get privacyBulletZeroPaid =>
      '• कोणतीही सशुल्क SMS किंवा WhatsApp API सेवा वापरलेली नाही.';
}
