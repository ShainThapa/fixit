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
  String get signInSubtitle => 'हामी तपाईंलाई ६ अंकको कोड इमेल गर्छौं। पासवर्ड चाहिँदैन।';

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
  String get signIn => 'साइन इन';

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
}
