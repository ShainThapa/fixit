// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Fixit';

  @override
  String get tagline => 'Verified home services, on record.';

  @override
  String get onboarding1Title => 'Find a verified pro';

  @override
  String get onboarding1Body => 'See exactly what was checked about every professional, and when.';

  @override
  String get onboarding2Title => 'Track the job live';

  @override
  String get onboarding2Body => 'Follow your booking from request to arrival, step by step.';

  @override
  String get onboarding3Title => 'Your warranty, always on record';

  @override
  String get onboarding3Body =>
      'Every job becomes a record with an invoice and warranty you can claim in one tap.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get welcomeTitle => 'How will you use Fixit?';

  @override
  String get roleCustomerTitle => 'I need a service';

  @override
  String get roleCustomerBody => 'Book plumbers, electricians, cleaners and more.';

  @override
  String get roleProTitle => 'I provide services';

  @override
  String get roleProBody => 'Get jobs near you and build your verified profile.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'We\'ll email you a 6-digit code. No password needed.';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailInvalid => 'Enter a valid email address';

  @override
  String get sendCode => 'Send code';

  @override
  String get or => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get demoLoginTitle => 'Demo account (testing only)';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get verifyTitle => 'Enter your code';

  @override
  String verifyBody(String email) {
    return 'We sent a 6-digit code to $email.';
  }

  @override
  String get codeLabel => '6-digit code';

  @override
  String get codeInvalid => 'The code has 6 digits';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get codeSent => 'Code sent';

  @override
  String get profileSetupTitle => 'Set up your profile';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fieldRequired => 'Required';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '98XXXXXXXX';

  @override
  String get phoneInvalid => 'Enter a Nepal mobile number starting with 97 or 98';

  @override
  String get languageLabel => 'Language';

  @override
  String get addressSection => 'Your address';

  @override
  String get proAreaSection => 'Where you are based';

  @override
  String get districtLabel => 'District';

  @override
  String get areaLabel => 'Area';

  @override
  String get wardToleLabel => 'Ward / tole';

  @override
  String get wardToleHint => 'e.g. Ward 10, Shantinagar';

  @override
  String get landmarkLabel => 'Landmark';

  @override
  String get landmarkHint => 'e.g. Opposite Everest Bank, blue gate';

  @override
  String get landmarkHelp => 'Helps the professional find your home';

  @override
  String get saveAndContinue => 'Save and continue';

  @override
  String get privacyNotice =>
      'Your data is handled under Nepal\'s Privacy Act 2018 (Individual Privacy Act, 2075).';

  @override
  String get districtKathmandu => 'Kathmandu';

  @override
  String get districtLalitpur => 'Lalitpur';

  @override
  String get districtBhaktapur => 'Bhaktapur';

  @override
  String greeting(String name) {
    return 'Namaste, $name';
  }

  @override
  String get searchHint => 'What needs fixing?';

  @override
  String get categoriesTitle => 'Services';

  @override
  String get warrantiesExpiringTitle => 'Warranties expiring soon';

  @override
  String get noWarrantiesExpiring => 'Nothing expiring in the next 7 days.';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String rewardsPoints(int points) {
    return '$points points';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navBookings => 'Bookings';

  @override
  String get navRecords => 'Records';

  @override
  String get navStore => 'Store';

  @override
  String get navProfile => 'Profile';

  @override
  String comingInPhase(String phase) {
    return 'Coming in phase $phase';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get signOut => 'Sign out';

  @override
  String get noCategories => 'No services are available yet. Pull down to refresh.';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get errorOffline => 'You\'re offline. Check your connection and try again.';

  @override
  String get proDashboardTitle => 'Dashboard';

  @override
  String get verificationTitle => 'Verification';

  @override
  String get verificationDraft =>
      'Not submitted yet. Upload your documents to start receiving jobs.';

  @override
  String get verificationPending => 'Pending review. We\'ll notify you when it\'s done.';

  @override
  String get verificationApproved => 'Approved. You can receive jobs.';

  @override
  String get verificationNeedsInfo => 'More information needed.';

  @override
  String get verificationRejected => 'Not approved.';

  @override
  String get fixitTeamBadge => 'Fixit Team';

  @override
  String get fixitTeamBadgeLong => 'Employed and trained by Fixit';

  @override
  String get staffOnlyTitle => 'Use the admin console';

  @override
  String get staffOnlyBody =>
      'Admin accounts sign in to the Fixit admin console on the web, not this app.';

  @override
  String get configMissingTitle => 'Fixit isn\'t configured';

  @override
  String get configMissingBody =>
      'This build has no Supabase settings. Run it with:\nflutter run --dart-define-from-file=.env';
}
