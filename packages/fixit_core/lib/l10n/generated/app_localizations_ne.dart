// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appName => 'फिक्सइट';

  @override
  String get tagline => 'प्रमाणित घरेलु सेवा, सधैं रेकर्डमा।';

  @override
  String get onboarding1Title => 'प्रमाणित पेशेवर खोज्नुहोस्';

  @override
  String get onboarding1Body => 'हरेक पेशेवरको के-के जाँच गरियो र कहिले, स्पष्ट हेर्नुहोस्।';

  @override
  String get onboarding2Title => 'काम प्रत्यक्ष ट्र्याक गर्नुहोस्';

  @override
  String get onboarding2Body => 'अनुरोधदेखि आगमनसम्म आफ्नो बुकिङ चरणबद्ध रूपमा हेर्नुहोस्।';

  @override
  String get onboarding3Title => 'तपाईंको वारेन्टी, सधैं रेकर्डमा';

  @override
  String get onboarding3Body =>
      'हरेक काम बिल र वारेन्टीसहितको रेकर्ड बन्छ, जसलाई एकै ट्यापमा दाबी गर्न सकिन्छ।';

  @override
  String get skip => 'छोड्नुहोस्';

  @override
  String get next => 'अर्को';

  @override
  String get getStarted => 'सुरु गरौं';

  @override
  String get welcomeTitle => 'तपाईं फिक्सइट कसरी प्रयोग गर्नुहुन्छ?';

  @override
  String get roleCustomerTitle => 'मलाई सेवा चाहियो';

  @override
  String get roleCustomerBody => 'प्लम्बर, इलेक्ट्रिसियन, सफाइ र अन्य सेवा बुक गर्नुहोस्।';

  @override
  String get roleProTitle => 'म सेवा दिन्छु';

  @override
  String get roleProBody => 'नजिकैका काम पाउनुहोस् र प्रमाणित प्रोफाइल बनाउनुहोस्।';

  @override
  String get signInTitle => 'साइन इन';

  @override
  String get signInSubtitle => 'आफ्नो इमेल र पासवर्डले साइन इन गर्नुहोस्।';

  @override
  String get emailLabel => 'इमेल';

  @override
  String get emailInvalid => 'मान्य इमेल ठेगाना लेख्नुहोस्';

  @override
  String get sendCode => 'कोड पठाउनुहोस्';

  @override
  String get or => 'वा';

  @override
  String get continueWithGoogle => 'Google बाट जारी राख्नुहोस्';

  @override
  String get demoLoginTitle => 'डेमो खाता (परीक्षणका लागि मात्र)';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get showPassword => 'पासवर्ड देखाउनुहोस्';

  @override
  String get hidePassword => 'पासवर्ड लुकाउनुहोस्';

  @override
  String get signIn => 'साइन इन';

  @override
  String get createAccountTitle => 'आफ्नो खाता बनाउनुहोस्';

  @override
  String get createAccountSubtitle => 'इमेल र पासवर्ड राखेर साइन अप गर्नुहोस्।';

  @override
  String get createAccount => 'खाता बनाउनुहोस्';

  @override
  String get noAccountPrompt => 'Fixit मा नयाँ हुनुहुन्छ?';

  @override
  String get haveAccountPrompt => 'पहिले नै खाता छ?';

  @override
  String get passwordTooShort => 'कम्तीमा ६ अक्षर राख्नुहोस्';

  @override
  String get confirmEmailSent => 'खाता पक्का गर्न इमेल हेर्नुहोस्, अनि साइन इन गर्नुहोस्।';

  @override
  String get verifyTitle => 'आफ्नो कोड लेख्नुहोस्';

  @override
  String verifyBody(String email) {
    return 'हामीले $email मा ६ अंकको कोड पठाएका छौं।';
  }

  @override
  String get codeLabel => '६ अंकको कोड';

  @override
  String get codeInvalid => 'कोडमा ६ अंक हुन्छन्';

  @override
  String get verify => 'प्रमाणित गर्नुहोस्';

  @override
  String get resendCode => 'नयाँ कोड पठाउनुहोस्';

  @override
  String get codeSent => 'कोड पठाइयो';

  @override
  String get profileSetupTitle => 'आफ्नो प्रोफाइल बनाउनुहोस्';

  @override
  String get fullNameLabel => 'पूरा नाम';

  @override
  String get fieldRequired => 'आवश्यक';

  @override
  String get phoneLabel => 'मोबाइल नम्बर';

  @override
  String get phoneHint => '98XXXXXXXX';

  @override
  String get phoneInvalid => '९७ वा ९८ बाट सुरु हुने नेपाली मोबाइल नम्बर लेख्नुहोस्';

  @override
  String get languageLabel => 'भाषा';

  @override
  String get addressSection => 'तपाईंको ठेगाना';

  @override
  String get proAreaSection => 'तपाईं कहाँ आधारित हुनुहुन्छ';

  @override
  String get districtLabel => 'जिल्ला';

  @override
  String get areaLabel => 'क्षेत्र';

  @override
  String get wardToleLabel => 'वडा / टोल';

  @override
  String get wardToleHint => 'जस्तै: वडा १०, शान्तिनगर';

  @override
  String get landmarkLabel => 'चिनारी स्थान';

  @override
  String get landmarkHint => 'जस्तै: एभरेस्ट बैंकको अगाडि, निलो गेट';

  @override
  String get landmarkHelp => 'पेशेवरलाई तपाईंको घर भेट्टाउन मद्दत गर्छ';

  @override
  String get saveAndContinue => 'सेभ गरेर अगाडि बढ्नुहोस्';

  @override
  String get privacyNotice =>
      'तपाईंको डाटा नेपालको वैयक्तिक गोपनीयता ऐन, २०७५ अनुसार व्यवस्थापन गरिन्छ।';

  @override
  String get districtKathmandu => 'काठमाडौं';

  @override
  String get districtLalitpur => 'ललितपुर';

  @override
  String get districtBhaktapur => 'भक्तपुर';

  @override
  String greeting(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get searchHint => 'के बनाउनु छ?';

  @override
  String get categoriesTitle => 'सेवाहरू';

  @override
  String get warrantiesExpiringTitle => 'छिट्टै सकिने वारेन्टी';

  @override
  String get noWarrantiesExpiring => 'आगामी ७ दिनमा कुनै वारेन्टी सकिँदैन।';

  @override
  String get rewardsTitle => 'पुरस्कार';

  @override
  String rewardsPoints(int points) {
    return '$points अंक';
  }

  @override
  String get navHome => 'गृह';

  @override
  String get navBookings => 'बुकिङ';

  @override
  String get navRecords => 'रेकर्ड';

  @override
  String get navStore => 'पसल';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String comingInPhase(String phase) {
    return 'चरण $phase मा आउँदैछ';
  }

  @override
  String get settingsTitle => 'सेटिङ';

  @override
  String get appearance => 'रूप';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get noCategories => 'अहिले कुनै सेवा उपलब्ध छैन। ताजा गर्न तल तान्नुहोस्।';

  @override
  String get loading => 'लोड हुँदैछ';

  @override
  String get retry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get errorGeneric => 'केही गडबड भयो।';

  @override
  String get errorOffline => 'तपाईं अफलाइन हुनुहुन्छ। इन्टरनेट जाँचेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get proDashboardTitle => 'ड्यासबोर्ड';

  @override
  String get verificationTitle => 'प्रमाणीकरण';

  @override
  String get verificationDraft => 'अझै पेश गरिएको छैन। काम पाउन आफ्ना कागजात अपलोड गर्नुहोस्।';

  @override
  String get verificationPending => 'समीक्षा हुँदैछ। सकिएपछि हामी जानकारी दिनेछौं।';

  @override
  String get verificationApproved => 'स्वीकृत। तपाईं काम पाउन सक्नुहुन्छ।';

  @override
  String get verificationNeedsInfo => 'थप जानकारी चाहिन्छ।';

  @override
  String get verificationRejected => 'स्वीकृत भएन।';

  @override
  String get fixitTeamBadge => 'फिक्सइट टिम';

  @override
  String get fixitTeamBadgeLong => 'फिक्सइटद्वारा नियुक्त र तालिमप्राप्त';

  @override
  String get staffOnlyTitle => 'एडमिन कन्सोल प्रयोग गर्नुहोस्';

  @override
  String get staffOnlyBody =>
      'एडमिन खाताहरू यो एपमा होइन, वेबको फिक्सइट एडमिन कन्सोलमा साइन इन गर्छन्।';

  @override
  String get configMissingTitle => 'फिक्सइट कन्फिगर गरिएको छैन';

  @override
  String get configMissingBody =>
      'यो बिल्डमा Supabase सेटिङ छैन। यसरी चलाउनुहोस्:\nflutter run --dart-define-from-file=.env';

  @override
  String get continueLabel => 'जारी राख्नुहोस्';

  @override
  String get back => 'पछाडि';

  @override
  String get alreadyHaveAccount => 'पहिले नै खाता छ?';

  @override
  String get welcomeSubtitle => 'तपाईंलाई मिल्ने अनुभव छान्नुहोस्।';

  @override
  String get orContinueWithEmail => 'वा इमेलबाट जारी राख्नुहोस्';

  @override
  String get secureNetwork => 'इन्क्रिप्टेड र प्रमाणित सेवा सञ्जाल';

  @override
  String get illoPlumbing => 'प्लम्बिङ';

  @override
  String get illoElectrical => 'बिजुली';

  @override
  String get illoVerifiedPros => 'प्रमाणित पेशेवर';

  @override
  String get illoRecordSaved => 'बिल र वारेन्टी सुरक्षित';

  @override
  String get stepRequested => 'अनुरोध';

  @override
  String get stepAccepted => 'स्वीकृत';

  @override
  String get stepOnTheWay => 'बाटोमा';

  @override
  String get stepRepairing => 'मर्मत';

  @override
  String get stepDone => 'सम्पन्न';

  @override
  String get profileSetupSubtitle =>
      'यसले तपाईंको फिक्सइट घरायसी सेवा अनुभवलाई व्यक्तिगत बनाउन मद्दत गर्छ।';

  @override
  String get seeAll => 'सबै हेर्नुहोस्';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'भोलि';

  @override
  String get yesterday => 'हिजो';

  @override
  String get ok => 'ठिक छ';

  @override
  String get yes => 'हो';

  @override
  String get no => 'होइन';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get save => 'सेभ गर्नुहोस्';

  @override
  String get saved => 'सेभ भयो';

  @override
  String get edit => 'सम्पादन';

  @override
  String get delete => 'मेटाउनुहोस्';

  @override
  String get remove => 'हटाउनुहोस्';

  @override
  String get apply => 'लागू गर्नुहोस्';

  @override
  String get change => 'परिवर्तन';

  @override
  String get send => 'पठाउनुहोस्';

  @override
  String get view => 'हेर्नुहोस्';

  @override
  String get all => 'सबै';

  @override
  String get free => 'निःशुल्क';

  @override
  String get home => 'घर';

  @override
  String get search => 'खोज्नुहोस्';

  @override
  String get book => 'बुक गर्नुहोस्';

  @override
  String get bookNow => 'अहिले बुक गर्नुहोस्';

  @override
  String get claim => 'दाबी';

  @override
  String get redeem => 'प्रयोग गर्नुहोस्';

  @override
  String get points => 'पोइन्ट';

  @override
  String get pts => 'पोइन्ट';

  @override
  String get total => 'जम्मा';

  @override
  String get subtotal => 'उप-जम्मा';

  @override
  String get discount => 'छुट';

  @override
  String get paid => 'तिरिएको';

  @override
  String get decrease => 'घटाउनुहोस्';

  @override
  String get increase => 'बढाउनुहोस्';

  @override
  String quantityLabel(int count) {
    return 'संख्या $count';
  }

  @override
  String ratingLabel(String rating) {
    return '५ मध्ये $rating रेटिङ';
  }

  @override
  String stepOf(String step, String total) {
    return 'चरण $step / $total';
  }

  @override
  String bsLabel(String date) {
    return 'वि.सं. $date';
  }

  @override
  String get navRewards => 'रिवार्ड';

  @override
  String get notifications => 'सूचनाहरू';

  @override
  String get markAllRead => 'सबै पढियो';

  @override
  String get noNotifications => 'अहिलेसम्म कुनै सूचना छैन';

  @override
  String get unread => 'नपढिएको';

  @override
  String get takePhoto => 'फोटो खिच्नुहोस्';

  @override
  String get chooseFromGallery => 'ग्यालरीबाट छान्नुहोस्';

  @override
  String photoNumber(int n) {
    return 'फोटो $n';
  }

  @override
  String get removePhoto => 'फोटो हटाउनुहोस्';

  @override
  String get addPhotos => 'फोटो थप्नुहोस्';

  @override
  String get addPhotosTitle => 'फोटो (ऐच्छिक, ४ सम्म)';

  @override
  String get addPhotosBody => 'फोटोले पेशेवरलाई सही सामान ल्याउन मद्दत गर्छ।';

  @override
  String get bookService => 'सेवा बुक गर्नुहोस्';

  @override
  String get cancelBookingFlow => 'बुकिङ बन्द गर्नुहोस्';

  @override
  String get chooseService => 'सेवा छान्नुहोस्';

  @override
  String chooseServiceIn(String category) {
    return '$category मा के चाहियो?';
  }

  @override
  String get chooseServiceBody =>
      'मूल्य फिक्सिटले तोकेको अनुमान हो। काम सकिएपछि अन्तिम रकम तिर्नुहुन्छ।';

  @override
  String get noServices => 'यो श्रेणीमा अहिले कुनै सेवा छैन';

  @override
  String warrantyDays(int days) {
    return '$days दिनको वारेन्टी';
  }

  @override
  String get describeTitle => 'समस्या बताउनुहोस्';

  @override
  String get whatsWrong => 'के समस्या छ?';

  @override
  String get describeLabel => 'अरू केही? (ऐच्छिक)';

  @override
  String get describeHint => 'जस्तै: भान्साको धारा पूरा बन्द गर्दा पनि चुहिन्छ';

  @override
  String get describeNeedOne => 'कम्तीमा एउटा विकल्प छान्नुहोस् वा केही शब्द लेख्नुहोस्।';

  @override
  String get urgentToday => 'जरुरी / आजै';

  @override
  String get urgentTodayBody => 'तपाईंको अनुरोधलाई प्राथमिकता दिन्छौं।';

  @override
  String get urgentFee => 'अत्यावश्यक शुल्क';

  @override
  String urgentFeeExtra(String amount) {
    return '+$amount अत्यावश्यक शुल्क';
  }

  @override
  String get fixitTeamOption => 'Fixit टिम (हाम्रै कर्मचारी)';

  @override
  String fixitTeamOptionBody(String when) {
    return 'Fixit ले नियुक्त र तालिम दिएका, Fixit को वारेन्टीसहित। सबैभन्दा छिटो: $when';
  }

  @override
  String get pickTimeTitle => 'समय छान्नुहोस्';

  @override
  String get asap => 'सकेसम्म चाँडो';

  @override
  String get asapBody => 'अर्को १–३ घण्टाभित्र';

  @override
  String asapWindow(String window) {
    return 'सकेसम्म चाँडो ($window)';
  }

  @override
  String get pickDateTime => 'मिति र समय छान्नुहोस्';

  @override
  String get pickDateTimeBody => 'प्रमाणित पेशेवर खाली भएको समय मात्र';

  @override
  String get addAddressFirst => 'पहिले ठेगाना थप्नुहोस्';

  @override
  String get noSlotsLeft => 'यो दिन कुनै समय बाँकी छैन';

  @override
  String get noSlotsLeftBody => 'अर्को दिन हेर्नुहोस्।';

  @override
  String prosFree(int count) {
    return '$count पेशेवर खाली';
  }

  @override
  String get slotFull => 'भरिएको';

  @override
  String get serviceAddress => 'सेवा ठेगाना';

  @override
  String get addNewAddress => 'नयाँ ठेगाना थप्नुहोस्';

  @override
  String get bookingDraftLost => 'यो बुकिङ पूरा भएन। फेरि सुरु गर्नुहोस्।';

  @override
  String get backToHome => 'गृहपृष्ठमा फर्कनुहोस्';

  @override
  String get chooseProTitle => 'पेशेवर छान्नुहोस्';

  @override
  String get letFixitChoose => 'फिक्सिटलाई उत्तम पेशेवर छान्न दिनुहोस्';

  @override
  String get letFixitChooseBody => 'खाली, नजिकको र उच्च रेटिङ भएको पेशेवर';

  @override
  String jobsDone(int count) {
    return '$count काम';
  }

  @override
  String kmAway(String km) {
    return '$km कि.मि. टाढा';
  }

  @override
  String estimate(String price) {
    return 'अनुमानित $price';
  }

  @override
  String get viewProfile => 'प्रोफाइल हेर्नुहोस्';

  @override
  String get badgeId => 'परिचय प्रमाणित';

  @override
  String get badgeTrade => 'सीप प्रमाणित';

  @override
  String get badgePolice => 'प्रहरी प्रतिवेदन';

  @override
  String get badgeBackground => 'पृष्ठभूमि जाँच';

  @override
  String get fixitTeamWillHandle => 'फिक्सिट टिमले सम्हाल्छ';

  @override
  String get fixitTeamWillHandleBody =>
      'अहिले कुनै स्वतन्त्र पेशेवर खाली छैन। तालिमप्राप्त फिक्सिट टिमका पेशेवर तपाईंको घर आउनुहुन्छ।';

  @override
  String get priceLabel => 'मूल्य';

  @override
  String get warrantyLabel => 'वारेन्टी';

  @override
  String get fixitTeamWarranty => 'फिक्सिटको ग्यारेन्टी';

  @override
  String get earliestVisit => 'छिटोमा आउने समय';

  @override
  String get noTeamThisWeek => 'अर्को ७ दिन कोही खाली छैन';

  @override
  String get fixitTeamAccepted => 'फिक्सिट टिम छानियो';

  @override
  String get acceptFixitTeam => 'फिक्सिट टिम स्वीकार गर्नुहोस्';

  @override
  String get pickAnotherTime => 'अर्को समय छान्नुहोस्';

  @override
  String get reviewConfirm => 'जाँचेर पुष्टि गर्नुहोस्';

  @override
  String get confirmBooking => 'बुकिङ पुष्टि गर्नुहोस्';

  @override
  String photosAttached(int count) {
    return '$count फोटो संलग्न';
  }

  @override
  String get photosNotUploaded => 'बुकिङ भयो, तर फोटो अपलोड हुन सकेन।';

  @override
  String get paymentMethod => 'भुक्तानी विधि';

  @override
  String get cashAfterJob => 'काम सकिएपछि नगद';

  @override
  String get payAfterJobNote => 'काम सकिएपछि मात्र तिर्नुहुन्छ।';

  @override
  String get voucher => 'भाउचर';

  @override
  String get noVoucher => 'भाउचर प्रयोग नगर्ने';

  @override
  String welcomeOfferTitle(String amount) {
    return 'स्वागत उपहार: $amount को निःशुल्क सेवा';
  }

  @override
  String welcomeOfferBody(String amount, String date) {
    return 'Fixit मा नयाँ हुनुहुन्छ? रिडिम गर्नुहोस्, अर्को काम $amount सम्म निःशुल्क। $date भित्र रिडिम गर्नुहोस्।';
  }

  @override
  String welcomeOfferReady(String amount) {
    return 'तपाईंको $amount को निःशुल्क सेवा भाउचर तयार छ';
  }

  @override
  String welcomeOfferReadyBody(String date) {
    return '$date अघि चेकआउटमा छान्नुहोस्। एउटा बुकिङमा मात्र: काम सस्तो भए पनि पूरै भाउचर प्रयोग हुन्छ।';
  }

  @override
  String get welcomeOfferRedeemed => 'भाउचर थपियो। बुक गर्दा चेकआउटमा छान्नुहोस्।';

  @override
  String freeServiceUpTo(String amount) {
    return '$amount सम्म निःशुल्क सेवा';
  }

  @override
  String proBonusTitle(String amount, String goal) {
    return '$goal काममा $amount बोनस';
  }

  @override
  String proBonusProgress(String done, String goal) {
    return '$goal मध्ये $done काम पूरा';
  }

  @override
  String proBonusEarned(String amount) {
    return 'बोनस प्राप्त: $amount';
  }

  @override
  String get proBonusEarnedBody => 'स्याबास! यो तपाईंको अर्को भुक्तानीमा थपिन्छ।';

  @override
  String voucherOff(String amount) {
    return '$amount छुट';
  }

  @override
  String get estimatedCost => 'अनुमानित खर्च';

  @override
  String get youPayAfterJob => 'काम पछि तिर्ने';

  @override
  String get finalPriceNote => 'अन्तिम मूल्य गरिएको काम र प्रयोग भएको सामानअनुसार बिलमा हुन्छ।';

  @override
  String cancellationPolicy(String fee) {
    return 'पेशेवरले स्वीकार नगरेसम्म रद्द निःशुल्क। त्यसपछि $fee शुल्क लाग्छ।';
  }

  @override
  String get bookingConfirmedTitle => 'बुकिङ पुष्टि भयो!';

  @override
  String bookingId(String ref) {
    return 'बुकिङ नं. $ref';
  }

  @override
  String get whatHappensNext => 'अब के हुन्छ';

  @override
  String get nextMarket1 =>
      'तपाईंको अनुरोध पेशेवरलाई पठाइन्छ, उहाँले १५ मिनेटभित्र स्वीकार गर्नुहुन्छ।';

  @override
  String get nextMarket2 => 'उहाँले नसके अर्को उत्तम पेशेवर वा फिक्सिट टिम आउँछ।';

  @override
  String get nextTeam1 => 'फिक्सिट डिस्प्याचले तालिमप्राप्त टिम सदस्य तोक्छ।';

  @override
  String get nextTeam2 => 'उहाँको नाम, फोटो र प्रमाणीकरण यहीँ देख्नुहुनेछ।';

  @override
  String get nextCommon3 =>
      'त्यस दिन प्रत्यक्ष ट्र्याक गर्नुहोस्। काम पछि रेकर्ड र वारेन्टी रेकर्डमा देखिन्छ।';

  @override
  String get viewBooking => 'बुकिङ हेर्नुहोस्';

  @override
  String get proProfile => 'पेशेवर';

  @override
  String get proUnavailable => 'यो पेशेवर उपलब्ध हुनुहुन्न';

  @override
  String get ratingShort => 'रेटिङ';

  @override
  String get jobsShort => 'काम';

  @override
  String get yearsShort => 'वर्ष';

  @override
  String get acceptShort => 'स्वीकार';

  @override
  String get about => 'परिचय';

  @override
  String get skillsAreas => 'सीप र क्षेत्र';

  @override
  String get verificationDetails => 'फिक्सिटले के जाँच्यो';

  @override
  String get verificationDetailsBody => 'हरेक जाँच र जाँचेको मिति';

  @override
  String get notChecked => 'जाँच गरिएको छैन';

  @override
  String checkedOn(String date) {
    return '$date मा जाँचिएको';
  }

  @override
  String idRef(String ref) {
    return 'परिचय $ref';
  }

  @override
  String get warrantyPolicy => 'वारेन्टी नीति';

  @override
  String reviewsCount(int count) {
    return '$count समीक्षा';
  }

  @override
  String get noReviewsYet => 'अहिलेसम्म समीक्षा छैन';

  @override
  String get verifiedReview => 'प्रमाणित';

  @override
  String choosePro(String name) {
    return '$name छान्नुहोस्';
  }

  @override
  String get tagOnTime => 'समयमै';

  @override
  String get tagCleanWork => 'सफा काम';

  @override
  String get tagFairPrice => 'उचित मूल्य';

  @override
  String get tagPolite => 'नम्र';

  @override
  String payWith(String method) {
    return '$method बाट तिर्नुहोस्';
  }

  @override
  String get demoPaymentNote => 'डेमो भुक्तानी: वास्तविक पैसा जाँदैन। eSewa र Khalti पछि जोडिनेछ।';

  @override
  String get demoPaySuccess => 'सफल भुक्तानी (डेमो)';

  @override
  String get demoPayFail => 'असफल भुक्तानी (डेमो)';

  @override
  String get payCash => 'नगद';

  @override
  String get payEsewa => 'eSewa';

  @override
  String get payKhalti => 'Khalti';

  @override
  String get demoTag => 'डेमो';

  @override
  String get qrPayTitle => 'स्क्यान गरेर तिर्नुहोस्';

  @override
  String qrPaySteps(String method) {
    return '$method एप खोलेर यो कोड स्क्यान गर्नुहोस्। यही फोनबाट तिर्दै हुनुहुन्छ? स्क्रिनसट लिनुहोस्, अनि एपमा ग्यालरीबाट स्क्यान छान्नुहोस्।';
  }

  @override
  String get qrPayExact => 'ठ्याक्कै रकम तिर्नुहोस्, अनि \"मैले तिरें\" थिच्नुहोस्।';

  @override
  String get qrPaid => 'मैले तिरें';

  @override
  String qrCodeLabel(String method) {
    return '$method QR कोड';
  }

  @override
  String get qrCodesTitle => 'Fixit का भुक्तानी QR कोडहरू';

  @override
  String get walletQrBody => 'Fixit को QR कोड स्क्यान गरेर तिर्नुहोस्';

  @override
  String get shopEssentials => 'आवश्यक सामान';

  @override
  String get myOrders => 'मेरा अर्डर';

  @override
  String get myOrdersBody => 'डेलिभरी र पुराना अर्डर हेर्नुहोस्';

  @override
  String get cart => 'कार्ट';

  @override
  String get searchProducts => 'सामान, औजार खोज्नुहोस्';

  @override
  String get allProducts => 'सबै सामान';

  @override
  String showingItems(int count) {
    return '$count सामान देखाइएको';
  }

  @override
  String get inStockOnly => 'स्टकमा';

  @override
  String get sortBy => 'क्रम';

  @override
  String get sortPopular => 'लोकप्रिय';

  @override
  String get sortPriceLow => 'मूल्य: कम देखि बढी';

  @override
  String get sortPriceHigh => 'मूल्य: बढी देखि कम';

  @override
  String get sortName => 'नाम';

  @override
  String get noProductsFound => 'कुनै सामान भेटिएन';

  @override
  String get fastDelivery => 'छिटो डेलिभरी';

  @override
  String get deliveryBannerTitle => 'हार्डवेयर र मर्मत सामान उपत्यकाभर डेलिभरी';

  @override
  String get deliveryBannerBody => 'स्थानीय गोदामबाट, प्रायः उही दिन।';

  @override
  String freeDeliveryAbove(String amount) {
    return '$amount भन्दा माथिको अर्डरमा निःशुल्क डेलिभरी।';
  }

  @override
  String inCartCount(int count) {
    return 'कार्टमा $count, अर्को थप्नुहोस्';
  }

  @override
  String get addToCart => 'कार्टमा थप्नुहोस्';

  @override
  String addedToCart(String name) {
    return '$name कार्टमा थपियो';
  }

  @override
  String get outOfStock => 'स्टक सकियो';

  @override
  String lowStock(int count) {
    return '$count मात्र बाँकी';
  }

  @override
  String get inStock => 'स्टकमा';

  @override
  String cartSummary(int count, String total) {
    return '$count सामान · $total';
  }

  @override
  String get viewCart => 'कार्ट हेर्नुहोस्';

  @override
  String get product => 'सामान';

  @override
  String get productUnavailable => 'यो सामान अब उपलब्ध छैन';

  @override
  String get unitPrice => 'एकाइ मूल्य';

  @override
  String get deliveryHighlight => 'घरसम्म डेलिभरी';

  @override
  String get deliveryHighlightBody => 'काठमाडौं उपत्यकाभित्र प्रायः उही दिन।';

  @override
  String get genuineHighlight => 'सक्कली सामान';

  @override
  String get genuineHighlightBody => 'अधिकृत डिलरबाट।';

  @override
  String get addToJobHighlight => 'मेरो काममा थप्नुहोस्';

  @override
  String get addToJobHighlightBody => 'पेशेवरले बुकिङमा ल्याइदिन सक्नुहुन्छ।';

  @override
  String get needProInstall => 'जडान गर्न पेशेवर चाहियो?';

  @override
  String get needProInstallBody => 'प्रमाणित पेशेवर, प्रायः एक घण्टाभित्र।';

  @override
  String get bookPro => 'पेशेवर बुक गर्नुहोस्';

  @override
  String get promoInvalid => 'यो प्रोमो कोड मान्य छैन';

  @override
  String promoApplied(String code) {
    return '$code लागू भयो';
  }

  @override
  String get storeOrder => 'फिक्सिट स्टोर अर्डर';

  @override
  String get paymentFailed => 'भुक्तानी असफल। कुनै रकम काटिएन।';

  @override
  String get orderPlaced => 'अर्डर भयो';

  @override
  String orderPlacedBody(String ref, String total) {
    return '$total को अर्डर $ref पुष्टि भयो।';
  }

  @override
  String itemsCount(int count) {
    return '$count वटा';
  }

  @override
  String get cartEmpty => 'तपाईंको कार्ट खाली छ';

  @override
  String get cartEmptyBody => 'स्टोरबाट सामान थप्नुहोस्।';

  @override
  String get browseStore => 'स्टोर हेर्नुहोस्';

  @override
  String get promoCode => 'प्रोमो कोड';

  @override
  String usePoints(String points) {
    return 'मेरो पोइन्ट प्रयोग गर्ने ($points उपलब्ध)';
  }

  @override
  String get usePointsBody => '१ पोइन्ट = रु १, सामानको २०% सम्म';

  @override
  String get deliveryAddress => 'डेलिभरी ठेगाना';

  @override
  String get addToMyJob => 'मेरो बुकिङसँग ल्याउने';

  @override
  String get addToMyJobHelp => 'पेशेवरले यी सामान कामको बेला ल्याउनुहुन्छ।';

  @override
  String get deliverToDoor => 'होइन, घरमा डेलिभरी';

  @override
  String get cashOnDelivery => 'डेलिभरीमा नगद';

  @override
  String get deliveryFee => 'डेलिभरी';

  @override
  String pointsDiscount(String points) {
    return 'पोइन्ट ($points)';
  }

  @override
  String get genuineGuarantee => 'सक्कली मर्मत सामानको ग्यारेन्टी';

  @override
  String placeOrder(String total) {
    return 'अर्डर गर्नुहोस् ($total)';
  }

  @override
  String get orderPlacedStatus => 'अर्डर भयो';

  @override
  String get orderPacked => 'प्याक भयो';

  @override
  String get orderOutForDelivery => 'डेलिभरीमा';

  @override
  String get orderDelivered => 'डेलिभर भयो';

  @override
  String get orderCancelled => 'रद्द भयो';

  @override
  String get noOrders => 'अहिलेसम्म अर्डर छैन';

  @override
  String get order => 'अर्डर';

  @override
  String get orderNotFound => 'अर्डर भेटिएन';

  @override
  String get trackOrder => 'अर्डर ट्र्याकिङ';

  @override
  String get orderCancelledBody => 'यो अर्डर रद्द भयो। पोइन्ट वा भाउचर फिर्ता भयो।';

  @override
  String get orderedOn => 'अर्डर मिति';

  @override
  String get bringWithJob => 'बुकिङसँग';

  @override
  String get cancelOrderQ => 'यो अर्डर रद्द गर्ने?';

  @override
  String get cancelOrderBody => 'प्याक नभएसम्म रद्द गर्न सकिन्छ। पोइन्ट र भाउचर फिर्ता हुन्छ।';

  @override
  String get cancelOrder => 'अर्डर रद्द गर्नुहोस्';

  @override
  String get statusRequested => 'अनुरोध गरिएको';

  @override
  String get statusAwaitingDispatch => 'फिक्सिट टिम तोकिँदै';

  @override
  String get statusAccepted => 'स्वीकार भयो';

  @override
  String get statusRejected => 'अर्को पेशेवर खोजिँदै';

  @override
  String get statusExpired => 'अर्को पेशेवर खोजिँदै';

  @override
  String get statusOnTheWay => 'बाटोमा';

  @override
  String get statusArrived => 'आइपुग्नुभयो';

  @override
  String get statusInProgress => 'काम हुँदैछ';

  @override
  String get statusCompleted => 'सम्पन्न';

  @override
  String get statusCancelledByCustomer => 'रद्द';

  @override
  String get statusCancelledByPro => 'पेशेवरले रद्द गर्नुभयो';

  @override
  String get statusDisputed => 'समीक्षामा';

  @override
  String get statusClosed => 'बन्द';

  @override
  String get helpRequested =>
      'तपाईंको अनुरोध प्रमाणित पेशेवरलाई पठाइएको छ, स्वीकृतिको प्रतीक्षामा।';

  @override
  String get helpAwaitingDispatch => 'फिक्सिट टिमले तपाईंको बुकिङ सम्हाल्दैछ। चाँडै सदस्य तोकिनेछ।';

  @override
  String helpAccepted(String name) {
    return '$name ले स्वीकार गर्नुभयो। भेटअघि च्याट गर्न सक्नुहुन्छ।';
  }

  @override
  String get helpFindingAnother => 'तपाईंका लागि अर्को पेशेवर खोज्दैछौं।';

  @override
  String helpOnTheWay(String name) {
    return '$name बाटोमा हुनुहुन्छ। प्रत्यक्ष ट्र्याक गर्नुहोस्।';
  }

  @override
  String helpArrived(String name) {
    return '$name तपाईंको घर आइपुग्नुभयो।';
  }

  @override
  String helpInProgress(String name) {
    return '$name काम गर्दै हुनुहुन्छ।';
  }

  @override
  String get helpCompleted => 'सकियो! सेवा रेकर्ड र वारेन्टी सुरक्षित भयो।';

  @override
  String get helpCancelled => 'यो बुकिङ रद्द भयो।';

  @override
  String get helpDisputed => 'फिक्सिट कर्मचारीले तपाईंको रिपोर्ट हेर्दैछन्।';

  @override
  String proSubtitle(String experience, String jobs) {
    return '$experience · $jobs';
  }

  @override
  String yearsExp(int years) {
    return '$years वर्ष अनुभव';
  }

  @override
  String callPro(String name) {
    return '$name लाई फोन गर्नुहोस्';
  }

  @override
  String chatWith(String name) {
    return '$name सँग च्याट';
  }

  @override
  String completedOn(String date) {
    return '$date मा सम्पन्न';
  }

  @override
  String assignedTo(String name) {
    return '$name (तोकिएको)';
  }

  @override
  String get invoiceAvailable => 'बिल उपलब्ध';

  @override
  String cancelFeeCharged(String fee) {
    return 'रद्द शुल्क $fee';
  }

  @override
  String get liveTracking => 'प्रत्यक्ष ट्र्याकिङ';

  @override
  String get viewWarrantyInvoice => 'वारेन्टी र बिल';

  @override
  String get viewDetails => 'विवरण हेर्नुहोस्';

  @override
  String get warrantyExpired => 'वारेन्टी सकियो';

  @override
  String warrantyActiveDays(int days) {
    return 'वारेन्टी सक्रिय · $days दिन बाँकी';
  }

  @override
  String get tabInProgress => 'चलिरहेको';

  @override
  String get tabUpcoming => 'आगामी';

  @override
  String get tabCompleted => 'सम्पन्न';

  @override
  String get tabCancelled => 'रद्द';

  @override
  String get myBookings => 'मेरा बुकिङ';

  @override
  String get myBookingsBody => 'तालिका र चलिरहेका सेवाहरू';

  @override
  String activeTasks(int count) {
    return '$count सक्रिय';
  }

  @override
  String get noActiveBookings => 'अहिले कुनै काम चलिरहेको छैन';

  @override
  String get noUpcomingBookings => 'आगामी बुकिङ छैन';

  @override
  String get noPastBookings => 'अहिलेसम्म सम्पन्न काम छैन';

  @override
  String get noCancelledBookings => 'रद्द बुकिङ छैन';

  @override
  String get completedWarranties => 'रेकर्ड र वारेन्टी';

  @override
  String get allRecords => 'सबै रेकर्ड';

  @override
  String get householdHistory => 'घरको इतिहास';

  @override
  String get householdHistoryBody => 'खर्च, काम र गर्नुपर्ने मर्मत';

  @override
  String get booking => 'बुकिङ';

  @override
  String get shareJob => 'कामको विवरण सेयर गर्नुहोस्';

  @override
  String get emergencyHelp => 'आपतकालीन सहायता';

  @override
  String get bookingNotFound => 'बुकिङ भेटिएन';

  @override
  String shareText(String ref, String service, String when, String name, String id) {
    return 'फिक्सिट काम $ref: $service, $when। पेशेवर: $name, प्रमाणित परिचय $id।';
  }

  @override
  String get rateJob => 'यो कामको रेटिङ दिनुहोस्';

  @override
  String get when => 'कहिले';

  @override
  String get problem => 'समस्या';

  @override
  String get cancellationFee => 'रद्द शुल्क';

  @override
  String get reason => 'कारण';

  @override
  String get serviceRecord => 'सेवा रेकर्ड';

  @override
  String get reportOpen => 'तपाईंको रिपोर्ट खुला छ। फिक्सिट कर्मचारीले सम्पर्क गर्नुहुनेछ।';

  @override
  String get chat => 'च्याट';

  @override
  String get reschedule => 'समय परिवर्तन';

  @override
  String get reportProblem => 'समस्या रिपोर्ट गर्नुहोस्';

  @override
  String get cancelBooking => 'बुकिङ रद्द गर्नुहोस्';

  @override
  String cancelFeeApplies(String fee) {
    return 'पेशेवरले स्वीकार गरिसकेकाले $fee रद्द शुल्क लाग्छ।';
  }

  @override
  String get cancelFree => 'निःशुल्क रद्द: अहिलेसम्म कुनै पेशेवरले स्वीकार गर्नुभएको छैन।';

  @override
  String get reasonChangedMind => 'विचार बदलियो';

  @override
  String get reasonFixedMyself => 'आफैं बनाएँ';

  @override
  String get reasonWrongTime => 'गलत समय वा ठेगाना';

  @override
  String get reasonTooLong => 'धेरै ढिलो भयो';

  @override
  String get reasonOther => 'अन्य';

  @override
  String get cancelBookingQ => 'यो बुकिङ रद्द गर्ने?';

  @override
  String get keepBooking => 'बुकिङ राख्नुहोस्';

  @override
  String cancelledWithFee(String fee) {
    return 'बुकिङ रद्द भयो। $fee शुल्क लाग्यो।';
  }

  @override
  String get bookingCancelled => 'बुकिङ रद्द भयो';

  @override
  String get reportProblemBody => 'के भयो बताउनुहोस्। फिक्सिट कर्मचारीले हरेक रिपोर्ट हेर्छन्।';

  @override
  String get reportHint => 'जस्तै: पेशेवरले अनुमानभन्दा बढी माग्नुभयो';

  @override
  String get reportSent => 'रिपोर्ट पठाइयो। हामी सम्पर्क गर्नेछौं।';

  @override
  String get timeline => 'स्थिति';

  @override
  String rescheduledOn(String date) {
    return '$date मा समय परिवर्तन';
  }

  @override
  String get problemPhoto => 'समस्याको फोटो';

  @override
  String get emergencyBody =>
      'असुरक्षित लागे पहिले प्रहरीलाई फोन गर्नुहोस्। त्यसपछि फिक्सिटलाई भन्नुहोस्।';

  @override
  String get callPolice => 'प्रहरी (१००) मा फोन';

  @override
  String get callFixitSupport => 'फिक्सिट सहायतामा फोन';

  @override
  String rescheduledTo(String when) {
    return '$when मा सारियो';
  }

  @override
  String get yourHome => 'तपाईंको घर';

  @override
  String get mapUnavailable => 'यो ठेगानाको नक्सा उपलब्ध छैन';

  @override
  String etaMinutes(String minutes) {
    return '~$minutes मिनेट';
  }

  @override
  String get trackingStopped => 'ट्र्याकिङ रोकियो: पेशेवर अब बाटोमा हुनुहुन्न।';

  @override
  String get waitingForLocation => 'पेशेवरको स्थान पर्खँदै…';

  @override
  String lastUpdated(String time) {
    return '$time मा अपडेट';
  }

  @override
  String get chatSafety => 'आफ्नो सुरक्षाका लागि कुराकानी फिक्सिटमै गर्नुहोस्।';

  @override
  String get chatNotOpen => 'पेशेवर तोकिएपछि च्याट खुल्छ।';

  @override
  String get noMessages => 'अहिलेसम्म सन्देश छैन। नमस्ते भन्नुहोस्!';

  @override
  String get chatReadOnly => 'यो बुकिङ बन्द भएकाले च्याट पढ्न मात्र मिल्छ।';

  @override
  String get sendPhoto => 'फोटो पठाउनुहोस्';

  @override
  String get typeMessage => 'सन्देश लेख्नुहोस्';

  @override
  String get chatPhoto => 'च्याटको फोटो';

  @override
  String get sent => 'पठाइयो';

  @override
  String get read => 'पढियो';

  @override
  String reviewThanks(String points) {
    return 'धन्यवाद! तपाईंले $points पोइन्ट पाउनुभयो।';
  }

  @override
  String howWasJob(String name) {
    return '$name को काम कस्तो रह्यो?';
  }

  @override
  String starsLabel(int count) {
    return '$count तारा';
  }

  @override
  String get reviewHint => 'कामबारे अरूलाई बताउनुहोस् (ऐच्छिक)';

  @override
  String get reviewPointsNote => 'प्रमाणित समीक्षामा रिवार्ड पोइन्ट पाइन्छ।';

  @override
  String get submitReview => 'समीक्षा पठाउनुहोस्';

  @override
  String get claimSubmitted => 'पेश गरियो';

  @override
  String get claimAccepted => 'स्वीकार भयो';

  @override
  String get claimRevisitScheduled => 'फेरि आउने समय तय';

  @override
  String get claimResolved => 'समाधान भयो';

  @override
  String get claimRejected => 'अस्वीकार';

  @override
  String get claimEscalated => 'फिक्सिट कर्मचारीसँग';

  @override
  String get serviceRecords => 'सेवा रेकर्ड';

  @override
  String get serviceRecordsBody => 'हरेक काम, बिल र वारेन्टी';

  @override
  String get noRecords => 'अहिलेसम्म सेवा रेकर्ड छैन';

  @override
  String get noRecordsBody => 'हरेक काम सकिएपछि रेकर्ड यहाँ देखिन्छ।';

  @override
  String claimLabel(String status) {
    return 'दाबी: $status';
  }

  @override
  String get recordNotFound => 'रेकर्ड भेटिएन';

  @override
  String get downloadInvoice => 'PDF बिल डाउनलोड';

  @override
  String warrantyUntil(int days, String date) {
    return '$days दिनको वारेन्टी, $date सम्म मान्य';
  }

  @override
  String get warrantyByFixit => 'वारेन्टी फिक्सिटले दिएको';

  @override
  String get claimWarranty => 'वारेन्टी दाबी गर्नुहोस्';

  @override
  String get scopeOfWork => 'कामको विवरण';

  @override
  String get proNotes => 'पेशेवरको टिप्पणी';

  @override
  String get invoice => 'बिल';

  @override
  String get labour => 'ज्याला';

  @override
  String get visitCharge => 'भ्रमण शुल्क';

  @override
  String get parts => 'सामान';

  @override
  String get invoiceNo => 'बिल नं.';

  @override
  String get completedLabel => 'सम्पन्न';

  @override
  String get beforeAfter => 'पहिले र पछि';

  @override
  String get before => 'पहिले';

  @override
  String get after => 'पछि';

  @override
  String get bookAgain => 'यो सेवा फेरि बुक गर्नुहोस्';

  @override
  String get warrantyClaim => 'वारेन्टी दाबी';

  @override
  String preferredRevisit(String when) {
    return 'रोजेको समय: $when';
  }

  @override
  String claimRespondBy(String when) {
    return 'पेशेवरले $when सम्म जवाफ दिनुहुन्छ, नत्र फिक्सिट कर्मचारीले सम्हाल्छन्।';
  }

  @override
  String get claimEscalatedBody => 'फिक्सिट कर्मचारीले यो दाबी सम्हाल्दैछन्।';

  @override
  String claimRejectedBody(String reason) {
    return 'कारण: $reason। सहायतामा सम्पर्क गर्न सक्नुहुन्छ।';
  }

  @override
  String get claimSentTitle => 'दाबी पठाइयो';

  @override
  String get claimSentFixit => 'फिक्सिटले निःशुल्क फेरि आउने समय मिलाउँछ।';

  @override
  String claimSentBody(String name) {
    return '$name ले २४ घण्टाभित्र जवाफ दिनुहुन्छ। नत्र फिक्सिट कर्मचारीले सम्हाल्छन्।';
  }

  @override
  String claimIntro(String date) {
    return 'तपाईंको वारेन्टी $date सम्म सक्रिय छ। उही कामको लागि फेरि आउन निःशुल्क।';
  }

  @override
  String get whatsWrongNow => 'अहिले के समस्या छ?';

  @override
  String get claimHint => 'जस्तै: जोर्नी फेरि चुहिन थाल्यो';

  @override
  String get pickRevisit => 'फेरि आउने रोजेको समय';

  @override
  String get pickRevisitBody => 'ऐच्छिक। पेशेवरले अन्तिम समय पुष्टि गर्नुहुन्छ।';

  @override
  String get claimHowItWorks =>
      'पहिले उही पेशेवरलाई सोधिन्छ। २४ घण्टाभित्र जवाफ नआए दाबी फिक्सिट कर्मचारीकहाँ जान्छ।';

  @override
  String get submitClaim => 'दाबी पठाउनुहोस्';

  @override
  String get suggestedMaintenance => 'सुझाव गरिएको मर्मत';

  @override
  String lastDoneMonths(int months) {
    return '$months महिना अघि गरिएको';
  }

  @override
  String get spendPerYear => 'वार्षिक खर्च';

  @override
  String jobsCount(int count) {
    return '$count काम';
  }

  @override
  String get jobsPerCategory => 'श्रेणी अनुसार काम';

  @override
  String get tierBronze => 'कांस्य';

  @override
  String get tierSilver => 'रजत';

  @override
  String get tierGold => 'स्वर्ण';

  @override
  String get ledgerBooking => 'सम्पन्न बुकिङ';

  @override
  String get ledgerReview => 'प्रमाणित समीक्षा';

  @override
  String get ledgerReferral => 'रेफरल बोनस';

  @override
  String get ledgerWelcome => 'स्वागत बोनस';

  @override
  String get ledgerVoucher => 'भाउचर लिइयो';

  @override
  String get ledgerStore => 'स्टोर खरिद';

  @override
  String get ledgerStoreRedeem => 'स्टोरमा प्रयोग';

  @override
  String get ledgerStoreRefund => 'रद्द अर्डरबाट फिर्ता';

  @override
  String get redeemQ => 'यो रिवार्ड लिने?';

  @override
  String redeemBody(String title, String points) {
    return '$points पोइन्टमा $title।';
  }

  @override
  String redeemed(String code) {
    return 'भाउचर $code तपाईंको खातामा थपियो';
  }

  @override
  String get fixitRewards => 'फिक्सिट रिवार्ड';

  @override
  String get fixitRewardsBody => 'घरायसी बचत क्लब';

  @override
  String get earnMorePoints => 'थप पोइन्ट कमाउनुहोस्';

  @override
  String get earnBooking => 'घरेलु सेवा बुक गर्नुहोस्';

  @override
  String get earnBookingBody => 'हरेक सम्पन्न काममा';

  @override
  String ptsPer100(String points) {
    return '+$points / रु १००';
  }

  @override
  String get earnStore => 'मर्मत सामान किन्नुहोस्';

  @override
  String get earnStoreBody => 'अर्डर डेलिभर भएपछि थपिन्छ';

  @override
  String get earnReview => 'प्रमाणित समीक्षा दिनुहोस्';

  @override
  String get earnReviewBody => 'सम्पन्न कामको रेटिङ दिनुहोस्';

  @override
  String get earnReferral => 'साथीलाई निम्त्याउनुहोस्';

  @override
  String get earnReferralBody => 'उहाँको पहिलो बुकिङ सम्पन्न भएपछि';

  @override
  String yourCode(String code) {
    return 'तपाईंको कोड: $code (सेयर गर्न थिच्नुहोस्)';
  }

  @override
  String referralShare(String code) {
    return 'उपत्यकामा प्रमाणित घरेलु सेवाका लागि फिक्सिटमा आउनुहोस्। मेरो कोड $code प्रयोग गर्नुहोस्।';
  }

  @override
  String get myVouchers => 'मेरा भाउचर';

  @override
  String get useInStore => 'स्टोर';

  @override
  String get useOnBooking => 'बुकिङ';

  @override
  String expiresOn(String date) {
    return '$date मा सकिन्छ';
  }

  @override
  String get availableRewards => 'उपलब्ध रिवार्ड';

  @override
  String get pointsHistory => 'पोइन्ट इतिहास';

  @override
  String get noPointsYet => 'अहिलेसम्म पोइन्ट छैन। बुकिङ सम्पन्न गरेर कमाउनुहोस्।';

  @override
  String get currentBalance => 'हालको ब्यालेन्स';

  @override
  String tierMember(String tier) {
    return '$tier सदस्य';
  }

  @override
  String get topTier => 'तपाईं उच्चतम तहमा हुनुहुन्छ';

  @override
  String progressTo(String tier) {
    return '$tier तर्फको प्रगति';
  }

  @override
  String pointsToGo(String points) {
    return '$points बाँकी';
  }

  @override
  String get pointValue => '१ पोइन्ट = रु १ छुट। तह जीवनभर कमाएको पोइन्ट अनुसार।';

  @override
  String lockedFor(String tier) {
    return '$tier सदस्यका लागि';
  }

  @override
  String get storeVoucher => 'स्टोर भाउचर';

  @override
  String get serviceVoucher => 'सेवा भाउचर';

  @override
  String get lockedShort => 'बन्द';

  @override
  String needMorePoints(String points) {
    return '$points अझै चाहिन्छ';
  }

  @override
  String get chooseAddress => 'ठेगाना छान्नुहोस्';

  @override
  String get manageAddresses => 'ठेगाना व्यवस्थापन';

  @override
  String get rewardsStrip => 'सेवा र सामानमा कमाउनुहोस्';

  @override
  String warrantyEndsOn(String date) {
    return '$date मा सकिन्छ';
  }

  @override
  String get repairEssentials => 'घर मर्मतका सामान';

  @override
  String get repairEssentialsBody => 'सक्कली पार्ट र आफैं गर्ने किट';

  @override
  String get shopAll => 'सबै हेर्नुहोस्';

  @override
  String get specialOffer => 'विशेष अफर';

  @override
  String get offerTitle => 'तपाईंको घर, सजिलै मर्मत';

  @override
  String get offerBody => 'हरेक काममा वारेन्टीसहित प्रमाणित पेशेवर बुक गर्नुहोस्।';

  @override
  String offerPromo(String code, String amount) {
    return 'मर्मत सामानमा $amount छुटका लागि कोड $code प्रयोग गर्नुहोस्।';
  }

  @override
  String get activeBooking => 'सक्रिय बुकिङ';

  @override
  String get nextBooking => 'अर्को बुकिङ';

  @override
  String get popularServices => 'लोकप्रिय सेवा';

  @override
  String get popularServicesBody => 'तपाईंको नजिक धेरै बुक भएका';

  @override
  String fromPrice(String price) {
    return '$price देखि';
  }

  @override
  String get trySearching => 'श्रेणी अनुसार हेर्नुहोस्';

  @override
  String noResults(String query) {
    return '\"$query\" का लागि केही भेटिएन';
  }

  @override
  String get servicesTitle => 'सेवाहरू';

  @override
  String get productsTitle => 'सामानहरू';

  @override
  String get myProfile => 'मेरो प्रोफाइल';

  @override
  String get verifiedAccount => 'प्रमाणित खाता';

  @override
  String get editProfile => 'प्रोफाइल सम्पादन';

  @override
  String get viewPerks => 'सुविधा हेर्नुहोस्';

  @override
  String get activeCoverage => 'सक्रिय वारेन्टी';

  @override
  String coverageLine(int covered, int claims) {
    return '$covered काम सुरक्षित · $claims खुला दाबी';
  }

  @override
  String get personalInfo => 'व्यक्तिगत विवरण';

  @override
  String get personalInfoBody => 'नाम र फोन';

  @override
  String get savedAddresses => 'सुरक्षित ठेगाना';

  @override
  String get paymentMethods => 'भुक्तानी विधि';

  @override
  String get paymentMethodsBody => 'तपाईंको मुख्य भुक्तानी तरिका';

  @override
  String preferredIs(String method) {
    return 'मुख्य: $method';
  }

  @override
  String inTransit(int count) {
    return '$count खुला';
  }

  @override
  String get invoicesWarranties => 'बिल र सेवा वारेन्टी';

  @override
  String get invoicesWarrantiesBody => 'बिल डाउनलोड, वारेन्टी दाबी';

  @override
  String get rewardsVouchers => 'फिक्सिट रिवार्ड र भाउचर';

  @override
  String vouchersAvailable(int count) {
    return '$count भाउचर उपलब्ध';
  }

  @override
  String get helpSupport => 'सहायता र प्रश्नोत्तर';

  @override
  String get helpSupportBody => 'फोन, इमेल, आपतकालीन सहायता';

  @override
  String get appSettings => 'एप सेटिङ र सूचना';

  @override
  String get appSettingsBody => 'भाषा, डार्क मोड, अक्षर आकार, सूचना';

  @override
  String get signOutQ => 'लग आउट गर्ने?';

  @override
  String get signOutBody => 'इमेलबाट जुनसुकै बेला फेरि साइन इन गर्न सक्नुहुन्छ।';

  @override
  String appVersion(String version) {
    return 'फिक्सिट एप v$version';
  }

  @override
  String get privacyShort => 'नेपालको गोपनीयता ऐन २०७५ अनुसार डाटा व्यवस्थापन';

  @override
  String get emailChangeNote => 'इमेल तपाईंको साइन इन हो, यहाँ परिवर्तन गर्न मिल्दैन।';

  @override
  String get noAddresses => 'कुनै सुरक्षित ठेगाना छैन';

  @override
  String get defaultLabel => 'मुख्य';

  @override
  String get makeDefault => 'मुख्य बनाउनुहोस्';

  @override
  String get deleteAddressQ => 'यो ठेगाना मेटाउने?';

  @override
  String get editAddress => 'ठेगाना सम्पादन';

  @override
  String get addressLabel => 'नाम';

  @override
  String get addressLabelHint => 'घर, अफिस, माइती…';

  @override
  String get cashBody => 'पेशेवर वा कुरियरलाई नगद';

  @override
  String get walletDemoBody => 'डेमो वालेट: भुक्तानी नक्कली';

  @override
  String get textSize => 'अक्षरको आकार';

  @override
  String get textNormal => 'सामान्य';

  @override
  String get textLarge => 'ठूलो';

  @override
  String get textLarger => 'अझ ठूलो';

  @override
  String get notificationPrefs => 'सूचनाहरू';

  @override
  String get notifBookings => 'बुकिङ अपडेट';

  @override
  String get notifBookingsBody => 'सधैं खुला, पेशेवर नछुटोस्';

  @override
  String get notifWarranty => 'वारेन्टी सम्झना';

  @override
  String get notifPromotions => 'अफर र प्रमोशन';

  @override
  String get termsPrivacy => 'सर्त र गोपनीयता';

  @override
  String get deleteAccountQ => 'खाता मेटाउने?';

  @override
  String get deleteAccountBody =>
      'तपाईंको नाम, फोन र ठेगाना हटाइन्छ। कानुनअनुसार बिल तपाईंको विवरणबिना राखिन्छ। यो फिर्ता हुँदैन।';

  @override
  String get deleteAccount => 'खाता मेटाउनुहोस्';

  @override
  String get callUs => 'फोन गर्नुहोस्';

  @override
  String get emailUs => 'इमेल गर्नुहोस्';

  @override
  String get faqTitle => 'बारम्बार सोधिने प्रश्न';

  @override
  String get legalTermsTitle => 'प्रयोगका सर्त';

  @override
  String get legalTermsBody =>
      'फिक्सिटले तपाईंलाई स्वतन्त्र र फिक्सिट टिमका पेशेवरसँग जोड्छ। बुकिङअघिको मूल्य अनुमान हो; अन्तिम रकम बिलमा हुन्छ। पेशेवरले स्वीकार नगरेसम्म रद्द निःशुल्क, त्यसपछि बुकिङमा देखाइएको शुल्क लाग्छ।';

  @override
  String get legalPrivacyTitle => 'गोपनीयता';

  @override
  String get legalPrivacyBody =>
      'तपाईंको डाटा नेपालको गोपनीयता ऐन, २०७५ अनुसार व्यवस्थापन हुन्छ। बुकिङलाई चाहिने मात्र लिन्छौं: नाम, फोन, ठेगाना र कामको विवरण। ठ्याक्कै ठेगाना पेशेवरले स्वीकार गरेपछि मात्र देखिन्छ।';

  @override
  String get legalDataTitle => 'स्थान र फोटो';

  @override
  String get legalDataBody =>
      'पेशेवरको स्थान तपाईंकहाँ आउँदा मात्र सेयर हुन्छ र पछि मेटिन्छ। तपाईंले थपेका फोटो तपाईं, पेशेवर र फिक्सिट कर्मचारीले मात्र देख्छन्।';

  @override
  String get legalWarrantyTitle => 'वारेन्टी';

  @override
  String get legalWarrantyBody =>
      'हरेक कामको वारेन्टी सेवा रेकर्डमा देखाइएको हुन्छ। दाबीको जवाफ पेशेवरले २४ घण्टाभित्र दिनुहुन्छ, नत्र फिक्सिटले सम्हाल्छ। फिक्सिट टिमका काममा वारेन्टी फिक्सिटले दिन्छ।';

  @override
  String get fixitPro => 'फिक्सिट प्रो';

  @override
  String get proTag => 'प्रो';

  @override
  String get teamTag => 'टिम';

  @override
  String get navRequests => 'अनुरोध';

  @override
  String get navAssigned => 'तोकिएका';

  @override
  String get navEarnings => 'कमाइ';

  @override
  String get navWorkLog => 'काम विवरण';

  @override
  String get accept => 'स्वीकार';

  @override
  String get reject => 'अस्वीकार';

  @override
  String get job => 'काम';

  @override
  String get goBack => 'पछाडि जानुहोस्';

  @override
  String get thisWeek => 'यो हप्ता';

  @override
  String get thisMonth => 'यो महिना';

  @override
  String get commission => 'फिक्सिट कमिसन';

  @override
  String get payout => 'भुक्तानी';

  @override
  String get earned => 'कमाइ';

  @override
  String get freeRevisit => 'निःशुल्क फेरि';

  @override
  String get salaried => 'तलबी';

  @override
  String get salariedBody =>
      'तपाईं फिक्सिट टिम सदस्य हुनुहुन्छ: यो काम तलबमै पर्छ, प्रति काम भुक्तानी हुँदैन।';

  @override
  String get reasonTooFar => 'धेरै टाढा';

  @override
  String get reasonBusy => 'त्यो बेला व्यस्त';

  @override
  String get reasonNotMySkill => 'मेरो सीप होइन';

  @override
  String customerJobs(int count) {
    return 'फिक्सिटसँग $count काम';
  }

  @override
  String get newCustomer => 'नयाँ ग्राहक';

  @override
  String get urgentTag => 'जरुरी';

  @override
  String get warrantyRevisitTag => 'वारेन्टी पुनः भेट';

  @override
  String get proStatusScheduled => 'तय भएको';

  @override
  String get handedBack => 'फिर्ता गरियो';

  @override
  String get cancelledByCustomer => 'ग्राहकले रद्द गर्नुभयो';

  @override
  String get startTravel => 'यात्रा सुरु · बाटोमा छु';

  @override
  String get markArrived => 'आइपुगें';

  @override
  String get startWork => 'काम सुरु';

  @override
  String get completeJob => 'काम सम्पन्न';

  @override
  String get nextJob => 'अर्को काम';

  @override
  String get quickActions => 'छिटो काम';

  @override
  String get todaySchedule => 'आजको तालिका';

  @override
  String get noJobsToday => 'आज कुनै काम छैन। अनुरोध पाउन अनलाइन रहनुहोस्।';

  @override
  String adminNote(String note) {
    return 'फिक्सिटको टिप्पणी: $note';
  }

  @override
  String get startVerification => 'प्रमाणित हुनुहोस्';

  @override
  String get updateAndResubmit => 'सच्याएर फेरि पठाउनुहोस्';

  @override
  String get pendingMeanwhile =>
      'त्यतिन्जेल साप्ताहिक समय मिलाउनुहोस्, ताकि पहिलो दिनदेखि तयार हुनुहुन्छ।';

  @override
  String get verifyDraftShort => 'पेश गरिएको छैन';

  @override
  String get verifyPendingShort => 'समीक्षामा';

  @override
  String get verifyApprovedShort => 'स्वीकृत';

  @override
  String get verifyNeedsInfoShort => 'थप जानकारी';

  @override
  String get verifyRejectedShort => 'अस्वीकृत';

  @override
  String get youAreOnline => 'तपाईं अनलाइन हुनुहुन्छ';

  @override
  String get youAreOffline => 'तपाईं अफलाइन हुनुहुन्छ';

  @override
  String get onlineBody => 'ग्राहकले अनुरोध पठाउन सक्छन्';

  @override
  String get offlineBody => 'नयाँ अनुरोध पाउन खोल्नुहोस्';

  @override
  String get todaysJobs => 'आजका काम';

  @override
  String get jobsThisMonth => 'यो महिनाका काम';

  @override
  String get newRequests => 'नयाँ अनुरोध';

  @override
  String get hoursThisMonth => 'यो महिनाको घण्टा';

  @override
  String get thisWeekNet => 'यो हप्ता (खुद)';

  @override
  String ratingCountLabel(int count) {
    return 'रेटिङ · $count समीक्षा';
  }

  @override
  String get acceptanceRate => 'स्वीकृति दर';

  @override
  String get openClaims => 'खुला दाबी';

  @override
  String get myShifts => 'मेरो सिफ्ट';

  @override
  String get availability => 'उपलब्धता';

  @override
  String get warrantyClaimsShort => 'दाबी';

  @override
  String get myProProfile => 'प्रो प्रोफाइल';

  @override
  String get myProProfileBody => 'सीप, क्षेत्र, परिचय र वारेन्टी नीति';

  @override
  String get tabNew => 'नयाँ';

  @override
  String get tabAccepted => 'स्वीकृत';

  @override
  String get tabRejected => 'अस्वीकृत';

  @override
  String get tabAssigned => 'तोकिएका';

  @override
  String get customerRequests => 'ग्राहकका अनुरोध';

  @override
  String get customerRequestsBody => 'तपाईंको सीप र समयअनुसार नजिकका काम';

  @override
  String get assignedJobs => 'तोकिएका काम';

  @override
  String get assignedJobsBody => 'फिक्सिट डिस्प्याचले तोकेका काम';

  @override
  String get notApprovedYet => 'काम पाउन प्रमाणित हुनुहोस्';

  @override
  String get notApprovedYetBody => 'ग्राहकले फिक्सिटले प्रमाणित गरेका पेशेवर मात्र देख्छन्।';

  @override
  String get offlineNoRequests => 'तपाईं अफलाइन हुनुहुन्छ';

  @override
  String get noNewRequests => 'अहिले कुनै नयाँ अनुरोध छैन';

  @override
  String get noNewRequestsBody =>
      'नयाँ अनुरोध तुरुन्तै यहाँ देखिन्छ। उपलब्धता अद्यावधिक राख्नुहोस्।';

  @override
  String get noAcceptedJobs => 'स्वीकृत काम छैन';

  @override
  String get noRejected => 'पछिल्लो ३० दिनमा अस्वीकृत केही छैन';

  @override
  String get noCompletedJobs => 'अहिलेसम्म सम्पन्न काम छैन';

  @override
  String get expiredTag => 'म्याद सकियो';

  @override
  String rejectedBecause(String reason) {
    return 'अस्वीकृत · $reason';
  }

  @override
  String get syncedWithSchedule => 'स्वीकृत काम तपाईंको तालिकामा आफैं थपिन्छ।';

  @override
  String expiresIn(String time) {
    return '$time मा म्याद सकिन्छ';
  }

  @override
  String get callCustomer => 'ग्राहकलाई फोन';

  @override
  String get whyReject => 'किन अस्वीकार गर्दै हुनुहुन्छ?';

  @override
  String get whyRejectBody => 'अनुरोध तुरुन्तै अर्को पेशेवरकहाँ जान्छ।';

  @override
  String get rejectRequest => 'अनुरोध अस्वीकार';

  @override
  String get requestRejected => 'अनुरोध अर्कोलाई पठाइयो';

  @override
  String get confirmAcceptance => 'बुकिङ स्वीकृति पुष्टि';

  @override
  String get confirmAcceptanceBody => 'सर्तहरू हेरेर यो समय आफ्नो तालिकामा राख्नुहोस्।';

  @override
  String scheduleVerified(String start, String end) {
    return 'तालिका जाँचियो: $start देखि $end सम्म अर्को काम छैन।';
  }

  @override
  String scheduleClash(String ref) {
    return 'यो समयमा तपाईंसँग $ref छ। यो अनुरोध अस्वीकार गर्नुहोस् वा त्यो काम सार्नुहोस्।';
  }

  @override
  String get serviceRequest => 'सेवा अनुरोध';

  @override
  String get scheduledAppointment => 'भेटको समय';

  @override
  String get serviceLocation => 'स्थान';

  @override
  String get pricingSummary => 'मूल्य सारांश';

  @override
  String get customerEstimate => 'ग्राहकको अनुमान';

  @override
  String fixitCommission(int pct) {
    return 'फिक्सिट कमिसन ($pct%)';
  }

  @override
  String get yourPayout => 'तपाईंको भुक्तानी';

  @override
  String get payoutNote => 'अन्तिम रकम तपाईंको बिलअनुसार: ज्याला, भ्रमण र सामान।';

  @override
  String get paymentTerms => 'भुक्तानी सर्त';

  @override
  String get customerPays => 'ग्राहकले तिर्ने';

  @override
  String get depositRequired => 'तपाईंको धरौटी';

  @override
  String get noneRequired => 'छैन (रु ०)';

  @override
  String get commitArrive => 'म समयभित्र आइपुग्नेछु, वा कम्तीमा ३० मिनेट अघि ग्राहकलाई भन्नेछु।';

  @override
  String get confirmAccept => 'बुकिङ पुष्टि गर्नुहोस्';

  @override
  String get stepAcceptedPro => 'स्वीकार भयो';

  @override
  String get stepAcceptedProBody => 'ग्राहकलाई जानकारी गइसक्यो, उहाँले च्याट गर्न सक्नुहुन्छ।';

  @override
  String get stepTravel => 'त्यस दिन: यात्रा सुरु';

  @override
  String get stepTravelBody => 'यात्रा गर्दा मात्र तपाईंको स्थान सेयर हुन्छ।';

  @override
  String get stepRepair => 'आइपुगेर काम गर्नुहोस्';

  @override
  String get stepRepairBody => '\"पहिले\" को फोटो खिचेर समस्या समाधान गर्नुहोस्।';

  @override
  String get stepRecord => 'रेकर्ड पूरा गर्नुहोस्';

  @override
  String get stepRecordBody => 'काम, सामान, शुल्क र \"पछि\" को फोटोले बिल र वारेन्टी बनाउँछ।';

  @override
  String get appointmentConfirmed => 'भेट पक्का भयो!';

  @override
  String addedToSchedule(String when) {
    return 'तालिकामा थपियो: $when';
  }

  @override
  String get viewJob => 'काम हेर्नुहोस्';

  @override
  String get backToDashboard => 'ड्यासबोर्डमा फर्कनुहोस्';

  @override
  String get mySchedule => 'मेरो तालिका';

  @override
  String get myScheduleBody => 'दिनअनुसार आगामी काम, अनि इतिहास';

  @override
  String get noUpcomingJobs => 'आगामी काम छैन';

  @override
  String get noUpcomingJobsBody => 'स्वीकृत अनुरोध यहाँ देखिन्छन्।';

  @override
  String get jobHistory => 'इतिहास';

  @override
  String get locationSharingOn => 'बाटोमा। तपाईंको स्थान ग्राहकसँग सेयर हुँदैछ।';

  @override
  String get flagProblem => 'समस्या जनाउनुहोस्';

  @override
  String get flagProblemBody => 'पुग्न सक्नुहुन्न? काम अर्कोका लागि फिक्सिट डिस्प्याचमा फर्किन्छ।';

  @override
  String get cancelJob => 'यो काम रद्द गर्नुहोस्';

  @override
  String get cancelJobBody =>
      'ग्राहकलाई सेवा मिलोस् भनेर फिक्सिट टिमले सम्हाल्छ। बारम्बार रद्द गर्दा तपाईंको स्थान घट्छ।';

  @override
  String get handBackHint => 'कारण (जस्तै: बाइक बिग्रियो)';

  @override
  String get keepJob => 'काम राख्नुहोस्';

  @override
  String get sendToDispatch => 'डिस्प्याचमा पठाउनुहोस्';

  @override
  String get handedBackDone => 'काम फिक्सिटलाई फिर्ता गरियो';

  @override
  String get jobNotFound => 'काम भेटिएन';

  @override
  String get issueDescription => 'समस्याको विवरण';

  @override
  String get customerReview => 'ग्राहकको समीक्षा';

  @override
  String rateCustomer(String name) {
    return '$name लाई रेटिङ दिनुहोस्';
  }

  @override
  String get rateCustomerBody => 'ग्राहकको रेटिङ फिक्सिट कर्मचारीले मात्र देख्छन्।';

  @override
  String get optionalNote => 'टिप्पणी (ऐच्छिक)';

  @override
  String get thanksForRating => 'रेटिङका लागि धन्यवाद';

  @override
  String get sharingLocation => 'हरेक १० सेकेन्डमा तपाईंको स्थान ग्राहकसँग सेयर हुँदैछ।';

  @override
  String landmarkIs(String landmark) {
    return 'चिनारी: $landmark';
  }

  @override
  String get exactAddressAfterAccept => 'स्वीकार गरेपछि ठ्याक्कै ठेगाना र फोन देखिन्छ।';

  @override
  String get openInMaps => 'नक्सामा खोल्नुहोस्';

  @override
  String get costPayout => 'खर्च र भुक्तानी';

  @override
  String get invoiceTotal => 'बिल जम्मा';

  @override
  String get yourEarning => 'तपाईंको कमाइ';

  @override
  String get warrantyRevisitBody =>
      'वारेन्टी पुनः भेट: ग्राहकलाई निःशुल्क। मूल समस्या समाधान गरेर रेकर्ड पूरा गर्नुहोस्।';

  @override
  String get needAfterPhoto => 'कम्तीमा एउटा \"पछि\" को फोटो थप्नुहोस्';

  @override
  String get describeWorkDone => 'गरिएको काम छान्नुहोस् वा लेख्नुहोस्';

  @override
  String get jobCompleted => 'काम सम्पन्न';

  @override
  String jobCompletedBody(String invoice, String total) {
    return '$total को बिल $invoice वारेन्टीसहित ग्राहकको रेकर्डमा गयो।';
  }

  @override
  String get workDoneHint => 'के गर्नुभयो? (जस्तै: कार्ट्रिज फेरियो, चुहावट जाँचियो)';

  @override
  String get partsUsed => 'प्रयोग भएका सामान';

  @override
  String get addPart => 'सामान थप्नुहोस्';

  @override
  String get noPartsUsed => 'कुनै सामान थपिएको छैन';

  @override
  String get labourCharge => 'ज्याला';

  @override
  String get freeUnderWarranty => 'वारेन्टीमा निःशुल्क';

  @override
  String get photosBefore => '\"पहिले\" का फोटो';

  @override
  String get photosAfter => '\"पछि\" का फोटो';

  @override
  String get photosAfterRequired => 'कम्तीमा एउटा चाहिन्छ';

  @override
  String get warrantyPeriod => 'वारेन्टी अवधि';

  @override
  String warrantyMin(int days) {
    return 'यो सेवामा कम्तीमा $days दिन';
  }

  @override
  String warrantyDaysValue(int days) {
    return '$days दिन';
  }

  @override
  String get paymentReceived => 'भुक्तानी प्राप्त';

  @override
  String get notesForCustomer => 'ग्राहकका लागि टिप्पणी (ऐच्छिक)';

  @override
  String get submitCompletion => 'काम सम्पन्न र बिल बनाउनुहोस्';

  @override
  String get fromCatalogue => 'फिक्सिट स्टोरबाट';

  @override
  String get otherPart => 'अन्य सामान (लेख्नुहोस्)';

  @override
  String get partName => 'सामानको नाम';

  @override
  String get ledgerOverline => 'वित्तीय र सेवा खाता';

  @override
  String get earningsDesk => 'कमाइ र वारेन्टी';

  @override
  String get workLog => 'काम विवरण';

  @override
  String get jobsDoneLabel => 'गरिएका काम';

  @override
  String get grossRevenue => 'कुल आम्दानी';

  @override
  String get completedJobs => 'सम्पन्न';

  @override
  String get warrantyBy => 'वारेन्टी दिने';

  @override
  String get pendingSettlement => 'बाँकी भुक्तानी';

  @override
  String get netEarnings => 'खुद कमाइ';

  @override
  String get jobsLast7Days => 'पछिल्लो ७ दिनका काम';

  @override
  String get netLast7Days => 'पछिल्लो ७ दिनको दैनिक खुद कमाइ';

  @override
  String get recentInvoice => 'हालको बिल';

  @override
  String paidVia(String method) {
    return 'भुक्तानी · $method';
  }

  @override
  String get customerLabel => 'ग्राहक';

  @override
  String get transactionHistory => 'कामको इतिहास';

  @override
  String get noEarningsPeriod => 'यो अवधिमा सम्पन्न काम छैन।';

  @override
  String grossCommission(String gross, String commission) {
    return '$gross − $commission';
  }

  @override
  String get payouts => 'भुक्तानी';

  @override
  String get payoutPending => 'बाँकी';

  @override
  String paidOn(String date) {
    return '$date मा भुक्तानी';
  }

  @override
  String revisitScheduled(String when) {
    return '$when का लागि फेरि आउने तय भयो';
  }

  @override
  String get rejectClaim => 'दाबी अस्वीकार';

  @override
  String get rejectClaimBody =>
      'फिक्सिट कर्मचारीले तपाईंको कारण हेर्छन् र फेरि जान भन्न पनि सक्छन्।';

  @override
  String get rejectClaimHint => 'जस्तै: नयाँ चुहावट अर्कै पाइपमा हो, मेरो काम होइन';

  @override
  String get claimSentToFixit => 'दाबी फिक्सिट कर्मचारीलाई पठाइयो';

  @override
  String get warrantyClaimsTitle => 'वारेन्टी दाबी';

  @override
  String get warrantyClaimsBody => '२४ घण्टाभित्र जवाफ दिनुहोस्, नत्र फिक्सिटले सम्हाल्छ';

  @override
  String get noClaims => 'कुनै वारेन्टी दाबी छैन';

  @override
  String originalWork(String date, String scope) {
    return 'मूल काम $date: $scope';
  }

  @override
  String answerBy(String when) {
    return '$when सम्म जवाफ दिनुहोस्';
  }

  @override
  String yourReason(String reason) {
    return 'तपाईंको कारण: $reason';
  }

  @override
  String get scheduleRevisit => 'फेरि जाने समय';

  @override
  String get viewRevisit => 'पुनः भेटको काम हेर्नुहोस्';

  @override
  String get claimNeedsAnswer => 'जवाफ चाहिन्छ';

  @override
  String get daySun => 'आइतबार';

  @override
  String get dayMon => 'सोमबार';

  @override
  String get dayTue => 'मंगलबार';

  @override
  String get dayWed => 'बुधबार';

  @override
  String get dayThu => 'बिहीबार';

  @override
  String get dayFri => 'शुक्रबार';

  @override
  String get daySat => 'शनिबार';

  @override
  String get rangeInvalid => 'हरेक समय सुरु भएपछि मात्र सकिनुपर्छ';

  @override
  String get availabilitySaved => 'उपलब्धता सेभ भयो';

  @override
  String get availabilityBody => 'तपाईं खाली भएको समय मात्र ग्राहकले बुक गर्छन्';

  @override
  String get shiftsBody => 'फिक्सिट डिस्प्याचले तोकेको';

  @override
  String get availabilityMenuBody => 'साप्ताहिक समय, बिदा, यात्रा समय';

  @override
  String get weeklyHours => 'साप्ताहिक समय';

  @override
  String get weeklyHoursBody => 'तपाईंको नियमित तालिका। बीचमा बिदा भए दुई समय थप्नुहोस्।';

  @override
  String get working => 'काम गर्ने';

  @override
  String get dayOff => 'बिदा';

  @override
  String get addTimeRange => 'समय थप्नुहोस्';

  @override
  String get maxJobs => 'अधिकतम काम';

  @override
  String get travelBuffer => 'यात्रा समय';

  @override
  String get travelBufferBody => 'उपत्यकाभित्र यात्राका लागि कामबीच खाली राखिने समय।';

  @override
  String minutesShort(int minutes) {
    return '$minutes मिनेट';
  }

  @override
  String get saveAvailability => 'उपलब्धता सेभ गर्नुहोस्';

  @override
  String get shiftsSetByFixit =>
      'फिक्सिट टिम सदस्यको सिफ्ट डिस्प्याचले तोक्छ। परिवर्तनका लागि डिस्प्याचलाई सम्पर्क गर्नुहोस्।';

  @override
  String get daysOff => 'बिदाका दिन';

  @override
  String get daysOffBody => 'यी दिन तपाईंलाई बुकिङ आउँदैन';

  @override
  String get addDayOff => 'थप्नुहोस्';

  @override
  String get noDaysOff => 'कुनै बिदा तय छैन';

  @override
  String get holidaySuggestions => 'सार्वजनिक बिदा';

  @override
  String get docCitizenshipFront => 'नागरिकता / राष्ट्रिय परिचयपत्र (अगाडि)';

  @override
  String get docCitizenshipBack => 'नागरिकता / राष्ट्रिय परिचयपत्र (पछाडि)';

  @override
  String get docTradeCertificate => 'सीप प्रमाणपत्र (जस्तै CTEVT)';

  @override
  String get docPoliceClearance => 'प्रहरी प्रतिवेदन';

  @override
  String get docSelfie => 'परिचयपत्र समातेको सेल्फी';

  @override
  String get pickTrade => 'कम्तीमा एउटा सीप छान्नुहोस्';

  @override
  String get pickArea => 'कम्तीमा एउटा क्षेत्र छान्नुहोस्';

  @override
  String get yourTrades => 'तपाईंका सीप';

  @override
  String get yourTradesBody => 'यिनैका अनुरोध मात्र आउँछन्';

  @override
  String get serviceAreas => 'सेवा क्षेत्र';

  @override
  String get serviceAreasBody => 'जहाँसम्म जान सक्नुहुन्छ। पहिलो तपाईंको आधार हो।';

  @override
  String get placeLabel => 'तपाईंको ठाउँ (टोल / स्थान)';

  @override
  String get placeHint => 'जस्तै: धापाखेल, कुपण्डोल, गोंगबु';

  @override
  String placeInArea(String area) {
    return '$area क्षेत्र';
  }

  @override
  String get serviceAreaTag => 'सेवा क्षेत्र';

  @override
  String get nearestAreaLabel => 'नजिकको सेवा क्षेत्र';

  @override
  String get nearestAreaHelp =>
      'यो ठाउँ हामीलाई थाहा छैन। नजिकको क्षेत्र छान्नुहोस्, ताकि नजिकका पेशेवरले अनुरोध पाऊन्।';

  @override
  String get requestAreaChange => 'क्षेत्र परिवर्तन अनुरोध';

  @override
  String get areaChangeTitle => 'सेवा क्षेत्र परिवर्तन';

  @override
  String get areaChangeBody =>
      'काम गर्न चाहेका क्षेत्र छान्नुहोस्। लागू हुनु अघि Fixit एडमिनले जाँच गर्नुहुन्छ।';

  @override
  String get baseAreaLabel => 'मुख्य क्षेत्र (जहाँबाट सुरु गर्नुहुन्छ)';

  @override
  String get areaChangeNoteHint => 'किन क्षेत्र बदल्दै हुनुहुन्छ? (ऐच्छिक)';

  @override
  String get sendRequest => 'अनुरोध पठाउनुहोस्';

  @override
  String get areaChangePending => 'क्षेत्र परिवर्तन एडमिनको स्वीकृतिको पर्खाइमा';

  @override
  String get areaChangeRejected => 'तपाईंको पछिल्लो क्षेत्र परिवर्तन स्वीकृत भएन';

  @override
  String get areaChangeSent => 'अनुरोध पठाइयो। Fixit एडमिनले जाँच गर्नुहुनेछ।';

  @override
  String get areasLockedBody =>
      'तपाईं प्रमाणित हुनुहुन्छ, त्यसैले क्षेत्र बदल्न एडमिनको स्वीकृति चाहिन्छ।';

  @override
  String get profilePhoto => 'प्रोफाइल फोटो';

  @override
  String get changePhoto => 'फोटो बदल्नुहोस्';

  @override
  String get photoUpdated => 'फोटो अपडेट भयो';

  @override
  String get servicesYouDo => 'तपाईंले गर्ने सेवाहरू';

  @override
  String get servicesYouDoBody =>
      'आफूले लिने काम मात्र छान्नुहोस्। कुनै नछानेमा यस पेशाका सबै काम पाउनुहुन्छ।';

  @override
  String get placesYouCover => 'तपाईं काम गर्ने ठाउँहरू';

  @override
  String get placesYouCoverBody =>
      'जाने हरेक टोल वा ठाउँ लेख्नुहोस्, जस्तै धापाखेल वा कुपण्डोल, र जति चाहे थप्नुहोस्। सुझाव छान्नुहोस्, वा हामीलाई थाहा नभएको ठाउँका लागि नजिकको सेवा क्षेत्र छान्नुहोस्।';

  @override
  String get addPlace => 'ठाउँ थप्नुहोस्';

  @override
  String get noPlacesYet => 'अहिलेसम्म कुनै ठाउँ थपिएको छैन';

  @override
  String get addAtLeastOnePlace => 'काम गर्ने कम्तीमा एउटा ठाउँ थप्नुहोस्';

  @override
  String get emailNotConfirmed =>
      'यो खाताको इमेल पक्का भएको छैन, त्यसैले साइन इन हुँदैन। Fixit सपोर्टलाई पक्का गर्न भन्नुहोस्।';

  @override
  String get invalidLogin => 'इमेल वा पासवर्ड मिलेन। नयाँ हुनुहुन्छ? खाता बनाउनुहोस् थिच्नुहोस्।';

  @override
  String get alreadyRegistered => 'यो इमेलको खाता पहिले नै छ। साइन इन गर्नुहोस्।';

  @override
  String get yearsExperience => 'अनुभवका वर्ष';

  @override
  String get aboutYou => 'तपाईंको परिचय';

  @override
  String get aboutYouHint => 'जस्तै: १२ वर्षदेखि प्लम्बर, चुहावट र मोटर मर्मत';

  @override
  String get warrantyPolicyHint => 'जस्तै: मेरो कामको कुनै गल्तीमा निःशुल्क फेरि आउने';

  @override
  String get submittedTitle => 'समीक्षाका लागि पठाइयो';

  @override
  String get submittedBody => 'फिक्सिटले प्रायः २ कार्यदिनभित्र कागजात हेर्छ। हामी सूचना दिनेछौं।';

  @override
  String get getVerified => 'प्रमाणित हुनुहोस्';

  @override
  String get verifyStepNeeds => 'के चाहिन्छ';

  @override
  String get verifyStepTrades => 'सीप र क्षेत्र';

  @override
  String get verifyStepDocs => 'कागजात अपलोड';

  @override
  String get verifyIntro =>
      'ग्राहकले घर आउने व्यक्तिमाथि भरोसा गरून् भनेर फिक्सिटले हरेक पेशेवर जाँच्छ। हरेक जाँच मितिसहित ब्याजका रूपमा देखिन्छ।';

  @override
  String get needId => 'नागरिकता वा राष्ट्रिय परिचयपत्र';

  @override
  String get needIdBody => 'अगाडि र पछाडिको स्पष्ट फोटो।';

  @override
  String get needTrade => 'सीप प्रमाणपत्र (ऐच्छिक)';

  @override
  String get needTradeBody => 'CTEVT वा संस्थाको प्रमाणपत्रले \"सीप प्रमाणित\" ब्याज दिन्छ।';

  @override
  String get needPolice => 'प्रहरी प्रतिवेदन (ऐच्छिक)';

  @override
  String get needPoliceBody => 'नेपाल प्रहरीको प्रतिवेदनले \"प्रहरी प्रतिवेदन\" ब्याज दिन्छ।';

  @override
  String get needSelfie => 'एउटा सेल्फी';

  @override
  String get needSelfieBody => 'परिचयपत्र समातेर, अनुहार मिलाउन।';

  @override
  String get proProtection => 'फिक्सिट प्रो सुरक्षा';

  @override
  String get proProtectionBody =>
      'कुनै सदस्यता शुल्क छैन। ग्राहक कहिल्यै अलपत्र पर्दैनन्: फिक्सिट टिम आउँछ, त्यसैले तपाईंको रेटिङ सुरक्षित रहन्छ।';

  @override
  String get docsPrivate => 'कागजात गोप्य राखिन्छ र फिक्सिट कर्मचारीले मात्र देख्छन्।';

  @override
  String get uploadedTapReplace => 'अपलोड भयो · बदल्न थिच्नुहोस्';

  @override
  String get requiredDoc => 'आवश्यक';

  @override
  String get optionalDoc => 'ऐच्छिक';

  @override
  String get submitForReview => 'समीक्षाका लागि पठाउनुहोस्';

  @override
  String get noBadgesYet => 'फिक्सिटले कागजात जाँचेपछि ब्याज देखिन्छ।';

  @override
  String get exactLocation => 'ठ्याक्कै स्थान';

  @override
  String get pinExactLocationBody =>
      'पेसाकर्मी सिधै तपाईंको ढोकासम्म आउन सकून् भनेर नक्सामा घर पिन गर्नुहोस्।';

  @override
  String get pinBaseLocationBody =>
      'तपाईं प्रायः जहाँबाट काममा निस्कनुहुन्छ त्यो ठाउँ पिन गर्नुहोस्। ग्राहकले यो ठ्याक्कै ठाउँ देख्दैनन्।';

  @override
  String get pinOnMap => 'नक्सामा पिन गर्नुहोस्';

  @override
  String get changePin => 'पिन सार्नुहोस्';

  @override
  String get removePin => 'पिन हटाउनुहोस्';

  @override
  String get pinLocationTitle => 'आफ्नो स्थान पिन गर्नुहोस्';

  @override
  String get dragMapHint => 'पिन तपाईंको घरमा नपरेसम्म नक्सा सार्नुहोस्।';

  @override
  String get useMyLocation => 'मेरो स्थान प्रयोग गर्नुहोस्';

  @override
  String get confirmLocation => 'स्थान पक्का गर्नुहोस्';

  @override
  String get locationNotFound => 'तपाईंको स्थान भेटिएन। बरु नक्सा सारेर घरमा पिन राख्नुहोस्।';

  @override
  String get locationOutsideValley =>
      'यो स्थान काठमाडौं उपत्यकाबाहिर छ। फिक्सिट उपत्यकाभित्र मात्र उपलब्ध छ।';

  @override
  String get listView => 'सूची';

  @override
  String get mapView => 'नक्सा';

  @override
  String get prosMapNote => 'पिनले पेसाकर्मीको आधार क्षेत्र देखाउँछ, घर होइन।';

  @override
  String get approximateArea => 'अनुमानित क्षेत्र';

  @override
  String get noPinYet => 'ग्राहकले घर पिन गर्नुभएको छैन। चिनारीको सहायताले खोज्नुहोस्।';

  @override
  String get exactPin => 'ग्राहकले पिन गरेको स्थान';
}
