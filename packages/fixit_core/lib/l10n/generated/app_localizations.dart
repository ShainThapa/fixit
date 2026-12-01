import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ne')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Fixit'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Verified home services, on record.'**
  String get tagline;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Find a verified pro'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'See exactly what was checked about every professional, and when.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Track the job live'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Follow your booking from request to arrival, step by step.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Your warranty, always on record'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Every job becomes a record with an invoice and warranty you can claim in one tap.'**
  String get onboarding3Body;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you use Fixit?'**
  String get welcomeTitle;

  /// No description provided for @roleCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'I need a service'**
  String get roleCustomerTitle;

  /// No description provided for @roleCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'Book plumbers, electricians, cleaners and more.'**
  String get roleCustomerBody;

  /// No description provided for @roleProTitle.
  ///
  /// In en, this message translates to:
  /// **'I provide services'**
  String get roleProTitle;

  /// No description provided for @roleProBody.
  ///
  /// In en, this message translates to:
  /// **'Get jobs near you and build your verified profile.'**
  String get roleProBody;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email and password.'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @demoLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo account (testing only)'**
  String get demoLoginTitle;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up with your email and a password.'**
  String get createAccountSubtitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to Fixit?'**
  String get noAccountPrompt;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @confirmEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get confirmEmailSent;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {email}.'**
  String verifyBody(String email);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code has 6 digits'**
  String get codeInvalid;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent'**
  String get codeSent;

  /// No description provided for @profileSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get profileSetupTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'98XXXXXXXX'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a Nepal mobile number starting with 97 or 98'**
  String get phoneInvalid;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @addressSection.
  ///
  /// In en, this message translates to:
  /// **'Your address'**
  String get addressSection;

  /// No description provided for @proAreaSection.
  ///
  /// In en, this message translates to:
  /// **'Where you are based'**
  String get proAreaSection;

  /// No description provided for @districtLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtLabel;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get areaLabel;

  /// No description provided for @wardToleLabel.
  ///
  /// In en, this message translates to:
  /// **'Ward / tole'**
  String get wardToleLabel;

  /// No description provided for @wardToleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ward 10, Shantinagar'**
  String get wardToleHint;

  /// No description provided for @landmarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmarkLabel;

  /// No description provided for @landmarkHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Opposite Everest Bank, blue gate'**
  String get landmarkHint;

  /// No description provided for @landmarkHelp.
  ///
  /// In en, this message translates to:
  /// **'Helps the professional find your home'**
  String get landmarkHelp;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveAndContinue;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your data is handled under Nepal\'s Privacy Act 2018 (Individual Privacy Act, 2075).'**
  String get privacyNotice;

  /// No description provided for @districtKathmandu.
  ///
  /// In en, this message translates to:
  /// **'Kathmandu'**
  String get districtKathmandu;

  /// No description provided for @districtLalitpur.
  ///
  /// In en, this message translates to:
  /// **'Lalitpur'**
  String get districtLalitpur;

  /// No description provided for @districtBhaktapur.
  ///
  /// In en, this message translates to:
  /// **'Bhaktapur'**
  String get districtBhaktapur;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String greeting(String name);

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing?'**
  String get searchHint;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get categoriesTitle;

  /// No description provided for @warrantiesExpiringTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranties expiring soon'**
  String get warrantiesExpiringTitle;

  /// No description provided for @noWarrantiesExpiring.
  ///
  /// In en, this message translates to:
  /// **'Nothing expiring in the next 7 days.'**
  String get noWarrantiesExpiring;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String rewardsPoints(int points);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get navBookings;

  /// No description provided for @navRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get navRecords;

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @comingInPhase.
  ///
  /// In en, this message translates to:
  /// **'Coming in phase {phase}'**
  String comingInPhase(String phase);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @nepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get nepali;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No services are available yet. Pull down to refresh.'**
  String get noCategories;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @proDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get proDashboardTitle;

  /// No description provided for @verificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get verificationTitle;

  /// No description provided for @verificationDraft.
  ///
  /// In en, this message translates to:
  /// **'Not submitted yet. Upload your documents to start receiving jobs.'**
  String get verificationDraft;

  /// No description provided for @verificationPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review. We\'ll notify you when it\'s done.'**
  String get verificationPending;

  /// No description provided for @verificationApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved. You can receive jobs.'**
  String get verificationApproved;

  /// No description provided for @verificationNeedsInfo.
  ///
  /// In en, this message translates to:
  /// **'More information needed.'**
  String get verificationNeedsInfo;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Not approved.'**
  String get verificationRejected;

  /// No description provided for @fixitTeamBadge.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team'**
  String get fixitTeamBadge;

  /// No description provided for @fixitTeamBadgeLong.
  ///
  /// In en, this message translates to:
  /// **'Employed and trained by Fixit'**
  String get fixitTeamBadgeLong;

  /// No description provided for @staffOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the admin console'**
  String get staffOnlyTitle;

  /// No description provided for @staffOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Admin accounts sign in to the Fixit admin console on the web, not this app.'**
  String get staffOnlyBody;

  /// No description provided for @configMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixit isn\'t configured'**
  String get configMissingTitle;

  /// No description provided for @configMissingBody.
  ///
  /// In en, this message translates to:
  /// **'This build has no Supabase settings. Run it with:\nflutter run --dart-define-from-file=.env'**
  String get configMissingBody;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the experience that\'s right for you.'**
  String get welcomeSubtitle;

  /// No description provided for @orContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'or continue with email'**
  String get orContinueWithEmail;

  /// No description provided for @secureNetwork.
  ///
  /// In en, this message translates to:
  /// **'Encrypted & verified service network'**
  String get secureNetwork;

  /// No description provided for @illoPlumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get illoPlumbing;

  /// No description provided for @illoElectrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get illoElectrical;

  /// No description provided for @illoVerifiedPros.
  ///
  /// In en, this message translates to:
  /// **'Verified pros'**
  String get illoVerifiedPros;

  /// No description provided for @illoRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Invoice & warranty saved'**
  String get illoRecordSaved;

  /// No description provided for @stepRequested.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get stepRequested;

  /// No description provided for @stepAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get stepAccepted;

  /// No description provided for @stepOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get stepOnTheWay;

  /// No description provided for @stepRepairing.
  ///
  /// In en, this message translates to:
  /// **'Repairing'**
  String get stepRepairing;

  /// No description provided for @stepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stepDone;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This helps us personalise your Fixit home service experience.'**
  String get profileSetupSubtitle;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @claim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claim;

  /// No description provided for @redeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get redeem;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @pts.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get pts;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity {count}'**
  String quantityLabel(int count);

  /// No description provided for @ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String ratingLabel(String rating);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(String step, String total);

  /// No description provided for @bsLabel.
  ///
  /// In en, this message translates to:
  /// **'BS {date}'**
  String bsLabel(String date);

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotifications;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @photoNumber.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}'**
  String photoNumber(int n);

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @addPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos (optional, up to 4)'**
  String get addPhotosTitle;

  /// No description provided for @addPhotosBody.
  ///
  /// In en, this message translates to:
  /// **'Photos help the professional bring the right parts.'**
  String get addPhotosBody;

  /// No description provided for @bookService.
  ///
  /// In en, this message translates to:
  /// **'Book a service'**
  String get bookService;

  /// No description provided for @cancelBookingFlow.
  ///
  /// In en, this message translates to:
  /// **'Close booking'**
  String get cancelBookingFlow;

  /// No description provided for @chooseService.
  ///
  /// In en, this message translates to:
  /// **'Choose a service'**
  String get chooseService;

  /// No description provided for @chooseServiceIn.
  ///
  /// In en, this message translates to:
  /// **'What do you need in {category}?'**
  String chooseServiceIn(String category);

  /// No description provided for @chooseServiceBody.
  ///
  /// In en, this message translates to:
  /// **'Prices are estimates set by Fixit. You pay the final amount after the job.'**
  String get chooseServiceBody;

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No services in this category yet'**
  String get noServices;

  /// No description provided for @warrantyDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{No warranty} =1{1-day warranty} other{{days}-day warranty}}'**
  String warrantyDays(int days);

  /// No description provided for @describeTitle.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get describeTitle;

  /// No description provided for @whatsWrong.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get whatsWrong;

  /// No description provided for @describeLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything else? (optional)'**
  String get describeLabel;

  /// No description provided for @describeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kitchen tap drips even when fully closed'**
  String get describeHint;

  /// No description provided for @describeNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one chip or write a few words.'**
  String get describeNeedOne;

  /// No description provided for @urgentToday.
  ///
  /// In en, this message translates to:
  /// **'Urgent / today'**
  String get urgentToday;

  /// No description provided for @urgentTodayBody.
  ///
  /// In en, this message translates to:
  /// **'We prioritise your request.'**
  String get urgentTodayBody;

  /// No description provided for @urgentFee.
  ///
  /// In en, this message translates to:
  /// **'Urgent fee'**
  String get urgentFee;

  /// No description provided for @urgentFeeExtra.
  ///
  /// In en, this message translates to:
  /// **'+{amount} urgent fee'**
  String urgentFeeExtra(String amount);

  /// No description provided for @fixitTeamOption.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team (our own staff)'**
  String get fixitTeamOption;

  /// No description provided for @fixitTeamOptionBody.
  ///
  /// In en, this message translates to:
  /// **'Employed and trained by Fixit, with a Fixit-backed warranty. Earliest visit: {when}'**
  String fixitTeamOptionBody(String when);

  /// No description provided for @pickTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get pickTimeTitle;

  /// No description provided for @asap.
  ///
  /// In en, this message translates to:
  /// **'As soon as possible'**
  String get asap;

  /// No description provided for @asapBody.
  ///
  /// In en, this message translates to:
  /// **'Within the next 1–3 hours'**
  String get asapBody;

  /// No description provided for @asapWindow.
  ///
  /// In en, this message translates to:
  /// **'As soon as possible ({window})'**
  String asapWindow(String window);

  /// No description provided for @pickDateTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get pickDateTime;

  /// No description provided for @pickDateTimeBody.
  ///
  /// In en, this message translates to:
  /// **'Only times when a verified pro is free'**
  String get pickDateTimeBody;

  /// No description provided for @addAddressFirst.
  ///
  /// In en, this message translates to:
  /// **'Add an address first'**
  String get addAddressFirst;

  /// No description provided for @noSlotsLeft.
  ///
  /// In en, this message translates to:
  /// **'No times left on this day'**
  String get noSlotsLeft;

  /// No description provided for @noSlotsLeftBody.
  ///
  /// In en, this message translates to:
  /// **'Try another day.'**
  String get noSlotsLeftBody;

  /// No description provided for @prosFree.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pro free} other{{count} pros free}}'**
  String prosFree(int count);

  /// No description provided for @slotFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get slotFull;

  /// No description provided for @serviceAddress.
  ///
  /// In en, this message translates to:
  /// **'Service address'**
  String get serviceAddress;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a new address'**
  String get addNewAddress;

  /// No description provided for @bookingDraftLost.
  ///
  /// In en, this message translates to:
  /// **'This booking was not finished. Please start again.'**
  String get bookingDraftLost;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @chooseProTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a professional'**
  String get chooseProTitle;

  /// No description provided for @letFixitChoose.
  ///
  /// In en, this message translates to:
  /// **'Let Fixit choose the best match'**
  String get letFixitChoose;

  /// No description provided for @letFixitChooseBody.
  ///
  /// In en, this message translates to:
  /// **'Nearest, highest-rated pro who is free'**
  String get letFixitChooseBody;

  /// No description provided for @jobsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job} other{{count} jobs}}'**
  String jobsDone(int count);

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kmAway(String km);

  /// No description provided for @estimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate {price}'**
  String estimate(String price);

  /// No description provided for @viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get viewProfile;

  /// No description provided for @badgeId.
  ///
  /// In en, this message translates to:
  /// **'ID verified'**
  String get badgeId;

  /// No description provided for @badgeTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade certified'**
  String get badgeTrade;

  /// No description provided for @badgePolice.
  ///
  /// In en, this message translates to:
  /// **'Police cleared'**
  String get badgePolice;

  /// No description provided for @badgeBackground.
  ///
  /// In en, this message translates to:
  /// **'Background checked'**
  String get badgeBackground;

  /// No description provided for @fixitTeamWillHandle.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team will handle it'**
  String get fixitTeamWillHandle;

  /// No description provided for @fixitTeamWillHandleBody.
  ///
  /// In en, this message translates to:
  /// **'No independent professional is free right now. A trained Fixit Team professional will come to your home.'**
  String get fixitTeamWillHandleBody;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @warrantyLabel.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get warrantyLabel;

  /// No description provided for @fixitTeamWarranty.
  ///
  /// In en, this message translates to:
  /// **'Guaranteed by Fixit'**
  String get fixitTeamWarranty;

  /// No description provided for @earliestVisit.
  ///
  /// In en, this message translates to:
  /// **'Earliest visit'**
  String get earliestVisit;

  /// No description provided for @noTeamThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No one free in the next 7 days'**
  String get noTeamThisWeek;

  /// No description provided for @fixitTeamAccepted.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team selected'**
  String get fixitTeamAccepted;

  /// No description provided for @acceptFixitTeam.
  ///
  /// In en, this message translates to:
  /// **'Accept Fixit Team'**
  String get acceptFixitTeam;

  /// No description provided for @pickAnotherTime.
  ///
  /// In en, this message translates to:
  /// **'Pick another time'**
  String get pickAnotherTime;

  /// No description provided for @reviewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Review and confirm'**
  String get reviewConfirm;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @photosAttached.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo attached} other{{count} photos attached}}'**
  String photosAttached(int count);

  /// No description provided for @photosNotUploaded.
  ///
  /// In en, this message translates to:
  /// **'Booking made, but the photos could not be uploaded.'**
  String get photosNotUploaded;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @cashAfterJob.
  ///
  /// In en, this message translates to:
  /// **'Cash after job'**
  String get cashAfterJob;

  /// No description provided for @payAfterJobNote.
  ///
  /// In en, this message translates to:
  /// **'You pay after the job is done.'**
  String get payAfterJobNote;

  /// No description provided for @voucher.
  ///
  /// In en, this message translates to:
  /// **'Voucher'**
  String get voucher;

  /// No description provided for @noVoucher.
  ///
  /// In en, this message translates to:
  /// **'Don\'t use a voucher'**
  String get noVoucher;

  /// No description provided for @welcomeOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome gift: {amount} free service'**
  String welcomeOfferTitle(String amount);

  /// No description provided for @welcomeOfferBody.
  ///
  /// In en, this message translates to:
  /// **'New to Fixit? Redeem it and your next job is free up to {amount}. Redeem by {date}.'**
  String welcomeOfferBody(String amount, String date);

  /// No description provided for @welcomeOfferReady.
  ///
  /// In en, this message translates to:
  /// **'Your {amount} free-service voucher is ready'**
  String welcomeOfferReady(String amount);

  /// No description provided for @welcomeOfferReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Pick it at checkout before {date}. It covers one booking: the whole voucher is used even if the job costs less.'**
  String welcomeOfferReadyBody(String date);

  /// No description provided for @welcomeOfferRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Voucher added. Pick it at checkout when you book.'**
  String get welcomeOfferRedeemed;

  /// No description provided for @freeServiceUpTo.
  ///
  /// In en, this message translates to:
  /// **'Free service up to {amount}'**
  String freeServiceUpTo(String amount);

  /// No description provided for @proBonusTitle.
  ///
  /// In en, this message translates to:
  /// **'{amount} bonus at {goal} jobs'**
  String proBonusTitle(String amount, String goal);

  /// No description provided for @proBonusProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {goal} jobs done'**
  String proBonusProgress(String done, String goal);

  /// No description provided for @proBonusEarned.
  ///
  /// In en, this message translates to:
  /// **'Bonus earned: {amount}'**
  String proBonusEarned(String amount);

  /// No description provided for @proBonusEarnedBody.
  ///
  /// In en, this message translates to:
  /// **'Well done! It\'s added to your next payout.'**
  String get proBonusEarnedBody;

  /// No description provided for @voucherOff.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String voucherOff(String amount);

  /// No description provided for @estimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get estimatedCost;

  /// No description provided for @youPayAfterJob.
  ///
  /// In en, this message translates to:
  /// **'You pay after the job'**
  String get youPayAfterJob;

  /// No description provided for @finalPriceNote.
  ///
  /// In en, this message translates to:
  /// **'The final price is on your invoice, based on the work and parts used.'**
  String get finalPriceNote;

  /// No description provided for @cancellationPolicy.
  ///
  /// In en, this message translates to:
  /// **'Free cancellation until a professional accepts. After that a {fee} fee applies.'**
  String cancellationPolicy(String fee);

  /// No description provided for @bookingConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookingConfirmedTitle;

  /// No description provided for @bookingId.
  ///
  /// In en, this message translates to:
  /// **'Booking ID {ref}'**
  String bookingId(String ref);

  /// No description provided for @whatHappensNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get whatHappensNext;

  /// No description provided for @nextMarket1.
  ///
  /// In en, this message translates to:
  /// **'We send your request to the professional, who accepts within 15 minutes.'**
  String get nextMarket1;

  /// No description provided for @nextMarket2.
  ///
  /// In en, this message translates to:
  /// **'If they can\'t, we offer it to the next best pro, or Fixit Team comes instead.'**
  String get nextMarket2;

  /// No description provided for @nextTeam1.
  ///
  /// In en, this message translates to:
  /// **'Fixit dispatch assigns a trained Fixit Team member to your booking.'**
  String get nextTeam1;

  /// No description provided for @nextTeam2.
  ///
  /// In en, this message translates to:
  /// **'You\'ll see their name, photo and verification badges here.'**
  String get nextTeam2;

  /// No description provided for @nextCommon3.
  ///
  /// In en, this message translates to:
  /// **'Track them live on the day. After the job, your record and warranty appear in Records.'**
  String get nextCommon3;

  /// No description provided for @viewBooking.
  ///
  /// In en, this message translates to:
  /// **'View booking'**
  String get viewBooking;

  /// No description provided for @proProfile.
  ///
  /// In en, this message translates to:
  /// **'Professional'**
  String get proProfile;

  /// No description provided for @proUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This professional is not available'**
  String get proUnavailable;

  /// No description provided for @ratingShort.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get ratingShort;

  /// No description provided for @jobsShort.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobsShort;

  /// No description provided for @yearsShort.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get yearsShort;

  /// No description provided for @acceptShort.
  ///
  /// In en, this message translates to:
  /// **'Accepts'**
  String get acceptShort;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @skillsAreas.
  ///
  /// In en, this message translates to:
  /// **'Skills and areas'**
  String get skillsAreas;

  /// No description provided for @verificationDetails.
  ///
  /// In en, this message translates to:
  /// **'What Fixit checked'**
  String get verificationDetails;

  /// No description provided for @verificationDetailsBody.
  ///
  /// In en, this message translates to:
  /// **'Each check and the date it was done'**
  String get verificationDetailsBody;

  /// No description provided for @notChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get notChecked;

  /// No description provided for @checkedOn.
  ///
  /// In en, this message translates to:
  /// **'Checked {date}'**
  String checkedOn(String date);

  /// No description provided for @idRef.
  ///
  /// In en, this message translates to:
  /// **'ID {ref}'**
  String idRef(String ref);

  /// No description provided for @warrantyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Warranty policy'**
  String get warrantyPolicy;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Reviews} =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @noReviewsYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviewsYet;

  /// No description provided for @verifiedReview.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedReview;

  /// No description provided for @choosePro.
  ///
  /// In en, this message translates to:
  /// **'Choose {name}'**
  String choosePro(String name);

  /// No description provided for @tagOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get tagOnTime;

  /// No description provided for @tagCleanWork.
  ///
  /// In en, this message translates to:
  /// **'Clean work'**
  String get tagCleanWork;

  /// No description provided for @tagFairPrice.
  ///
  /// In en, this message translates to:
  /// **'Fair price'**
  String get tagFairPrice;

  /// No description provided for @tagPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite'**
  String get tagPolite;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with {method}'**
  String payWith(String method);

  /// No description provided for @demoPaymentNote.
  ///
  /// In en, this message translates to:
  /// **'Demo payment: no real money moves. eSewa and Khalti will be connected later.'**
  String get demoPaymentNote;

  /// No description provided for @demoPaySuccess.
  ///
  /// In en, this message translates to:
  /// **'Simulate successful payment'**
  String get demoPaySuccess;

  /// No description provided for @demoPayFail.
  ///
  /// In en, this message translates to:
  /// **'Simulate failed payment'**
  String get demoPayFail;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payEsewa.
  ///
  /// In en, this message translates to:
  /// **'eSewa'**
  String get payEsewa;

  /// No description provided for @payKhalti.
  ///
  /// In en, this message translates to:
  /// **'Khalti'**
  String get payKhalti;

  /// No description provided for @demoTag.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoTag;

  /// No description provided for @qrPayTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan to pay'**
  String get qrPayTitle;

  /// No description provided for @qrPaySteps.
  ///
  /// In en, this message translates to:
  /// **'Open the {method} app and scan this code. Paying from this phone? Take a screenshot, then choose Scan from gallery in the app.'**
  String qrPaySteps(String method);

  /// No description provided for @qrPayExact.
  ///
  /// In en, this message translates to:
  /// **'Pay the exact amount, then tap I\'ve paid.'**
  String get qrPayExact;

  /// No description provided for @qrPaid.
  ///
  /// In en, this message translates to:
  /// **'I\'ve paid'**
  String get qrPaid;

  /// No description provided for @qrCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'{method} QR code'**
  String qrCodeLabel(String method);

  /// No description provided for @qrCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Fixit\'s payment QR codes'**
  String get qrCodesTitle;

  /// No description provided for @walletQrBody.
  ///
  /// In en, this message translates to:
  /// **'Pay by scanning Fixit\'s QR code'**
  String get walletQrBody;

  /// No description provided for @shopEssentials.
  ///
  /// In en, this message translates to:
  /// **'Shop Essentials'**
  String get shopEssentials;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Track deliveries and past orders'**
  String get myOrdersBody;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products, tools and materials'**
  String get searchProducts;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get allProducts;

  /// No description provided for @showingItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Showing 1 item} other{Showing {count} items}}'**
  String showingItems(int count);

  /// No description provided for @inStockOnly.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStockOnly;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortBy;

  /// No description provided for @sortPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get sortPopular;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: low to high'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: high to low'**
  String get sortPriceHigh;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @fastDelivery.
  ///
  /// In en, this message translates to:
  /// **'Fast delivery'**
  String get fastDelivery;

  /// No description provided for @deliveryBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Hardware and repair materials, delivered across the valley'**
  String get deliveryBannerTitle;

  /// No description provided for @deliveryBannerBody.
  ///
  /// In en, this message translates to:
  /// **'From local depots, usually the same day.'**
  String get deliveryBannerBody;

  /// No description provided for @freeDeliveryAbove.
  ///
  /// In en, this message translates to:
  /// **'Free delivery on orders above {amount}.'**
  String freeDeliveryAbove(String amount);

  /// No description provided for @inCartCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in cart, add one more'**
  String inCartCount(int count);

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'{name} added to cart'**
  String addedToCart(String name);

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String lowStock(int count);

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @cartSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {total}'**
  String cartSummary(int count, String total);

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @productUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This product is no longer available'**
  String get productUnavailable;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @deliveryHighlight.
  ///
  /// In en, this message translates to:
  /// **'Delivered to your door'**
  String get deliveryHighlight;

  /// No description provided for @deliveryHighlightBody.
  ///
  /// In en, this message translates to:
  /// **'Usually the same day inside the Kathmandu Valley.'**
  String get deliveryHighlightBody;

  /// No description provided for @genuineHighlight.
  ///
  /// In en, this message translates to:
  /// **'Genuine parts'**
  String get genuineHighlight;

  /// No description provided for @genuineHighlightBody.
  ///
  /// In en, this message translates to:
  /// **'Sourced from authorised dealers.'**
  String get genuineHighlightBody;

  /// No description provided for @addToJobHighlight.
  ///
  /// In en, this message translates to:
  /// **'Add to my job'**
  String get addToJobHighlight;

  /// No description provided for @addToJobHighlightBody.
  ///
  /// In en, this message translates to:
  /// **'Your professional can bring it to your booking.'**
  String get addToJobHighlightBody;

  /// No description provided for @needProInstall.
  ///
  /// In en, this message translates to:
  /// **'Need a pro to install?'**
  String get needProInstall;

  /// No description provided for @needProInstallBody.
  ///
  /// In en, this message translates to:
  /// **'Verified professionals, often within the hour.'**
  String get needProInstallBody;

  /// No description provided for @bookPro.
  ///
  /// In en, this message translates to:
  /// **'Book a pro'**
  String get bookPro;

  /// No description provided for @promoInvalid.
  ///
  /// In en, this message translates to:
  /// **'This promo code is not valid'**
  String get promoInvalid;

  /// No description provided for @promoApplied.
  ///
  /// In en, this message translates to:
  /// **'{code} applied'**
  String promoApplied(String code);

  /// No description provided for @storeOrder.
  ///
  /// In en, this message translates to:
  /// **'Fixit store order'**
  String get storeOrder;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed. Nothing was charged.'**
  String get paymentFailed;

  /// No description provided for @orderPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get orderPlaced;

  /// No description provided for @orderPlacedBody.
  ///
  /// In en, this message translates to:
  /// **'Order {ref} for {total} is confirmed.'**
  String orderPlacedBody(String ref, String total);

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmpty;

  /// No description provided for @cartEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add parts and supplies from the store.'**
  String get cartEmptyBody;

  /// No description provided for @browseStore.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get browseStore;

  /// No description provided for @promoCode.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get promoCode;

  /// No description provided for @usePoints.
  ///
  /// In en, this message translates to:
  /// **'Use my points ({points} available)'**
  String usePoints(String points);

  /// No description provided for @usePointsBody.
  ///
  /// In en, this message translates to:
  /// **'1 point = रु 1, up to 20% of the items'**
  String get usePointsBody;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery address'**
  String get deliveryAddress;

  /// No description provided for @addToMyJob.
  ///
  /// In en, this message translates to:
  /// **'Bring with my booking'**
  String get addToMyJob;

  /// No description provided for @addToMyJobHelp.
  ///
  /// In en, this message translates to:
  /// **'The professional brings these parts to the job.'**
  String get addToMyJobHelp;

  /// No description provided for @deliverToDoor.
  ///
  /// In en, this message translates to:
  /// **'No, deliver to my door'**
  String get deliverToDoor;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get cashOnDelivery;

  /// No description provided for @deliveryFee.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryFee;

  /// No description provided for @pointsDiscount.
  ///
  /// In en, this message translates to:
  /// **'Points ({points})'**
  String pointsDiscount(String points);

  /// No description provided for @genuineGuarantee.
  ///
  /// In en, this message translates to:
  /// **'Genuine repair materials guarantee'**
  String get genuineGuarantee;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'Place order ({total})'**
  String placeOrder(String total);

  /// No description provided for @orderPlacedStatus.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get orderPlacedStatus;

  /// No description provided for @orderPacked.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get orderPacked;

  /// No description provided for @orderOutForDelivery.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get orderOutForDelivery;

  /// No description provided for @orderDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderDelivered;

  /// No description provided for @orderCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderCancelled;

  /// No description provided for @noOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get noOrders;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderNotFound.
  ///
  /// In en, this message translates to:
  /// **'Order not found'**
  String get orderNotFound;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Order tracking'**
  String get trackOrder;

  /// No description provided for @orderCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled. Any points or vouchers were returned.'**
  String get orderCancelledBody;

  /// No description provided for @orderedOn.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get orderedOn;

  /// No description provided for @bringWithJob.
  ///
  /// In en, this message translates to:
  /// **'Brought with booking'**
  String get bringWithJob;

  /// No description provided for @cancelOrderQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderQ;

  /// No description provided for @cancelOrderBody.
  ///
  /// In en, this message translates to:
  /// **'You can cancel until the order is packed. Points and vouchers are returned.'**
  String get cancelOrderBody;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @statusRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get statusRequested;

  /// No description provided for @statusAwaitingDispatch.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team assigning'**
  String get statusAwaitingDispatch;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Finding another pro'**
  String get statusRejected;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Finding another pro'**
  String get statusExpired;

  /// No description provided for @statusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get statusOnTheWay;

  /// No description provided for @statusArrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get statusArrived;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelledByCustomer.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelledByCustomer;

  /// No description provided for @statusCancelledByPro.
  ///
  /// In en, this message translates to:
  /// **'Pro cancelled'**
  String get statusCancelledByPro;

  /// No description provided for @statusDisputed.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get statusDisputed;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @helpRequested.
  ///
  /// In en, this message translates to:
  /// **'We have sent your request to a verified professional and are waiting for them to accept.'**
  String get helpRequested;

  /// No description provided for @helpAwaitingDispatch.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team is taking care of your booking. A member will be assigned shortly.'**
  String get helpAwaitingDispatch;

  /// No description provided for @helpAccepted.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted. You can chat with them before the visit.'**
  String helpAccepted(String name);

  /// No description provided for @helpFindingAnother.
  ///
  /// In en, this message translates to:
  /// **'We are finding another professional for you.'**
  String get helpFindingAnother;

  /// No description provided for @helpOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way. Track them live.'**
  String helpOnTheWay(String name);

  /// No description provided for @helpArrived.
  ///
  /// In en, this message translates to:
  /// **'{name} has arrived at your home.'**
  String helpArrived(String name);

  /// No description provided for @helpInProgress.
  ///
  /// In en, this message translates to:
  /// **'{name} is working on the job.'**
  String helpInProgress(String name);

  /// No description provided for @helpCompleted.
  ///
  /// In en, this message translates to:
  /// **'Done! Your service record and warranty are saved.'**
  String get helpCompleted;

  /// No description provided for @helpCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking was cancelled.'**
  String get helpCancelled;

  /// No description provided for @helpDisputed.
  ///
  /// In en, this message translates to:
  /// **'Fixit staff are reviewing your report.'**
  String get helpDisputed;

  /// No description provided for @proSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{experience} · {jobs}'**
  String proSubtitle(String experience, String jobs);

  /// No description provided for @yearsExp.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 yr exp} other{{years} yrs exp}}'**
  String yearsExp(int years);

  /// No description provided for @callPro.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callPro(String name);

  /// No description provided for @chatWith.
  ///
  /// In en, this message translates to:
  /// **'Chat with {name}'**
  String chatWith(String name);

  /// No description provided for @completedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String completedOn(String date);

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} (assigned)'**
  String assignedTo(String name);

  /// No description provided for @invoiceAvailable.
  ///
  /// In en, this message translates to:
  /// **'Invoice available'**
  String get invoiceAvailable;

  /// No description provided for @cancelFeeCharged.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee {fee}'**
  String cancelFeeCharged(String fee);

  /// No description provided for @liveTracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking'**
  String get liveTracking;

  /// No description provided for @viewWarrantyInvoice.
  ///
  /// In en, this message translates to:
  /// **'Warranty & invoice'**
  String get viewWarrantyInvoice;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @warrantyExpired.
  ///
  /// In en, this message translates to:
  /// **'Warranty expired'**
  String get warrantyExpired;

  /// No description provided for @warrantyActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Warranty active · 1 day left} other{Warranty active · {days} days left}}'**
  String warrantyActiveDays(int days);

  /// No description provided for @tabInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get tabInProgress;

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get tabCompleted;

  /// No description provided for @tabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tabCancelled;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @myBookingsBody.
  ///
  /// In en, this message translates to:
  /// **'Manage scheduled and active services'**
  String get myBookingsBody;

  /// No description provided for @activeTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active} other{{count} active}}'**
  String activeTasks(int count);

  /// No description provided for @noActiveBookings.
  ///
  /// In en, this message translates to:
  /// **'No job in progress right now'**
  String get noActiveBookings;

  /// No description provided for @noUpcomingBookings.
  ///
  /// In en, this message translates to:
  /// **'No upcoming bookings'**
  String get noUpcomingBookings;

  /// No description provided for @noPastBookings.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs yet'**
  String get noPastBookings;

  /// No description provided for @noCancelledBookings.
  ///
  /// In en, this message translates to:
  /// **'No cancelled bookings'**
  String get noCancelledBookings;

  /// No description provided for @completedWarranties.
  ///
  /// In en, this message translates to:
  /// **'Records & warranties'**
  String get completedWarranties;

  /// No description provided for @allRecords.
  ///
  /// In en, this message translates to:
  /// **'All records'**
  String get allRecords;

  /// No description provided for @householdHistory.
  ///
  /// In en, this message translates to:
  /// **'Household history'**
  String get householdHistory;

  /// No description provided for @householdHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Spending, jobs and maintenance due'**
  String get householdHistoryBody;

  /// No description provided for @booking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get booking;

  /// No description provided for @shareJob.
  ///
  /// In en, this message translates to:
  /// **'Share job details'**
  String get shareJob;

  /// No description provided for @emergencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Emergency help'**
  String get emergencyHelp;

  /// No description provided for @bookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Booking not found'**
  String get bookingNotFound;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'Fixit job {ref}: {service}, {when}. Professional: {name}, verified ID {id}.'**
  String shareText(String ref, String service, String when, String name, String id);

  /// No description provided for @rateJob.
  ///
  /// In en, this message translates to:
  /// **'Rate this job'**
  String get rateJob;

  /// No description provided for @when.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get when;

  /// No description provided for @problem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get problem;

  /// No description provided for @cancellationFee.
  ///
  /// In en, this message translates to:
  /// **'Cancellation fee'**
  String get cancellationFee;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @serviceRecord.
  ///
  /// In en, this message translates to:
  /// **'Service record'**
  String get serviceRecord;

  /// No description provided for @reportOpen.
  ///
  /// In en, this message translates to:
  /// **'Your report is open. Fixit staff will contact you.'**
  String get reportOpen;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @reschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get reschedule;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelFeeApplies.
  ///
  /// In en, this message translates to:
  /// **'A {fee} cancellation fee applies because a professional has accepted.'**
  String cancelFeeApplies(String fee);

  /// No description provided for @cancelFree.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel: no professional has accepted yet.'**
  String get cancelFree;

  /// No description provided for @reasonChangedMind.
  ///
  /// In en, this message translates to:
  /// **'I changed my mind'**
  String get reasonChangedMind;

  /// No description provided for @reasonFixedMyself.
  ///
  /// In en, this message translates to:
  /// **'I fixed it myself'**
  String get reasonFixedMyself;

  /// No description provided for @reasonWrongTime.
  ///
  /// In en, this message translates to:
  /// **'Wrong time or address'**
  String get reasonWrongTime;

  /// No description provided for @reasonTooLong.
  ///
  /// In en, this message translates to:
  /// **'Taking too long'**
  String get reasonTooLong;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @cancelBookingQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelBookingQ;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @cancelledWithFee.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. A {fee} fee was charged.'**
  String cancelledWithFee(String fee);

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get bookingCancelled;

  /// No description provided for @reportProblemBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what went wrong. Fixit staff review every report.'**
  String get reportProblemBody;

  /// No description provided for @reportHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The pro asked for more than the estimate'**
  String get reportHint;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. We will be in touch.'**
  String get reportSent;

  /// No description provided for @timeline.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get timeline;

  /// No description provided for @rescheduledOn.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled on {date}'**
  String rescheduledOn(String date);

  /// No description provided for @problemPhoto.
  ///
  /// In en, this message translates to:
  /// **'Problem photo'**
  String get problemPhoto;

  /// No description provided for @emergencyBody.
  ///
  /// In en, this message translates to:
  /// **'If you feel unsafe, call the police first. Then tell Fixit.'**
  String get emergencyBody;

  /// No description provided for @callPolice.
  ///
  /// In en, this message translates to:
  /// **'Call Police (100)'**
  String get callPolice;

  /// No description provided for @callFixitSupport.
  ///
  /// In en, this message translates to:
  /// **'Call Fixit support'**
  String get callFixitSupport;

  /// No description provided for @rescheduledTo.
  ///
  /// In en, this message translates to:
  /// **'Moved to {when}'**
  String rescheduledTo(String when);

  /// No description provided for @yourHome.
  ///
  /// In en, this message translates to:
  /// **'Your home'**
  String get yourHome;

  /// No description provided for @mapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Map unavailable for this address'**
  String get mapUnavailable;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String etaMinutes(String minutes);

  /// No description provided for @trackingStopped.
  ///
  /// In en, this message translates to:
  /// **'Tracking has stopped: the professional is no longer travelling.'**
  String get trackingStopped;

  /// No description provided for @waitingForLocation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the professional\'s location…'**
  String get waitingForLocation;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String lastUpdated(String time);

  /// No description provided for @chatSafety.
  ///
  /// In en, this message translates to:
  /// **'Keep conversations on Fixit for your protection.'**
  String get chatSafety;

  /// No description provided for @chatNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Chat opens once a professional is assigned.'**
  String get chatNotOpen;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say namaste!'**
  String get noMessages;

  /// No description provided for @chatReadOnly.
  ///
  /// In en, this message translates to:
  /// **'This booking is closed, so the chat is read-only.'**
  String get chatReadOnly;

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get sendPhoto;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get typeMessage;

  /// No description provided for @chatPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo in chat'**
  String get chatPhoto;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @reviewThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! You earned {points} points.'**
  String reviewThanks(String points);

  /// No description provided for @howWasJob.
  ///
  /// In en, this message translates to:
  /// **'How was the job with {name}?'**
  String howWasJob(String name);

  /// No description provided for @starsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starsLabel(int count);

  /// No description provided for @reviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tell others about the work (optional)'**
  String get reviewHint;

  /// No description provided for @reviewPointsNote.
  ///
  /// In en, this message translates to:
  /// **'Verified reviews earn reward points.'**
  String get reviewPointsNote;

  /// No description provided for @submitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit review'**
  String get submitReview;

  /// No description provided for @claimSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get claimSubmitted;

  /// No description provided for @claimAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get claimAccepted;

  /// No description provided for @claimRevisitScheduled.
  ///
  /// In en, this message translates to:
  /// **'Revisit scheduled'**
  String get claimRevisitScheduled;

  /// No description provided for @claimResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get claimResolved;

  /// No description provided for @claimRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get claimRejected;

  /// No description provided for @claimEscalated.
  ///
  /// In en, this message translates to:
  /// **'With Fixit staff'**
  String get claimEscalated;

  /// No description provided for @serviceRecords.
  ///
  /// In en, this message translates to:
  /// **'Service records'**
  String get serviceRecords;

  /// No description provided for @serviceRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'Every job, invoice and warranty'**
  String get serviceRecordsBody;

  /// No description provided for @noRecords.
  ///
  /// In en, this message translates to:
  /// **'No service records yet'**
  String get noRecords;

  /// No description provided for @noRecordsBody.
  ///
  /// In en, this message translates to:
  /// **'Records appear here after each completed job.'**
  String get noRecordsBody;

  /// No description provided for @claimLabel.
  ///
  /// In en, this message translates to:
  /// **'Claim: {status}'**
  String claimLabel(String status);

  /// No description provided for @recordNotFound.
  ///
  /// In en, this message translates to:
  /// **'Record not found'**
  String get recordNotFound;

  /// No description provided for @downloadInvoice.
  ///
  /// In en, this message translates to:
  /// **'Download PDF invoice'**
  String get downloadInvoice;

  /// No description provided for @warrantyUntil.
  ///
  /// In en, this message translates to:
  /// **'{days}-day warranty, valid until {date}'**
  String warrantyUntil(int days, String date);

  /// No description provided for @warrantyByFixit.
  ///
  /// In en, this message translates to:
  /// **'Warranty provided by Fixit'**
  String get warrantyByFixit;

  /// No description provided for @claimWarranty.
  ///
  /// In en, this message translates to:
  /// **'Claim warranty'**
  String get claimWarranty;

  /// No description provided for @scopeOfWork.
  ///
  /// In en, this message translates to:
  /// **'Scope of work'**
  String get scopeOfWork;

  /// No description provided for @proNotes.
  ///
  /// In en, this message translates to:
  /// **'Professional\'s notes'**
  String get proNotes;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @labour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get labour;

  /// No description provided for @visitCharge.
  ///
  /// In en, this message translates to:
  /// **'Visit charge'**
  String get visitCharge;

  /// No description provided for @parts.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get parts;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice no.'**
  String get invoiceNo;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @beforeAfter.
  ///
  /// In en, this message translates to:
  /// **'Before and after'**
  String get beforeAfter;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @bookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book this service again'**
  String get bookAgain;

  /// No description provided for @warrantyClaim.
  ///
  /// In en, this message translates to:
  /// **'Warranty claim'**
  String get warrantyClaim;

  /// No description provided for @preferredRevisit.
  ///
  /// In en, this message translates to:
  /// **'Preferred revisit: {when}'**
  String preferredRevisit(String when);

  /// No description provided for @claimRespondBy.
  ///
  /// In en, this message translates to:
  /// **'The professional answers by {when}, or Fixit staff take over.'**
  String claimRespondBy(String when);

  /// No description provided for @claimEscalatedBody.
  ///
  /// In en, this message translates to:
  /// **'Fixit staff are handling this claim.'**
  String get claimEscalatedBody;

  /// No description provided for @claimRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}. You can contact support.'**
  String claimRejectedBody(String reason);

  /// No description provided for @claimSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Claim sent'**
  String get claimSentTitle;

  /// No description provided for @claimSentFixit.
  ///
  /// In en, this message translates to:
  /// **'Fixit will schedule a free revisit.'**
  String get claimSentFixit;

  /// No description provided for @claimSentBody.
  ///
  /// In en, this message translates to:
  /// **'{name} has 24 hours to respond. If not, Fixit staff take over.'**
  String claimSentBody(String name);

  /// No description provided for @claimIntro.
  ///
  /// In en, this message translates to:
  /// **'Your warranty is active until {date}. Revisits for the same work are free.'**
  String claimIntro(String date);

  /// No description provided for @whatsWrongNow.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong now?'**
  String get whatsWrongNow;

  /// No description provided for @claimHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. The joint started leaking again'**
  String get claimHint;

  /// No description provided for @pickRevisit.
  ///
  /// In en, this message translates to:
  /// **'Preferred revisit time'**
  String get pickRevisit;

  /// No description provided for @pickRevisitBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. The professional confirms the final time.'**
  String get pickRevisitBody;

  /// No description provided for @claimHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'The same professional is asked first. If they do not respond within 24 hours, the claim goes to Fixit staff.'**
  String get claimHowItWorks;

  /// No description provided for @submitClaim.
  ///
  /// In en, this message translates to:
  /// **'Submit claim'**
  String get submitClaim;

  /// No description provided for @suggestedMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Suggested maintenance'**
  String get suggestedMaintenance;

  /// No description provided for @lastDoneMonths.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =0{Last done this month} =1{Last done 1 month ago} other{Last done {months} months ago}}'**
  String lastDoneMonths(int months);

  /// No description provided for @spendPerYear.
  ///
  /// In en, this message translates to:
  /// **'Spent per year'**
  String get spendPerYear;

  /// No description provided for @jobsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job} other{{count} jobs}}'**
  String jobsCount(int count);

  /// No description provided for @jobsPerCategory.
  ///
  /// In en, this message translates to:
  /// **'Jobs per category'**
  String get jobsPerCategory;

  /// No description provided for @tierBronze.
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get tierBronze;

  /// No description provided for @tierSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get tierSilver;

  /// No description provided for @tierGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get tierGold;

  /// No description provided for @ledgerBooking.
  ///
  /// In en, this message translates to:
  /// **'Completed booking'**
  String get ledgerBooking;

  /// No description provided for @ledgerReview.
  ///
  /// In en, this message translates to:
  /// **'Verified review'**
  String get ledgerReview;

  /// No description provided for @ledgerReferral.
  ///
  /// In en, this message translates to:
  /// **'Referral bonus'**
  String get ledgerReferral;

  /// No description provided for @ledgerWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome bonus'**
  String get ledgerWelcome;

  /// No description provided for @ledgerVoucher.
  ///
  /// In en, this message translates to:
  /// **'Voucher redeemed'**
  String get ledgerVoucher;

  /// No description provided for @ledgerStore.
  ///
  /// In en, this message translates to:
  /// **'Store purchase'**
  String get ledgerStore;

  /// No description provided for @ledgerStoreRedeem.
  ///
  /// In en, this message translates to:
  /// **'Used at store checkout'**
  String get ledgerStoreRedeem;

  /// No description provided for @ledgerStoreRefund.
  ///
  /// In en, this message translates to:
  /// **'Returned from cancelled order'**
  String get ledgerStoreRefund;

  /// No description provided for @redeemQ.
  ///
  /// In en, this message translates to:
  /// **'Redeem this reward?'**
  String get redeemQ;

  /// No description provided for @redeemBody.
  ///
  /// In en, this message translates to:
  /// **'{title} for {points} points.'**
  String redeemBody(String title, String points);

  /// No description provided for @redeemed.
  ///
  /// In en, this message translates to:
  /// **'Voucher {code} added to your account'**
  String redeemed(String code);

  /// No description provided for @fixitRewards.
  ///
  /// In en, this message translates to:
  /// **'Fixit Rewards'**
  String get fixitRewards;

  /// No description provided for @fixitRewardsBody.
  ///
  /// In en, this message translates to:
  /// **'Household savings club'**
  String get fixitRewardsBody;

  /// No description provided for @earnMorePoints.
  ///
  /// In en, this message translates to:
  /// **'Earn more points'**
  String get earnMorePoints;

  /// No description provided for @earnBooking.
  ///
  /// In en, this message translates to:
  /// **'Book a home service'**
  String get earnBooking;

  /// No description provided for @earnBookingBody.
  ///
  /// In en, this message translates to:
  /// **'On every completed job'**
  String get earnBookingBody;

  /// No description provided for @ptsPer100.
  ///
  /// In en, this message translates to:
  /// **'+{points} / रु 100'**
  String ptsPer100(String points);

  /// No description provided for @earnStore.
  ///
  /// In en, this message translates to:
  /// **'Shop repair essentials'**
  String get earnStore;

  /// No description provided for @earnStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Added when your order is delivered'**
  String get earnStoreBody;

  /// No description provided for @earnReview.
  ///
  /// In en, this message translates to:
  /// **'Leave a verified review'**
  String get earnReview;

  /// No description provided for @earnReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Rate a completed job'**
  String get earnReviewBody;

  /// No description provided for @earnReferral.
  ///
  /// In en, this message translates to:
  /// **'Invite a friend'**
  String get earnReferral;

  /// No description provided for @earnReferralBody.
  ///
  /// In en, this message translates to:
  /// **'When they complete their first booking'**
  String get earnReferralBody;

  /// No description provided for @yourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code: {code} (tap to share)'**
  String yourCode(String code);

  /// No description provided for @referralShare.
  ///
  /// In en, this message translates to:
  /// **'Join me on Fixit for verified home services in the valley. Use my code {code}.'**
  String referralShare(String code);

  /// No description provided for @myVouchers.
  ///
  /// In en, this message translates to:
  /// **'My vouchers'**
  String get myVouchers;

  /// No description provided for @useInStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get useInStore;

  /// No description provided for @useOnBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking'**
  String get useOnBooking;

  /// No description provided for @expiresOn.
  ///
  /// In en, this message translates to:
  /// **'expires {date}'**
  String expiresOn(String date);

  /// No description provided for @availableRewards.
  ///
  /// In en, this message translates to:
  /// **'Available rewards'**
  String get availableRewards;

  /// No description provided for @pointsHistory.
  ///
  /// In en, this message translates to:
  /// **'Points history'**
  String get pointsHistory;

  /// No description provided for @noPointsYet.
  ///
  /// In en, this message translates to:
  /// **'No points yet. Complete a booking to start earning.'**
  String get noPointsYet;

  /// No description provided for @currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance'**
  String get currentBalance;

  /// No description provided for @tierMember.
  ///
  /// In en, this message translates to:
  /// **'{tier} member'**
  String tierMember(String tier);

  /// No description provided for @topTier.
  ///
  /// In en, this message translates to:
  /// **'You are at the top tier'**
  String get topTier;

  /// No description provided for @progressTo.
  ///
  /// In en, this message translates to:
  /// **'Progress to {tier}'**
  String progressTo(String tier);

  /// No description provided for @pointsToGo.
  ///
  /// In en, this message translates to:
  /// **'{points} to go'**
  String pointsToGo(String points);

  /// No description provided for @pointValue.
  ///
  /// In en, this message translates to:
  /// **'1 point = रु 1 off. Tiers follow lifetime points earned.'**
  String get pointValue;

  /// No description provided for @lockedFor.
  ///
  /// In en, this message translates to:
  /// **'{tier} members'**
  String lockedFor(String tier);

  /// No description provided for @storeVoucher.
  ///
  /// In en, this message translates to:
  /// **'Store voucher'**
  String get storeVoucher;

  /// No description provided for @serviceVoucher.
  ///
  /// In en, this message translates to:
  /// **'Service voucher'**
  String get serviceVoucher;

  /// No description provided for @lockedShort.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockedShort;

  /// No description provided for @needMorePoints.
  ///
  /// In en, this message translates to:
  /// **'Need {points} more'**
  String needMorePoints(String points);

  /// No description provided for @chooseAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose an address'**
  String get chooseAddress;

  /// No description provided for @manageAddresses.
  ///
  /// In en, this message translates to:
  /// **'Manage addresses'**
  String get manageAddresses;

  /// No description provided for @rewardsStrip.
  ///
  /// In en, this message translates to:
  /// **'Earn on services and shop items'**
  String get rewardsStrip;

  /// No description provided for @warrantyEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String warrantyEndsOn(String date);

  /// No description provided for @repairEssentials.
  ///
  /// In en, this message translates to:
  /// **'Home repair essentials'**
  String get repairEssentials;

  /// No description provided for @repairEssentialsBody.
  ///
  /// In en, this message translates to:
  /// **'Genuine spares and DIY kits'**
  String get repairEssentialsBody;

  /// No description provided for @shopAll.
  ///
  /// In en, this message translates to:
  /// **'Shop all'**
  String get shopAll;

  /// No description provided for @specialOffer.
  ///
  /// In en, this message translates to:
  /// **'Special offer'**
  String get specialOffer;

  /// No description provided for @offerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your home, fixed easily'**
  String get offerTitle;

  /// No description provided for @offerBody.
  ///
  /// In en, this message translates to:
  /// **'Book verified professionals with a warranty on every job.'**
  String get offerBody;

  /// No description provided for @offerPromo.
  ///
  /// In en, this message translates to:
  /// **'Use code {code} for {amount} off repair essentials.'**
  String offerPromo(String code, String amount);

  /// No description provided for @activeBooking.
  ///
  /// In en, this message translates to:
  /// **'Active booking'**
  String get activeBooking;

  /// No description provided for @nextBooking.
  ///
  /// In en, this message translates to:
  /// **'Next booking'**
  String get nextBooking;

  /// No description provided for @popularServices.
  ///
  /// In en, this message translates to:
  /// **'Popular services'**
  String get popularServices;

  /// No description provided for @popularServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Most booked near you'**
  String get popularServicesBody;

  /// No description provided for @fromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String fromPrice(String price);

  /// No description provided for @trySearching.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get trySearching;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{query}\"'**
  String noResults(String query);

  /// No description provided for @servicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesTitle;

  /// No description provided for @productsTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsTitle;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @verifiedAccount.
  ///
  /// In en, this message translates to:
  /// **'Verified account'**
  String get verifiedAccount;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @viewPerks.
  ///
  /// In en, this message translates to:
  /// **'View perks'**
  String get viewPerks;

  /// No description provided for @activeCoverage.
  ///
  /// In en, this message translates to:
  /// **'Active warranty coverage'**
  String get activeCoverage;

  /// No description provided for @coverageLine.
  ///
  /// In en, this message translates to:
  /// **'{covered, plural, =1{1 job covered} other{{covered} jobs covered}} · {claims, plural, =0{no open claims} =1{1 open claim} other{{claims} open claims}}'**
  String coverageLine(int covered, int claims);

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInfo;

  /// No description provided for @personalInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Name and phone'**
  String get personalInfoBody;

  /// No description provided for @savedAddresses.
  ///
  /// In en, this message translates to:
  /// **'Saved addresses'**
  String get savedAddresses;

  /// No description provided for @paymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get paymentMethods;

  /// No description provided for @paymentMethodsBody.
  ///
  /// In en, this message translates to:
  /// **'Your default way to pay'**
  String get paymentMethodsBody;

  /// No description provided for @preferredIs.
  ///
  /// In en, this message translates to:
  /// **'Default: {method}'**
  String preferredIs(String method);

  /// No description provided for @inTransit.
  ///
  /// In en, this message translates to:
  /// **'{count} open'**
  String inTransit(int count);

  /// No description provided for @invoicesWarranties.
  ///
  /// In en, this message translates to:
  /// **'Invoices & service warranties'**
  String get invoicesWarranties;

  /// No description provided for @invoicesWarrantiesBody.
  ///
  /// In en, this message translates to:
  /// **'Download invoices, claim warranties'**
  String get invoicesWarrantiesBody;

  /// No description provided for @rewardsVouchers.
  ///
  /// In en, this message translates to:
  /// **'Fixit Rewards & vouchers'**
  String get rewardsVouchers;

  /// No description provided for @vouchersAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No vouchers yet} =1{1 voucher available} other{{count} vouchers available}}'**
  String vouchersAvailable(int count);

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help, support & FAQs'**
  String get helpSupport;

  /// No description provided for @helpSupportBody.
  ///
  /// In en, this message translates to:
  /// **'Call us, email us, emergency help'**
  String get helpSupportBody;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings & notifications'**
  String get appSettings;

  /// No description provided for @appSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Language, dark mode, text size, alerts'**
  String get appSettingsBody;

  /// No description provided for @signOutQ.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get signOutQ;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You can sign in again any time with your email.'**
  String get signOutBody;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Fixit app v{version}'**
  String appVersion(String version);

  /// No description provided for @privacyShort.
  ///
  /// In en, this message translates to:
  /// **'Data handled under Nepal\'s Privacy Act 2018'**
  String get privacyShort;

  /// No description provided for @emailChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Your email is your sign-in and can\'t be changed here.'**
  String get emailChangeNote;

  /// No description provided for @noAddresses.
  ///
  /// In en, this message translates to:
  /// **'No saved addresses'**
  String get noAddresses;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @deleteAddressQ.
  ///
  /// In en, this message translates to:
  /// **'Delete this address?'**
  String get deleteAddressQ;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit address'**
  String get editAddress;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get addressLabel;

  /// No description provided for @addressLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Home, Office, Parents\' house…'**
  String get addressLabelHint;

  /// No description provided for @cashBody.
  ///
  /// In en, this message translates to:
  /// **'Pay the professional or courier in cash'**
  String get cashBody;

  /// No description provided for @walletDemoBody.
  ///
  /// In en, this message translates to:
  /// **'Demo wallet: payments are simulated'**
  String get walletDemoBody;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textNormal;

  /// No description provided for @textLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textLarge;

  /// No description provided for @textLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textLarger;

  /// No description provided for @notificationPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationPrefs;

  /// No description provided for @notifBookings.
  ///
  /// In en, this message translates to:
  /// **'Booking updates'**
  String get notifBookings;

  /// No description provided for @notifBookingsBody.
  ///
  /// In en, this message translates to:
  /// **'Always on, so you never miss your professional'**
  String get notifBookingsBody;

  /// No description provided for @notifWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty reminders'**
  String get notifWarranty;

  /// No description provided for @notifPromotions.
  ///
  /// In en, this message translates to:
  /// **'Offers and promotions'**
  String get notifPromotions;

  /// No description provided for @termsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Terms & privacy'**
  String get termsPrivacy;

  /// No description provided for @deleteAccountQ.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountQ;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, phone and addresses are removed. Invoices are kept without your details, as the law requires. This cannot be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @callUs.
  ///
  /// In en, this message translates to:
  /// **'Call us'**
  String get callUs;

  /// No description provided for @emailUs.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get emailUs;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTermsTitle;

  /// No description provided for @legalTermsBody.
  ///
  /// In en, this message translates to:
  /// **'Fixit connects you with independent and Fixit Team professionals. Prices shown before booking are estimates; the invoice shows the final amount. Cancelling is free until a professional accepts, after which the cancellation fee shown at booking applies.'**
  String get legalTermsBody;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Your data is handled under Nepal\'s Privacy Act, 2075 (2018). We collect only what a booking needs: your name, phone, address and job details. Your exact address is shown to a professional only after they accept.'**
  String get legalPrivacyBody;

  /// No description provided for @legalDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Location and photos'**
  String get legalDataTitle;

  /// No description provided for @legalDataBody.
  ///
  /// In en, this message translates to:
  /// **'A professional\'s location is shared only while they are on the way to you and is deleted afterwards. Photos you add are private to you, the professional and Fixit staff.'**
  String get legalDataBody;

  /// No description provided for @legalWarrantyTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get legalWarrantyTitle;

  /// No description provided for @legalWarrantyBody.
  ///
  /// In en, this message translates to:
  /// **'Each job carries the warranty shown on its service record. Claims are answered by the professional within 24 hours, or handled by Fixit. For Fixit Team jobs, Fixit is the warranty provider.'**
  String get legalWarrantyBody;

  /// No description provided for @fixitPro.
  ///
  /// In en, this message translates to:
  /// **'Fixit Pro'**
  String get fixitPro;

  /// No description provided for @proTag.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get proTag;

  /// No description provided for @teamTag.
  ///
  /// In en, this message translates to:
  /// **'TEAM'**
  String get teamTag;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get navAssigned;

  /// No description provided for @navEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navWorkLog.
  ///
  /// In en, this message translates to:
  /// **'Work log'**
  String get navWorkLog;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @job.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get job;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @commission.
  ///
  /// In en, this message translates to:
  /// **'Fixit commission'**
  String get commission;

  /// No description provided for @payout.
  ///
  /// In en, this message translates to:
  /// **'Payout'**
  String get payout;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// No description provided for @freeRevisit.
  ///
  /// In en, this message translates to:
  /// **'Free revisit'**
  String get freeRevisit;

  /// No description provided for @salaried.
  ///
  /// In en, this message translates to:
  /// **'Salaried'**
  String get salaried;

  /// No description provided for @salariedBody.
  ///
  /// In en, this message translates to:
  /// **'You are a Fixit Team member: this job is part of your salary, not paid per job.'**
  String get salariedBody;

  /// No description provided for @reasonTooFar.
  ///
  /// In en, this message translates to:
  /// **'Too far'**
  String get reasonTooFar;

  /// No description provided for @reasonBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy at that time'**
  String get reasonBusy;

  /// No description provided for @reasonNotMySkill.
  ///
  /// In en, this message translates to:
  /// **'Not my skill'**
  String get reasonNotMySkill;

  /// No description provided for @customerJobs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 job with Fixit} other{{count} jobs with Fixit}}'**
  String customerJobs(int count);

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @urgentTag.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgentTag;

  /// No description provided for @warrantyRevisitTag.
  ///
  /// In en, this message translates to:
  /// **'Warranty revisit'**
  String get warrantyRevisitTag;

  /// No description provided for @proStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get proStatusScheduled;

  /// No description provided for @handedBack.
  ///
  /// In en, this message translates to:
  /// **'Handed back'**
  String get handedBack;

  /// No description provided for @cancelledByCustomer.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by customer'**
  String get cancelledByCustomer;

  /// No description provided for @startTravel.
  ///
  /// In en, this message translates to:
  /// **'Start travel · On my way'**
  String get startTravel;

  /// No description provided for @markArrived.
  ///
  /// In en, this message translates to:
  /// **'I\'ve arrived'**
  String get markArrived;

  /// No description provided for @startWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startWork;

  /// No description provided for @completeJob.
  ///
  /// In en, this message translates to:
  /// **'Complete job'**
  String get completeJob;

  /// No description provided for @nextJob.
  ///
  /// In en, this message translates to:
  /// **'Next job'**
  String get nextJob;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @todaySchedule.
  ///
  /// In en, this message translates to:
  /// **'Today\'s schedule'**
  String get todaySchedule;

  /// No description provided for @noJobsToday.
  ///
  /// In en, this message translates to:
  /// **'No jobs today. Stay online to get requests.'**
  String get noJobsToday;

  /// No description provided for @adminNote.
  ///
  /// In en, this message translates to:
  /// **'Note from Fixit: {note}'**
  String adminNote(String note);

  /// No description provided for @startVerification.
  ///
  /// In en, this message translates to:
  /// **'Get verified'**
  String get startVerification;

  /// No description provided for @updateAndResubmit.
  ///
  /// In en, this message translates to:
  /// **'Update and resubmit'**
  String get updateAndResubmit;

  /// No description provided for @pendingMeanwhile.
  ///
  /// In en, this message translates to:
  /// **'Meanwhile, set your weekly availability so you are ready on day one.'**
  String get pendingMeanwhile;

  /// No description provided for @verifyDraftShort.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get verifyDraftShort;

  /// No description provided for @verifyPendingShort.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get verifyPendingShort;

  /// No description provided for @verifyApprovedShort.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get verifyApprovedShort;

  /// No description provided for @verifyNeedsInfoShort.
  ///
  /// In en, this message translates to:
  /// **'Needs info'**
  String get verifyNeedsInfoShort;

  /// No description provided for @verifyRejectedShort.
  ///
  /// In en, this message translates to:
  /// **'Not approved'**
  String get verifyRejectedShort;

  /// No description provided for @youAreOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re online'**
  String get youAreOnline;

  /// No description provided for @youAreOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get youAreOffline;

  /// No description provided for @onlineBody.
  ///
  /// In en, this message translates to:
  /// **'Customers can send you requests'**
  String get onlineBody;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on to receive new requests'**
  String get offlineBody;

  /// No description provided for @todaysJobs.
  ///
  /// In en, this message translates to:
  /// **'Today\'s jobs'**
  String get todaysJobs;

  /// No description provided for @jobsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Jobs this month'**
  String get jobsThisMonth;

  /// No description provided for @newRequests.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get newRequests;

  /// No description provided for @hoursThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Hours this month'**
  String get hoursThisMonth;

  /// No description provided for @thisWeekNet.
  ///
  /// In en, this message translates to:
  /// **'This week (net)'**
  String get thisWeekNet;

  /// No description provided for @ratingCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Rating · 1 review} other{Rating · {count} reviews}}'**
  String ratingCountLabel(int count);

  /// No description provided for @acceptanceRate.
  ///
  /// In en, this message translates to:
  /// **'Acceptance rate'**
  String get acceptanceRate;

  /// No description provided for @openClaims.
  ///
  /// In en, this message translates to:
  /// **'Open claims'**
  String get openClaims;

  /// No description provided for @myShifts.
  ///
  /// In en, this message translates to:
  /// **'My shifts'**
  String get myShifts;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get availability;

  /// No description provided for @warrantyClaimsShort.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get warrantyClaimsShort;

  /// No description provided for @myProProfile.
  ///
  /// In en, this message translates to:
  /// **'Pro profile'**
  String get myProProfile;

  /// No description provided for @myProProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Trades, areas, bio and warranty policy'**
  String get myProProfileBody;

  /// No description provided for @tabNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tabNew;

  /// No description provided for @tabAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get tabAccepted;

  /// No description provided for @tabRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tabRejected;

  /// No description provided for @tabAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get tabAssigned;

  /// No description provided for @customerRequests.
  ///
  /// In en, this message translates to:
  /// **'Customer requests'**
  String get customerRequests;

  /// No description provided for @customerRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Jobs near you, matched to your skills and hours'**
  String get customerRequestsBody;

  /// No description provided for @assignedJobs.
  ///
  /// In en, this message translates to:
  /// **'Assigned jobs'**
  String get assignedJobs;

  /// No description provided for @assignedJobsBody.
  ///
  /// In en, this message translates to:
  /// **'Jobs Fixit dispatch has assigned to you'**
  String get assignedJobsBody;

  /// No description provided for @notApprovedYet.
  ///
  /// In en, this message translates to:
  /// **'Get verified to receive jobs'**
  String get notApprovedYet;

  /// No description provided for @notApprovedYetBody.
  ///
  /// In en, this message translates to:
  /// **'Customers only see professionals Fixit has verified.'**
  String get notApprovedYetBody;

  /// No description provided for @offlineNoRequests.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineNoRequests;

  /// No description provided for @noNewRequests.
  ///
  /// In en, this message translates to:
  /// **'No new requests right now'**
  String get noNewRequests;

  /// No description provided for @noNewRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'New requests appear here instantly. Keep your availability up to date.'**
  String get noNewRequestsBody;

  /// No description provided for @noAcceptedJobs.
  ///
  /// In en, this message translates to:
  /// **'No accepted jobs'**
  String get noAcceptedJobs;

  /// No description provided for @noRejected.
  ///
  /// In en, this message translates to:
  /// **'Nothing rejected in the last 30 days'**
  String get noRejected;

  /// No description provided for @noCompletedJobs.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs yet'**
  String get noCompletedJobs;

  /// No description provided for @expiredTag.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredTag;

  /// No description provided for @rejectedBecause.
  ///
  /// In en, this message translates to:
  /// **'Rejected · {reason}'**
  String rejectedBecause(String reason);

  /// No description provided for @syncedWithSchedule.
  ///
  /// In en, this message translates to:
  /// **'Accepted jobs are added to your schedule automatically.'**
  String get syncedWithSchedule;

  /// No description provided for @expiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {time}'**
  String expiresIn(String time);

  /// No description provided for @callCustomer.
  ///
  /// In en, this message translates to:
  /// **'Call customer'**
  String get callCustomer;

  /// No description provided for @whyReject.
  ///
  /// In en, this message translates to:
  /// **'Why are you rejecting?'**
  String get whyReject;

  /// No description provided for @whyRejectBody.
  ///
  /// In en, this message translates to:
  /// **'The request goes to the next professional straight away.'**
  String get whyRejectBody;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request passed on'**
  String get requestRejected;

  /// No description provided for @confirmAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking acceptance'**
  String get confirmAcceptance;

  /// No description provided for @confirmAcceptanceBody.
  ///
  /// In en, this message translates to:
  /// **'Review the terms and lock this slot in your schedule.'**
  String get confirmAcceptanceBody;

  /// No description provided for @scheduleVerified.
  ///
  /// In en, this message translates to:
  /// **'Schedule verified: no overlapping jobs between {start} and {end}.'**
  String scheduleVerified(String start, String end);

  /// No description provided for @scheduleClash.
  ///
  /// In en, this message translates to:
  /// **'You already have {ref} at this time. Reject this request or reschedule that job.'**
  String scheduleClash(String ref);

  /// No description provided for @serviceRequest.
  ///
  /// In en, this message translates to:
  /// **'Service request'**
  String get serviceRequest;

  /// No description provided for @scheduledAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get scheduledAppointment;

  /// No description provided for @serviceLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get serviceLocation;

  /// No description provided for @pricingSummary.
  ///
  /// In en, this message translates to:
  /// **'Pricing summary'**
  String get pricingSummary;

  /// No description provided for @customerEstimate.
  ///
  /// In en, this message translates to:
  /// **'Customer estimate'**
  String get customerEstimate;

  /// No description provided for @fixitCommission.
  ///
  /// In en, this message translates to:
  /// **'Fixit commission ({pct}%)'**
  String fixitCommission(int pct);

  /// No description provided for @yourPayout.
  ///
  /// In en, this message translates to:
  /// **'Your payout'**
  String get yourPayout;

  /// No description provided for @payoutNote.
  ///
  /// In en, this message translates to:
  /// **'Final amount follows your invoice: labour, visit and parts.'**
  String get payoutNote;

  /// No description provided for @paymentTerms.
  ///
  /// In en, this message translates to:
  /// **'Payment terms'**
  String get paymentTerms;

  /// No description provided for @customerPays.
  ///
  /// In en, this message translates to:
  /// **'Customer pays'**
  String get customerPays;

  /// No description provided for @depositRequired.
  ///
  /// In en, this message translates to:
  /// **'Deposit from you'**
  String get depositRequired;

  /// No description provided for @noneRequired.
  ///
  /// In en, this message translates to:
  /// **'None (रु 0)'**
  String get noneRequired;

  /// No description provided for @commitArrive.
  ///
  /// In en, this message translates to:
  /// **'I will arrive within the time window, or tell the customer at least 30 minutes before.'**
  String get commitArrive;

  /// No description provided for @confirmAccept.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmAccept;

  /// No description provided for @stepAcceptedPro.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get stepAcceptedPro;

  /// No description provided for @stepAcceptedProBody.
  ///
  /// In en, this message translates to:
  /// **'The customer has been told and can chat with you.'**
  String get stepAcceptedProBody;

  /// No description provided for @stepTravel.
  ///
  /// In en, this message translates to:
  /// **'On the day: start travel'**
  String get stepTravel;

  /// No description provided for @stepTravelBody.
  ///
  /// In en, this message translates to:
  /// **'Your live location is shared only while you travel.'**
  String get stepTravelBody;

  /// No description provided for @stepRepair.
  ///
  /// In en, this message translates to:
  /// **'Arrive and do the work'**
  String get stepRepair;

  /// No description provided for @stepRepairBody.
  ///
  /// In en, this message translates to:
  /// **'Take a before photo, then fix the problem.'**
  String get stepRepairBody;

  /// No description provided for @stepRecord.
  ///
  /// In en, this message translates to:
  /// **'Complete the record'**
  String get stepRecord;

  /// No description provided for @stepRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Scope, parts, charges and an after photo create the invoice and warranty.'**
  String get stepRecordBody;

  /// No description provided for @appointmentConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Appointment confirmed!'**
  String get appointmentConfirmed;

  /// No description provided for @addedToSchedule.
  ///
  /// In en, this message translates to:
  /// **'Added to your schedule: {when}'**
  String addedToSchedule(String when);

  /// No description provided for @viewJob.
  ///
  /// In en, this message translates to:
  /// **'View job'**
  String get viewJob;

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboard;

  /// No description provided for @mySchedule.
  ///
  /// In en, this message translates to:
  /// **'My schedule'**
  String get mySchedule;

  /// No description provided for @myScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Upcoming jobs by day, then your history'**
  String get myScheduleBody;

  /// No description provided for @noUpcomingJobs.
  ///
  /// In en, this message translates to:
  /// **'No upcoming jobs'**
  String get noUpcomingJobs;

  /// No description provided for @noUpcomingJobsBody.
  ///
  /// In en, this message translates to:
  /// **'Accepted requests appear here.'**
  String get noUpcomingJobsBody;

  /// No description provided for @jobHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get jobHistory;

  /// No description provided for @locationSharingOn.
  ///
  /// In en, this message translates to:
  /// **'On your way. Your location is shared with the customer.'**
  String get locationSharingOn;

  /// No description provided for @flagProblem.
  ///
  /// In en, this message translates to:
  /// **'Flag a problem'**
  String get flagProblem;

  /// No description provided for @flagProblemBody.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make it? The job goes back to Fixit dispatch for someone else.'**
  String get flagProblemBody;

  /// No description provided for @cancelJob.
  ///
  /// In en, this message translates to:
  /// **'Cancel this job'**
  String get cancelJob;

  /// No description provided for @cancelJobBody.
  ///
  /// In en, this message translates to:
  /// **'Fixit Team will take over so the customer is still served. Frequent cancellations lower your ranking.'**
  String get cancelJobBody;

  /// No description provided for @handBackHint.
  ///
  /// In en, this message translates to:
  /// **'Reason (e.g. bike broke down)'**
  String get handBackHint;

  /// No description provided for @keepJob.
  ///
  /// In en, this message translates to:
  /// **'Keep job'**
  String get keepJob;

  /// No description provided for @sendToDispatch.
  ///
  /// In en, this message translates to:
  /// **'Send to dispatch'**
  String get sendToDispatch;

  /// No description provided for @handedBackDone.
  ///
  /// In en, this message translates to:
  /// **'Job handed back to Fixit'**
  String get handedBackDone;

  /// No description provided for @jobNotFound.
  ///
  /// In en, this message translates to:
  /// **'Job not found'**
  String get jobNotFound;

  /// No description provided for @issueDescription.
  ///
  /// In en, this message translates to:
  /// **'Issue description'**
  String get issueDescription;

  /// No description provided for @customerReview.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s review'**
  String get customerReview;

  /// No description provided for @rateCustomer.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateCustomer(String name);

  /// No description provided for @rateCustomerBody.
  ///
  /// In en, this message translates to:
  /// **'Only Fixit staff see customer ratings.'**
  String get rateCustomerBody;

  /// No description provided for @optionalNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get optionalNote;

  /// No description provided for @thanksForRating.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the rating'**
  String get thanksForRating;

  /// No description provided for @sharingLocation.
  ///
  /// In en, this message translates to:
  /// **'Sharing your location with the customer every 10 seconds.'**
  String get sharingLocation;

  /// No description provided for @landmarkIs.
  ///
  /// In en, this message translates to:
  /// **'Landmark: {landmark}'**
  String landmarkIs(String landmark);

  /// No description provided for @exactAddressAfterAccept.
  ///
  /// In en, this message translates to:
  /// **'Exact address and phone appear once you accept.'**
  String get exactAddressAfterAccept;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @costPayout.
  ///
  /// In en, this message translates to:
  /// **'Cost & payout'**
  String get costPayout;

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoice total'**
  String get invoiceTotal;

  /// No description provided for @yourEarning.
  ///
  /// In en, this message translates to:
  /// **'Your earning'**
  String get yourEarning;

  /// No description provided for @warrantyRevisitBody.
  ///
  /// In en, this message translates to:
  /// **'Warranty revisit: free for the customer. Fix the original problem and complete the record.'**
  String get warrantyRevisitBody;

  /// No description provided for @needAfterPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add at least one \"after\" photo'**
  String get needAfterPhoto;

  /// No description provided for @describeWorkDone.
  ///
  /// In en, this message translates to:
  /// **'Pick the work done or describe it'**
  String get describeWorkDone;

  /// No description provided for @jobCompleted.
  ///
  /// In en, this message translates to:
  /// **'Job completed'**
  String get jobCompleted;

  /// No description provided for @jobCompletedBody.
  ///
  /// In en, this message translates to:
  /// **'Invoice {invoice} for {total} is in the customer\'s records, with the warranty.'**
  String jobCompletedBody(String invoice, String total);

  /// No description provided for @workDoneHint.
  ///
  /// In en, this message translates to:
  /// **'What did you do? (e.g. replaced cartridge, tested for leaks)'**
  String get workDoneHint;

  /// No description provided for @partsUsed.
  ///
  /// In en, this message translates to:
  /// **'Parts used'**
  String get partsUsed;

  /// No description provided for @addPart.
  ///
  /// In en, this message translates to:
  /// **'Add part'**
  String get addPart;

  /// No description provided for @noPartsUsed.
  ///
  /// In en, this message translates to:
  /// **'No parts added'**
  String get noPartsUsed;

  /// No description provided for @labourCharge.
  ///
  /// In en, this message translates to:
  /// **'Labour charge'**
  String get labourCharge;

  /// No description provided for @freeUnderWarranty.
  ///
  /// In en, this message translates to:
  /// **'Free under warranty'**
  String get freeUnderWarranty;

  /// No description provided for @photosBefore.
  ///
  /// In en, this message translates to:
  /// **'Before photos'**
  String get photosBefore;

  /// No description provided for @photosAfter.
  ///
  /// In en, this message translates to:
  /// **'After photos'**
  String get photosAfter;

  /// No description provided for @photosAfterRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one is required'**
  String get photosAfterRequired;

  /// No description provided for @warrantyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Warranty period'**
  String get warrantyPeriod;

  /// No description provided for @warrantyMin.
  ///
  /// In en, this message translates to:
  /// **'At least {days} days for this service'**
  String warrantyMin(int days);

  /// No description provided for @warrantyDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String warrantyDaysValue(int days);

  /// No description provided for @paymentReceived.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paymentReceived;

  /// No description provided for @notesForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Notes for the customer (optional)'**
  String get notesForCustomer;

  /// No description provided for @submitCompletion.
  ///
  /// In en, this message translates to:
  /// **'Complete job & create invoice'**
  String get submitCompletion;

  /// No description provided for @fromCatalogue.
  ///
  /// In en, this message translates to:
  /// **'From the Fixit store'**
  String get fromCatalogue;

  /// No description provided for @otherPart.
  ///
  /// In en, this message translates to:
  /// **'Other part (type it in)'**
  String get otherPart;

  /// No description provided for @partName.
  ///
  /// In en, this message translates to:
  /// **'Part name'**
  String get partName;

  /// No description provided for @ledgerOverline.
  ///
  /// In en, this message translates to:
  /// **'Financial & service ledger'**
  String get ledgerOverline;

  /// No description provided for @earningsDesk.
  ///
  /// In en, this message translates to:
  /// **'Earnings & warranty desk'**
  String get earningsDesk;

  /// No description provided for @workLog.
  ///
  /// In en, this message translates to:
  /// **'Work log'**
  String get workLog;

  /// No description provided for @jobsDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Jobs done'**
  String get jobsDoneLabel;

  /// No description provided for @grossRevenue.
  ///
  /// In en, this message translates to:
  /// **'Gross revenue'**
  String get grossRevenue;

  /// No description provided for @completedJobs.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedJobs;

  /// No description provided for @warrantyBy.
  ///
  /// In en, this message translates to:
  /// **'Warranty by'**
  String get warrantyBy;

  /// No description provided for @pendingSettlement.
  ///
  /// In en, this message translates to:
  /// **'Pending settlement'**
  String get pendingSettlement;

  /// No description provided for @netEarnings.
  ///
  /// In en, this message translates to:
  /// **'Net earnings'**
  String get netEarnings;

  /// No description provided for @jobsLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Jobs, last 7 days'**
  String get jobsLast7Days;

  /// No description provided for @netLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Net per day, last 7 days'**
  String get netLast7Days;

  /// No description provided for @recentInvoice.
  ///
  /// In en, this message translates to:
  /// **'Recent invoice'**
  String get recentInvoice;

  /// No description provided for @paidVia.
  ///
  /// In en, this message translates to:
  /// **'Paid · {method}'**
  String paidVia(String method);

  /// No description provided for @customerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerLabel;

  /// No description provided for @transactionHistory.
  ///
  /// In en, this message translates to:
  /// **'Job history'**
  String get transactionHistory;

  /// No description provided for @noEarningsPeriod.
  ///
  /// In en, this message translates to:
  /// **'No completed jobs in this period.'**
  String get noEarningsPeriod;

  /// No description provided for @grossCommission.
  ///
  /// In en, this message translates to:
  /// **'{gross} − {commission}'**
  String grossCommission(String gross, String commission);

  /// No description provided for @payouts.
  ///
  /// In en, this message translates to:
  /// **'Payouts'**
  String get payouts;

  /// No description provided for @payoutPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get payoutPending;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOn(String date);

  /// No description provided for @revisitScheduled.
  ///
  /// In en, this message translates to:
  /// **'Revisit booked for {when}'**
  String revisitScheduled(String when);

  /// No description provided for @rejectClaim.
  ///
  /// In en, this message translates to:
  /// **'Reject claim'**
  String get rejectClaim;

  /// No description provided for @rejectClaimBody.
  ///
  /// In en, this message translates to:
  /// **'Fixit staff will review your reason and may still order a revisit.'**
  String get rejectClaimBody;

  /// No description provided for @rejectClaimHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. New leak is in a different pipe, not my work'**
  String get rejectClaimHint;

  /// No description provided for @claimSentToFixit.
  ///
  /// In en, this message translates to:
  /// **'Claim sent to Fixit staff'**
  String get claimSentToFixit;

  /// No description provided for @warrantyClaimsTitle.
  ///
  /// In en, this message translates to:
  /// **'Warranty claims'**
  String get warrantyClaimsTitle;

  /// No description provided for @warrantyClaimsBody.
  ///
  /// In en, this message translates to:
  /// **'Answer within 24 hours or Fixit takes over'**
  String get warrantyClaimsBody;

  /// No description provided for @noClaims.
  ///
  /// In en, this message translates to:
  /// **'No warranty claims'**
  String get noClaims;

  /// No description provided for @originalWork.
  ///
  /// In en, this message translates to:
  /// **'Original job {date}: {scope}'**
  String originalWork(String date, String scope);

  /// No description provided for @answerBy.
  ///
  /// In en, this message translates to:
  /// **'Answer by {when}'**
  String answerBy(String when);

  /// No description provided for @yourReason.
  ///
  /// In en, this message translates to:
  /// **'Your reason: {reason}'**
  String yourReason(String reason);

  /// No description provided for @scheduleRevisit.
  ///
  /// In en, this message translates to:
  /// **'Schedule revisit'**
  String get scheduleRevisit;

  /// No description provided for @viewRevisit.
  ///
  /// In en, this message translates to:
  /// **'View revisit job'**
  String get viewRevisit;

  /// No description provided for @claimNeedsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Needs answer'**
  String get claimNeedsAnswer;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get daySat;

  /// No description provided for @rangeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Each time range must end after it starts'**
  String get rangeInvalid;

  /// No description provided for @availabilitySaved.
  ///
  /// In en, this message translates to:
  /// **'Availability saved'**
  String get availabilitySaved;

  /// No description provided for @availabilityBody.
  ///
  /// In en, this message translates to:
  /// **'Customers can only book times you are free'**
  String get availabilityBody;

  /// No description provided for @shiftsBody.
  ///
  /// In en, this message translates to:
  /// **'Set by Fixit dispatch'**
  String get shiftsBody;

  /// No description provided for @availabilityMenuBody.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours, days off, travel buffer'**
  String get availabilityMenuBody;

  /// No description provided for @weeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours'**
  String get weeklyHours;

  /// No description provided for @weeklyHoursBody.
  ///
  /// In en, this message translates to:
  /// **'Your regular pattern. Add more than one range for split shifts.'**
  String get weeklyHoursBody;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @dayOff.
  ///
  /// In en, this message translates to:
  /// **'Day off'**
  String get dayOff;

  /// No description provided for @addTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Add hours'**
  String get addTimeRange;

  /// No description provided for @maxJobs.
  ///
  /// In en, this message translates to:
  /// **'Max jobs'**
  String get maxJobs;

  /// No description provided for @travelBuffer.
  ///
  /// In en, this message translates to:
  /// **'Travel buffer'**
  String get travelBuffer;

  /// No description provided for @travelBufferBody.
  ///
  /// In en, this message translates to:
  /// **'Gap kept free between jobs for travel across the valley.'**
  String get travelBufferBody;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @saveAvailability.
  ///
  /// In en, this message translates to:
  /// **'Save availability'**
  String get saveAvailability;

  /// No description provided for @shiftsSetByFixit.
  ///
  /// In en, this message translates to:
  /// **'As a Fixit Team member, your shifts are set by Fixit dispatch. Contact dispatch to change them.'**
  String get shiftsSetByFixit;

  /// No description provided for @daysOff.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get daysOff;

  /// No description provided for @daysOffBody.
  ///
  /// In en, this message translates to:
  /// **'No bookings are offered to you on these days'**
  String get daysOffBody;

  /// No description provided for @addDayOff.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addDayOff;

  /// No description provided for @noDaysOff.
  ///
  /// In en, this message translates to:
  /// **'No days off planned'**
  String get noDaysOff;

  /// No description provided for @holidaySuggestions.
  ///
  /// In en, this message translates to:
  /// **'Public holidays'**
  String get holidaySuggestions;

  /// No description provided for @docCitizenshipFront.
  ///
  /// In en, this message translates to:
  /// **'Citizenship / NID (front)'**
  String get docCitizenshipFront;

  /// No description provided for @docCitizenshipBack.
  ///
  /// In en, this message translates to:
  /// **'Citizenship / NID (back)'**
  String get docCitizenshipBack;

  /// No description provided for @docTradeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Trade certificate (e.g. CTEVT)'**
  String get docTradeCertificate;

  /// No description provided for @docPoliceClearance.
  ///
  /// In en, this message translates to:
  /// **'Police clearance report'**
  String get docPoliceClearance;

  /// No description provided for @docSelfie.
  ///
  /// In en, this message translates to:
  /// **'Selfie holding your ID'**
  String get docSelfie;

  /// No description provided for @pickTrade.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one trade'**
  String get pickTrade;

  /// No description provided for @pickArea.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one area'**
  String get pickArea;

  /// No description provided for @yourTrades.
  ///
  /// In en, this message translates to:
  /// **'Your trades'**
  String get yourTrades;

  /// No description provided for @yourTradesBody.
  ///
  /// In en, this message translates to:
  /// **'You get requests only for these'**
  String get yourTradesBody;

  /// No description provided for @serviceAreas.
  ///
  /// In en, this message translates to:
  /// **'Service areas'**
  String get serviceAreas;

  /// No description provided for @serviceAreasBody.
  ///
  /// In en, this message translates to:
  /// **'Where you are happy to travel. The first is your base.'**
  String get serviceAreasBody;

  /// No description provided for @placeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your place (tole / locality)'**
  String get placeLabel;

  /// No description provided for @placeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dhapakhel, Kupondole, Gongabu'**
  String get placeHint;

  /// No description provided for @placeInArea.
  ///
  /// In en, this message translates to:
  /// **'{area} area'**
  String placeInArea(String area);

  /// No description provided for @serviceAreaTag.
  ///
  /// In en, this message translates to:
  /// **'Service area'**
  String get serviceAreaTag;

  /// No description provided for @nearestAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Nearest service area'**
  String get nearestAreaLabel;

  /// No description provided for @nearestAreaHelp.
  ///
  /// In en, this message translates to:
  /// **'We don\'t know this place yet. Pick the closest area so nearby pros get your request.'**
  String get nearestAreaHelp;

  /// No description provided for @requestAreaChange.
  ///
  /// In en, this message translates to:
  /// **'Request area change'**
  String get requestAreaChange;

  /// No description provided for @areaChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change service areas'**
  String get areaChangeTitle;

  /// No description provided for @areaChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the areas you want to work in. A Fixit admin reviews the change before it goes live.'**
  String get areaChangeBody;

  /// No description provided for @baseAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Base area (where you start from)'**
  String get baseAreaLabel;

  /// No description provided for @areaChangeNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Why are you changing areas? (optional)'**
  String get areaChangeNoteHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @areaChangePending.
  ///
  /// In en, this message translates to:
  /// **'Area change waiting for admin approval'**
  String get areaChangePending;

  /// No description provided for @areaChangeRejected.
  ///
  /// In en, this message translates to:
  /// **'Your last area change was not approved'**
  String get areaChangeRejected;

  /// No description provided for @areaChangeSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent. A Fixit admin will review it.'**
  String get areaChangeSent;

  /// No description provided for @areasLockedBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re verified, so area changes need admin approval.'**
  String get areasLockedBody;

  /// No description provided for @profilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get profilePhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @photoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get photoUpdated;

  /// No description provided for @servicesYouDo.
  ///
  /// In en, this message translates to:
  /// **'Services you do'**
  String get servicesYouDo;

  /// No description provided for @servicesYouDoBody.
  ///
  /// In en, this message translates to:
  /// **'Tick only the jobs you take. Leave all unticked to get every job in this trade.'**
  String get servicesYouDoBody;

  /// No description provided for @placesYouCover.
  ///
  /// In en, this message translates to:
  /// **'Places you work in'**
  String get placesYouCover;

  /// No description provided for @placesYouCoverBody.
  ///
  /// In en, this message translates to:
  /// **'Type each tole or place you go to, like Dhapakhel or Kupondole, and add as many as you like. Pick a suggestion, or the nearest service area for a place we don\'t know.'**
  String get placesYouCoverBody;

  /// No description provided for @addPlace.
  ///
  /// In en, this message translates to:
  /// **'Add place'**
  String get addPlace;

  /// No description provided for @noPlacesYet.
  ///
  /// In en, this message translates to:
  /// **'No places added yet'**
  String get noPlacesYet;

  /// No description provided for @addAtLeastOnePlace.
  ///
  /// In en, this message translates to:
  /// **'Add at least one place you work in'**
  String get addAtLeastOnePlace;

  /// No description provided for @emailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'This account\'s email isn\'t confirmed yet, so it can\'t sign in. Ask Fixit support to confirm it.'**
  String get emailNotConfirmed;

  /// No description provided for @invalidLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password. New here? Tap Create account.'**
  String get invalidLogin;

  /// No description provided for @alreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Sign in instead.'**
  String get alreadyRegistered;

  /// No description provided for @yearsExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get yearsExperience;

  /// No description provided for @aboutYou.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get aboutYou;

  /// No description provided for @aboutYouHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Plumber for 12 years, leaks and motor repair'**
  String get aboutYouHint;

  /// No description provided for @warrantyPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Free revisit for any fault in my work'**
  String get warrantyPolicyHint;

  /// No description provided for @submittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sent for review'**
  String get submittedTitle;

  /// No description provided for @submittedBody.
  ///
  /// In en, this message translates to:
  /// **'Fixit usually reviews documents within 2 working days. We will notify you.'**
  String get submittedBody;

  /// No description provided for @getVerified.
  ///
  /// In en, this message translates to:
  /// **'Get verified'**
  String get getVerified;

  /// No description provided for @verifyStepNeeds.
  ///
  /// In en, this message translates to:
  /// **'What you need'**
  String get verifyStepNeeds;

  /// No description provided for @verifyStepTrades.
  ///
  /// In en, this message translates to:
  /// **'Trades and areas'**
  String get verifyStepTrades;

  /// No description provided for @verifyStepDocs.
  ///
  /// In en, this message translates to:
  /// **'Upload documents'**
  String get verifyStepDocs;

  /// No description provided for @verifyIntro.
  ///
  /// In en, this message translates to:
  /// **'Fixit checks every professional so customers can trust who comes to their home. Each check appears as a badge on your profile, with its date.'**
  String get verifyIntro;

  /// No description provided for @needId.
  ///
  /// In en, this message translates to:
  /// **'Citizenship or National ID'**
  String get needId;

  /// No description provided for @needIdBody.
  ///
  /// In en, this message translates to:
  /// **'Clear photos of the front and back.'**
  String get needIdBody;

  /// No description provided for @needTrade.
  ///
  /// In en, this message translates to:
  /// **'Trade certificate (optional)'**
  String get needTrade;

  /// No description provided for @needTradeBody.
  ///
  /// In en, this message translates to:
  /// **'CTEVT or an institute diploma earns the \"Trade certified\" badge.'**
  String get needTradeBody;

  /// No description provided for @needPolice.
  ///
  /// In en, this message translates to:
  /// **'Police clearance (optional)'**
  String get needPolice;

  /// No description provided for @needPoliceBody.
  ///
  /// In en, this message translates to:
  /// **'The Nepal Police clearance report earns the \"Police cleared\" badge.'**
  String get needPoliceBody;

  /// No description provided for @needSelfie.
  ///
  /// In en, this message translates to:
  /// **'A selfie'**
  String get needSelfie;

  /// No description provided for @needSelfieBody.
  ///
  /// In en, this message translates to:
  /// **'Holding your ID, so we can match your face.'**
  String get needSelfieBody;

  /// No description provided for @proProtection.
  ///
  /// In en, this message translates to:
  /// **'Fixit Pro protection'**
  String get proProtection;

  /// No description provided for @proProtectionBody.
  ///
  /// In en, this message translates to:
  /// **'No joining fee. If no one is free, customers are never left waiting: Fixit Team steps in, so your rating is protected.'**
  String get proProtectionBody;

  /// No description provided for @docsPrivate.
  ///
  /// In en, this message translates to:
  /// **'Documents are stored privately and only Fixit staff can see them.'**
  String get docsPrivate;

  /// No description provided for @uploadedTapReplace.
  ///
  /// In en, this message translates to:
  /// **'Uploaded · tap to replace'**
  String get uploadedTapReplace;

  /// No description provided for @requiredDoc.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredDoc;

  /// No description provided for @optionalDoc.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalDoc;

  /// No description provided for @submitForReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get submitForReview;

  /// No description provided for @noBadgesYet.
  ///
  /// In en, this message translates to:
  /// **'Badges appear once Fixit has checked your documents.'**
  String get noBadgesYet;

  /// No description provided for @exactLocation.
  ///
  /// In en, this message translates to:
  /// **'Exact location'**
  String get exactLocation;

  /// No description provided for @pinExactLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Pin your house on the map so the professional can drive straight to your door.'**
  String get pinExactLocationBody;

  /// No description provided for @pinBaseLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Pin where you usually start work from. Customers never see this exact spot.'**
  String get pinBaseLocationBody;

  /// No description provided for @pinOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pin on map'**
  String get pinOnMap;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Move pin'**
  String get changePin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove pin'**
  String get removePin;

  /// No description provided for @pinLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin your location'**
  String get pinLocationTitle;

  /// No description provided for @dragMapHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map until the pin is on your house.'**
  String get dragMapHint;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @confirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Confirm location'**
  String get confirmLocation;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Move the map to your house instead.'**
  String get locationNotFound;

  /// No description provided for @locationOutsideValley.
  ///
  /// In en, this message translates to:
  /// **'That spot is outside the Kathmandu Valley. Fixit works only inside the valley.'**
  String get locationOutsideValley;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @mapView.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapView;

  /// No description provided for @prosMapNote.
  ///
  /// In en, this message translates to:
  /// **'Pins show each professional\'s base area, not their home.'**
  String get prosMapNote;

  /// No description provided for @approximateArea.
  ///
  /// In en, this message translates to:
  /// **'Approximate area'**
  String get approximateArea;

  /// No description provided for @noPinYet.
  ///
  /// In en, this message translates to:
  /// **'The customer hasn\'t pinned the house. Use the landmark to find it.'**
  String get noPinYet;

  /// No description provided for @exactPin.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s pinned location'**
  String get exactPin;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
