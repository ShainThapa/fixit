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
  String get signInSubtitle => 'Sign in with your email and password.';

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
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get createAccountSubtitle => 'Sign up with your email and a password.';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccountPrompt => 'New to Fixit?';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get passwordTooShort => 'Use at least 6 characters';

  @override
  String get confirmEmailSent => 'Check your email to confirm your account, then sign in.';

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

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get welcomeSubtitle => 'Choose the experience that\'s right for you.';

  @override
  String get orContinueWithEmail => 'or continue with email';

  @override
  String get secureNetwork => 'Encrypted & verified service network';

  @override
  String get illoPlumbing => 'Plumbing';

  @override
  String get illoElectrical => 'Electrical';

  @override
  String get illoVerifiedPros => 'Verified pros';

  @override
  String get illoRecordSaved => 'Invoice & warranty saved';

  @override
  String get stepRequested => 'Request';

  @override
  String get stepAccepted => 'Accepted';

  @override
  String get stepOnTheWay => 'On the way';

  @override
  String get stepRepairing => 'Repairing';

  @override
  String get stepDone => 'Done';

  @override
  String get profileSetupSubtitle =>
      'This helps us personalise your Fixit home service experience.';

  @override
  String get seeAll => 'See all';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get apply => 'Apply';

  @override
  String get change => 'Change';

  @override
  String get send => 'Send';

  @override
  String get view => 'View';

  @override
  String get all => 'All';

  @override
  String get free => 'Free';

  @override
  String get home => 'Home';

  @override
  String get search => 'Search';

  @override
  String get book => 'Book';

  @override
  String get bookNow => 'Book now';

  @override
  String get claim => 'Claim';

  @override
  String get redeem => 'Redeem';

  @override
  String get points => 'Points';

  @override
  String get pts => 'pts';

  @override
  String get total => 'Total';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discount => 'Discount';

  @override
  String get paid => 'Paid';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String quantityLabel(int count) {
    return 'Quantity $count';
  }

  @override
  String ratingLabel(String rating) {
    return 'Rated $rating out of 5';
  }

  @override
  String stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String bsLabel(String date) {
    return 'BS $date';
  }

  @override
  String get navRewards => 'Rewards';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get unread => 'Unread';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String photoNumber(int n) {
    return 'Photo $n';
  }

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get addPhotos => 'Add photos';

  @override
  String get addPhotosTitle => 'Photos (optional, up to 4)';

  @override
  String get addPhotosBody => 'Photos help the professional bring the right parts.';

  @override
  String get bookService => 'Book a service';

  @override
  String get cancelBookingFlow => 'Close booking';

  @override
  String get chooseService => 'Choose a service';

  @override
  String chooseServiceIn(String category) {
    return 'What do you need in $category?';
  }

  @override
  String get chooseServiceBody =>
      'Prices are estimates set by Fixit. You pay the final amount after the job.';

  @override
  String get noServices => 'No services in this category yet';

  @override
  String warrantyDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day warranty',
      one: '1-day warranty',
      zero: 'No warranty',
    );
    return '$_temp0';
  }

  @override
  String get describeTitle => 'Describe the problem';

  @override
  String get whatsWrong => 'What\'s wrong?';

  @override
  String get describeLabel => 'Anything else? (optional)';

  @override
  String get describeHint => 'e.g. Kitchen tap drips even when fully closed';

  @override
  String get describeNeedOne => 'Pick at least one chip or write a few words.';

  @override
  String get urgentToday => 'Urgent / today';

  @override
  String get urgentTodayBody => 'We prioritise your request.';

  @override
  String get urgentFee => 'Urgent fee';

  @override
  String urgentFeeExtra(String amount) {
    return '+$amount urgent fee';
  }

  @override
  String get fixitTeamOption => 'Fixit Team (our own staff)';

  @override
  String fixitTeamOptionBody(String when) {
    return 'Employed and trained by Fixit, with a Fixit-backed warranty. Earliest visit: $when';
  }

  @override
  String get pickTimeTitle => 'Pick a time';

  @override
  String get asap => 'As soon as possible';

  @override
  String get asapBody => 'Within the next 1–3 hours';

  @override
  String asapWindow(String window) {
    return 'As soon as possible ($window)';
  }

  @override
  String get pickDateTime => 'Pick a date and time';

  @override
  String get pickDateTimeBody => 'Only times when a verified pro is free';

  @override
  String get addAddressFirst => 'Add an address first';

  @override
  String get noSlotsLeft => 'No times left on this day';

  @override
  String get noSlotsLeftBody => 'Try another day.';

  @override
  String prosFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pros free',
      one: '1 pro free',
    );
    return '$_temp0';
  }

  @override
  String get slotFull => 'Full';

  @override
  String get serviceAddress => 'Service address';

  @override
  String get addNewAddress => 'Add a new address';

  @override
  String get bookingDraftLost => 'This booking was not finished. Please start again.';

  @override
  String get backToHome => 'Back to home';

  @override
  String get chooseProTitle => 'Choose a professional';

  @override
  String get letFixitChoose => 'Let Fixit choose the best match';

  @override
  String get letFixitChooseBody => 'Nearest, highest-rated pro who is free';

  @override
  String jobsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs',
      one: '1 job',
    );
    return '$_temp0';
  }

  @override
  String kmAway(String km) {
    return '$km km away';
  }

  @override
  String estimate(String price) {
    return 'Estimate $price';
  }

  @override
  String get viewProfile => 'View profile';

  @override
  String get badgeId => 'ID verified';

  @override
  String get badgeTrade => 'Trade certified';

  @override
  String get badgePolice => 'Police cleared';

  @override
  String get badgeBackground => 'Background checked';

  @override
  String get fixitTeamWillHandle => 'Fixit Team will handle it';

  @override
  String get fixitTeamWillHandleBody =>
      'No independent professional is free right now. A trained Fixit Team professional will come to your home.';

  @override
  String get priceLabel => 'Price';

  @override
  String get warrantyLabel => 'Warranty';

  @override
  String get fixitTeamWarranty => 'Guaranteed by Fixit';

  @override
  String get earliestVisit => 'Earliest visit';

  @override
  String get noTeamThisWeek => 'No one free in the next 7 days';

  @override
  String get fixitTeamAccepted => 'Fixit Team selected';

  @override
  String get acceptFixitTeam => 'Accept Fixit Team';

  @override
  String get pickAnotherTime => 'Pick another time';

  @override
  String get reviewConfirm => 'Review and confirm';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String photosAttached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos attached',
      one: '1 photo attached',
    );
    return '$_temp0';
  }

  @override
  String get photosNotUploaded => 'Booking made, but the photos could not be uploaded.';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get cashAfterJob => 'Cash after job';

  @override
  String get payAfterJobNote => 'You pay after the job is done.';

  @override
  String get voucher => 'Voucher';

  @override
  String get noVoucher => 'Don\'t use a voucher';

  @override
  String welcomeOfferTitle(String amount) {
    return 'Welcome gift: $amount free service';
  }

  @override
  String welcomeOfferBody(String amount, String date) {
    return 'New to Fixit? Redeem it and your next job is free up to $amount. Redeem by $date.';
  }

  @override
  String welcomeOfferReady(String amount) {
    return 'Your $amount free-service voucher is ready';
  }

  @override
  String welcomeOfferReadyBody(String date) {
    return 'Pick it at checkout before $date. It covers one booking: the whole voucher is used even if the job costs less.';
  }

  @override
  String get welcomeOfferRedeemed => 'Voucher added. Pick it at checkout when you book.';

  @override
  String freeServiceUpTo(String amount) {
    return 'Free service up to $amount';
  }

  @override
  String proBonusTitle(String amount, String goal) {
    return '$amount bonus at $goal jobs';
  }

  @override
  String proBonusProgress(String done, String goal) {
    return '$done of $goal jobs done';
  }

  @override
  String proBonusEarned(String amount) {
    return 'Bonus earned: $amount';
  }

  @override
  String get proBonusEarnedBody => 'Well done! It\'s added to your next payout.';

  @override
  String voucherOff(String amount) {
    return '$amount off';
  }

  @override
  String get estimatedCost => 'Estimated cost';

  @override
  String get youPayAfterJob => 'You pay after the job';

  @override
  String get finalPriceNote =>
      'The final price is on your invoice, based on the work and parts used.';

  @override
  String cancellationPolicy(String fee) {
    return 'Free cancellation until a professional accepts. After that a $fee fee applies.';
  }

  @override
  String get bookingConfirmedTitle => 'Booking confirmed!';

  @override
  String bookingId(String ref) {
    return 'Booking ID $ref';
  }

  @override
  String get whatHappensNext => 'What happens next';

  @override
  String get nextMarket1 =>
      'We send your request to the professional, who accepts within 15 minutes.';

  @override
  String get nextMarket2 =>
      'If they can\'t, we offer it to the next best pro, or Fixit Team comes instead.';

  @override
  String get nextTeam1 => 'Fixit dispatch assigns a trained Fixit Team member to your booking.';

  @override
  String get nextTeam2 => 'You\'ll see their name, photo and verification badges here.';

  @override
  String get nextCommon3 =>
      'Track them live on the day. After the job, your record and warranty appear in Records.';

  @override
  String get viewBooking => 'View booking';

  @override
  String get proProfile => 'Professional';

  @override
  String get proUnavailable => 'This professional is not available';

  @override
  String get ratingShort => 'Rating';

  @override
  String get jobsShort => 'Jobs';

  @override
  String get yearsShort => 'Years';

  @override
  String get acceptShort => 'Accepts';

  @override
  String get about => 'About';

  @override
  String get skillsAreas => 'Skills and areas';

  @override
  String get verificationDetails => 'What Fixit checked';

  @override
  String get verificationDetailsBody => 'Each check and the date it was done';

  @override
  String get notChecked => 'Not checked';

  @override
  String checkedOn(String date) {
    return 'Checked $date';
  }

  @override
  String idRef(String ref) {
    return 'ID $ref';
  }

  @override
  String get warrantyPolicy => 'Warranty policy';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
      zero: 'Reviews',
    );
    return '$_temp0';
  }

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get verifiedReview => 'Verified';

  @override
  String choosePro(String name) {
    return 'Choose $name';
  }

  @override
  String get tagOnTime => 'On time';

  @override
  String get tagCleanWork => 'Clean work';

  @override
  String get tagFairPrice => 'Fair price';

  @override
  String get tagPolite => 'Polite';

  @override
  String payWith(String method) {
    return 'Pay with $method';
  }

  @override
  String get demoPaymentNote =>
      'Demo payment: no real money moves. eSewa and Khalti will be connected later.';

  @override
  String get demoPaySuccess => 'Simulate successful payment';

  @override
  String get demoPayFail => 'Simulate failed payment';

  @override
  String get payCash => 'Cash';

  @override
  String get payEsewa => 'eSewa';

  @override
  String get payKhalti => 'Khalti';

  @override
  String get demoTag => 'Demo';

  @override
  String get qrPayTitle => 'Scan to pay';

  @override
  String qrPaySteps(String method) {
    return 'Open the $method app and scan this code. Paying from this phone? Take a screenshot, then choose Scan from gallery in the app.';
  }

  @override
  String get qrPayExact => 'Pay the exact amount, then tap I\'ve paid.';

  @override
  String get qrPaid => 'I\'ve paid';

  @override
  String qrCodeLabel(String method) {
    return '$method QR code';
  }

  @override
  String get qrCodesTitle => 'Fixit\'s payment QR codes';

  @override
  String get walletQrBody => 'Pay by scanning Fixit\'s QR code';

  @override
  String get shopEssentials => 'Shop Essentials';

  @override
  String get myOrders => 'My Orders';

  @override
  String get myOrdersBody => 'Track deliveries and past orders';

  @override
  String get cart => 'Cart';

  @override
  String get searchProducts => 'Search products, tools and materials';

  @override
  String get allProducts => 'All products';

  @override
  String showingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Showing $count items',
      one: 'Showing 1 item',
    );
    return '$_temp0';
  }

  @override
  String get inStockOnly => 'In stock';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortPopular => 'Most popular';

  @override
  String get sortPriceLow => 'Price: low to high';

  @override
  String get sortPriceHigh => 'Price: high to low';

  @override
  String get sortName => 'Name';

  @override
  String get noProductsFound => 'No products found';

  @override
  String get fastDelivery => 'Fast delivery';

  @override
  String get deliveryBannerTitle => 'Hardware and repair materials, delivered across the valley';

  @override
  String get deliveryBannerBody => 'From local depots, usually the same day.';

  @override
  String freeDeliveryAbove(String amount) {
    return 'Free delivery on orders above $amount.';
  }

  @override
  String inCartCount(int count) {
    return '$count in cart, add one more';
  }

  @override
  String get addToCart => 'Add to cart';

  @override
  String addedToCart(String name) {
    return '$name added to cart';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String lowStock(int count) {
    return 'Only $count left';
  }

  @override
  String get inStock => 'In stock';

  @override
  String cartSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $total';
  }

  @override
  String get viewCart => 'View cart';

  @override
  String get product => 'Product';

  @override
  String get productUnavailable => 'This product is no longer available';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get deliveryHighlight => 'Delivered to your door';

  @override
  String get deliveryHighlightBody => 'Usually the same day inside the Kathmandu Valley.';

  @override
  String get genuineHighlight => 'Genuine parts';

  @override
  String get genuineHighlightBody => 'Sourced from authorised dealers.';

  @override
  String get addToJobHighlight => 'Add to my job';

  @override
  String get addToJobHighlightBody => 'Your professional can bring it to your booking.';

  @override
  String get needProInstall => 'Need a pro to install?';

  @override
  String get needProInstallBody => 'Verified professionals, often within the hour.';

  @override
  String get bookPro => 'Book a pro';

  @override
  String get promoInvalid => 'This promo code is not valid';

  @override
  String promoApplied(String code) {
    return '$code applied';
  }

  @override
  String get storeOrder => 'Fixit store order';

  @override
  String get paymentFailed => 'Payment failed. Nothing was charged.';

  @override
  String get orderPlaced => 'Order placed';

  @override
  String orderPlacedBody(String ref, String total) {
    return 'Order $ref for $total is confirmed.';
  }

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get cartEmpty => 'Your cart is empty';

  @override
  String get cartEmptyBody => 'Add parts and supplies from the store.';

  @override
  String get browseStore => 'Browse the store';

  @override
  String get promoCode => 'Promo code';

  @override
  String usePoints(String points) {
    return 'Use my points ($points available)';
  }

  @override
  String get usePointsBody => '1 point = रु 1, up to 20% of the items';

  @override
  String get deliveryAddress => 'Delivery address';

  @override
  String get addToMyJob => 'Bring with my booking';

  @override
  String get addToMyJobHelp => 'The professional brings these parts to the job.';

  @override
  String get deliverToDoor => 'No, deliver to my door';

  @override
  String get cashOnDelivery => 'Cash on delivery';

  @override
  String get deliveryFee => 'Delivery';

  @override
  String pointsDiscount(String points) {
    return 'Points ($points)';
  }

  @override
  String get genuineGuarantee => 'Genuine repair materials guarantee';

  @override
  String placeOrder(String total) {
    return 'Place order ($total)';
  }

  @override
  String get orderPlacedStatus => 'Placed';

  @override
  String get orderPacked => 'Packed';

  @override
  String get orderOutForDelivery => 'Out for delivery';

  @override
  String get orderDelivered => 'Delivered';

  @override
  String get orderCancelled => 'Cancelled';

  @override
  String get noOrders => 'No orders yet';

  @override
  String get order => 'Order';

  @override
  String get orderNotFound => 'Order not found';

  @override
  String get trackOrder => 'Order tracking';

  @override
  String get orderCancelledBody =>
      'This order was cancelled. Any points or vouchers were returned.';

  @override
  String get orderedOn => 'Ordered';

  @override
  String get bringWithJob => 'Brought with booking';

  @override
  String get cancelOrderQ => 'Cancel this order?';

  @override
  String get cancelOrderBody =>
      'You can cancel until the order is packed. Points and vouchers are returned.';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get statusRequested => 'Requested';

  @override
  String get statusAwaitingDispatch => 'Fixit Team assigning';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusRejected => 'Finding another pro';

  @override
  String get statusExpired => 'Finding another pro';

  @override
  String get statusOnTheWay => 'On the way';

  @override
  String get statusArrived => 'Arrived';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelledByCustomer => 'Cancelled';

  @override
  String get statusCancelledByPro => 'Pro cancelled';

  @override
  String get statusDisputed => 'Under review';

  @override
  String get statusClosed => 'Closed';

  @override
  String get helpRequested =>
      'We have sent your request to a verified professional and are waiting for them to accept.';

  @override
  String get helpAwaitingDispatch =>
      'Fixit Team is taking care of your booking. A member will be assigned shortly.';

  @override
  String helpAccepted(String name) {
    return '$name accepted. You can chat with them before the visit.';
  }

  @override
  String get helpFindingAnother => 'We are finding another professional for you.';

  @override
  String helpOnTheWay(String name) {
    return '$name is on the way. Track them live.';
  }

  @override
  String helpArrived(String name) {
    return '$name has arrived at your home.';
  }

  @override
  String helpInProgress(String name) {
    return '$name is working on the job.';
  }

  @override
  String get helpCompleted => 'Done! Your service record and warranty are saved.';

  @override
  String get helpCancelled => 'This booking was cancelled.';

  @override
  String get helpDisputed => 'Fixit staff are reviewing your report.';

  @override
  String proSubtitle(String experience, String jobs) {
    return '$experience · $jobs';
  }

  @override
  String yearsExp(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years yrs exp',
      one: '1 yr exp',
    );
    return '$_temp0';
  }

  @override
  String callPro(String name) {
    return 'Call $name';
  }

  @override
  String chatWith(String name) {
    return 'Chat with $name';
  }

  @override
  String completedOn(String date) {
    return 'Completed $date';
  }

  @override
  String assignedTo(String name) {
    return '$name (assigned)';
  }

  @override
  String get invoiceAvailable => 'Invoice available';

  @override
  String cancelFeeCharged(String fee) {
    return 'Cancellation fee $fee';
  }

  @override
  String get liveTracking => 'Live tracking';

  @override
  String get viewWarrantyInvoice => 'Warranty & invoice';

  @override
  String get viewDetails => 'View details';

  @override
  String get warrantyExpired => 'Warranty expired';

  @override
  String warrantyActiveDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Warranty active · $days days left',
      one: 'Warranty active · 1 day left',
    );
    return '$_temp0';
  }

  @override
  String get tabInProgress => 'In progress';

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabCompleted => 'Completed';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get myBookingsBody => 'Manage scheduled and active services';

  @override
  String activeTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get noActiveBookings => 'No job in progress right now';

  @override
  String get noUpcomingBookings => 'No upcoming bookings';

  @override
  String get noPastBookings => 'No completed jobs yet';

  @override
  String get noCancelledBookings => 'No cancelled bookings';

  @override
  String get completedWarranties => 'Records & warranties';

  @override
  String get allRecords => 'All records';

  @override
  String get householdHistory => 'Household history';

  @override
  String get householdHistoryBody => 'Spending, jobs and maintenance due';

  @override
  String get booking => 'Booking';

  @override
  String get shareJob => 'Share job details';

  @override
  String get emergencyHelp => 'Emergency help';

  @override
  String get bookingNotFound => 'Booking not found';

  @override
  String shareText(String ref, String service, String when, String name, String id) {
    return 'Fixit job $ref: $service, $when. Professional: $name, verified ID $id.';
  }

  @override
  String get rateJob => 'Rate this job';

  @override
  String get when => 'When';

  @override
  String get problem => 'Problem';

  @override
  String get cancellationFee => 'Cancellation fee';

  @override
  String get reason => 'Reason';

  @override
  String get serviceRecord => 'Service record';

  @override
  String get reportOpen => 'Your report is open. Fixit staff will contact you.';

  @override
  String get chat => 'Chat';

  @override
  String get reschedule => 'Reschedule';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String cancelFeeApplies(String fee) {
    return 'A $fee cancellation fee applies because a professional has accepted.';
  }

  @override
  String get cancelFree => 'Free to cancel: no professional has accepted yet.';

  @override
  String get reasonChangedMind => 'I changed my mind';

  @override
  String get reasonFixedMyself => 'I fixed it myself';

  @override
  String get reasonWrongTime => 'Wrong time or address';

  @override
  String get reasonTooLong => 'Taking too long';

  @override
  String get reasonOther => 'Other';

  @override
  String get cancelBookingQ => 'Cancel this booking?';

  @override
  String get keepBooking => 'Keep booking';

  @override
  String cancelledWithFee(String fee) {
    return 'Booking cancelled. A $fee fee was charged.';
  }

  @override
  String get bookingCancelled => 'Booking cancelled';

  @override
  String get reportProblemBody => 'Tell us what went wrong. Fixit staff review every report.';

  @override
  String get reportHint => 'e.g. The pro asked for more than the estimate';

  @override
  String get reportSent => 'Report sent. We will be in touch.';

  @override
  String get timeline => 'Status';

  @override
  String rescheduledOn(String date) {
    return 'Rescheduled on $date';
  }

  @override
  String get problemPhoto => 'Problem photo';

  @override
  String get emergencyBody => 'If you feel unsafe, call the police first. Then tell Fixit.';

  @override
  String get callPolice => 'Call Police (100)';

  @override
  String get callFixitSupport => 'Call Fixit support';

  @override
  String rescheduledTo(String when) {
    return 'Moved to $when';
  }

  @override
  String get yourHome => 'Your home';

  @override
  String get mapUnavailable => 'Map unavailable for this address';

  @override
  String etaMinutes(String minutes) {
    return '~$minutes min';
  }

  @override
  String get trackingStopped => 'Tracking has stopped: the professional is no longer travelling.';

  @override
  String get waitingForLocation => 'Waiting for the professional\'s location…';

  @override
  String lastUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get chatSafety => 'Keep conversations on Fixit for your protection.';

  @override
  String get chatNotOpen => 'Chat opens once a professional is assigned.';

  @override
  String get noMessages => 'No messages yet. Say namaste!';

  @override
  String get chatReadOnly => 'This booking is closed, so the chat is read-only.';

  @override
  String get sendPhoto => 'Send a photo';

  @override
  String get typeMessage => 'Type a message';

  @override
  String get chatPhoto => 'Photo in chat';

  @override
  String get sent => 'Sent';

  @override
  String get read => 'Read';

  @override
  String reviewThanks(String points) {
    return 'Thanks! You earned $points points.';
  }

  @override
  String howWasJob(String name) {
    return 'How was the job with $name?';
  }

  @override
  String starsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get reviewHint => 'Tell others about the work (optional)';

  @override
  String get reviewPointsNote => 'Verified reviews earn reward points.';

  @override
  String get submitReview => 'Submit review';

  @override
  String get claimSubmitted => 'Submitted';

  @override
  String get claimAccepted => 'Accepted';

  @override
  String get claimRevisitScheduled => 'Revisit scheduled';

  @override
  String get claimResolved => 'Resolved';

  @override
  String get claimRejected => 'Rejected';

  @override
  String get claimEscalated => 'With Fixit staff';

  @override
  String get serviceRecords => 'Service records';

  @override
  String get serviceRecordsBody => 'Every job, invoice and warranty';

  @override
  String get noRecords => 'No service records yet';

  @override
  String get noRecordsBody => 'Records appear here after each completed job.';

  @override
  String claimLabel(String status) {
    return 'Claim: $status';
  }

  @override
  String get recordNotFound => 'Record not found';

  @override
  String get downloadInvoice => 'Download PDF invoice';

  @override
  String warrantyUntil(int days, String date) {
    return '$days-day warranty, valid until $date';
  }

  @override
  String get warrantyByFixit => 'Warranty provided by Fixit';

  @override
  String get claimWarranty => 'Claim warranty';

  @override
  String get scopeOfWork => 'Scope of work';

  @override
  String get proNotes => 'Professional\'s notes';

  @override
  String get invoice => 'Invoice';

  @override
  String get labour => 'Labour';

  @override
  String get visitCharge => 'Visit charge';

  @override
  String get parts => 'Parts';

  @override
  String get invoiceNo => 'Invoice no.';

  @override
  String get completedLabel => 'Completed';

  @override
  String get beforeAfter => 'Before and after';

  @override
  String get before => 'Before';

  @override
  String get after => 'After';

  @override
  String get bookAgain => 'Book this service again';

  @override
  String get warrantyClaim => 'Warranty claim';

  @override
  String preferredRevisit(String when) {
    return 'Preferred revisit: $when';
  }

  @override
  String claimRespondBy(String when) {
    return 'The professional answers by $when, or Fixit staff take over.';
  }

  @override
  String get claimEscalatedBody => 'Fixit staff are handling this claim.';

  @override
  String claimRejectedBody(String reason) {
    return 'Reason: $reason. You can contact support.';
  }

  @override
  String get claimSentTitle => 'Claim sent';

  @override
  String get claimSentFixit => 'Fixit will schedule a free revisit.';

  @override
  String claimSentBody(String name) {
    return '$name has 24 hours to respond. If not, Fixit staff take over.';
  }

  @override
  String claimIntro(String date) {
    return 'Your warranty is active until $date. Revisits for the same work are free.';
  }

  @override
  String get whatsWrongNow => 'What\'s wrong now?';

  @override
  String get claimHint => 'e.g. The joint started leaking again';

  @override
  String get pickRevisit => 'Preferred revisit time';

  @override
  String get pickRevisitBody => 'Optional. The professional confirms the final time.';

  @override
  String get claimHowItWorks =>
      'The same professional is asked first. If they do not respond within 24 hours, the claim goes to Fixit staff.';

  @override
  String get submitClaim => 'Submit claim';

  @override
  String get suggestedMaintenance => 'Suggested maintenance';

  @override
  String lastDoneMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Last done $months months ago',
      one: 'Last done 1 month ago',
      zero: 'Last done this month',
    );
    return '$_temp0';
  }

  @override
  String get spendPerYear => 'Spent per year';

  @override
  String jobsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs',
      one: '1 job',
    );
    return '$_temp0';
  }

  @override
  String get jobsPerCategory => 'Jobs per category';

  @override
  String get tierBronze => 'Bronze';

  @override
  String get tierSilver => 'Silver';

  @override
  String get tierGold => 'Gold';

  @override
  String get ledgerBooking => 'Completed booking';

  @override
  String get ledgerReview => 'Verified review';

  @override
  String get ledgerReferral => 'Referral bonus';

  @override
  String get ledgerWelcome => 'Welcome bonus';

  @override
  String get ledgerVoucher => 'Voucher redeemed';

  @override
  String get ledgerStore => 'Store purchase';

  @override
  String get ledgerStoreRedeem => 'Used at store checkout';

  @override
  String get ledgerStoreRefund => 'Returned from cancelled order';

  @override
  String get redeemQ => 'Redeem this reward?';

  @override
  String redeemBody(String title, String points) {
    return '$title for $points points.';
  }

  @override
  String redeemed(String code) {
    return 'Voucher $code added to your account';
  }

  @override
  String get fixitRewards => 'Fixit Rewards';

  @override
  String get fixitRewardsBody => 'Household savings club';

  @override
  String get earnMorePoints => 'Earn more points';

  @override
  String get earnBooking => 'Book a home service';

  @override
  String get earnBookingBody => 'On every completed job';

  @override
  String ptsPer100(String points) {
    return '+$points / रु 100';
  }

  @override
  String get earnStore => 'Shop repair essentials';

  @override
  String get earnStoreBody => 'Added when your order is delivered';

  @override
  String get earnReview => 'Leave a verified review';

  @override
  String get earnReviewBody => 'Rate a completed job';

  @override
  String get earnReferral => 'Invite a friend';

  @override
  String get earnReferralBody => 'When they complete their first booking';

  @override
  String yourCode(String code) {
    return 'Your code: $code (tap to share)';
  }

  @override
  String referralShare(String code) {
    return 'Join me on Fixit for verified home services in the valley. Use my code $code.';
  }

  @override
  String get myVouchers => 'My vouchers';

  @override
  String get useInStore => 'Store';

  @override
  String get useOnBooking => 'Booking';

  @override
  String expiresOn(String date) {
    return 'expires $date';
  }

  @override
  String get availableRewards => 'Available rewards';

  @override
  String get pointsHistory => 'Points history';

  @override
  String get noPointsYet => 'No points yet. Complete a booking to start earning.';

  @override
  String get currentBalance => 'Current balance';

  @override
  String tierMember(String tier) {
    return '$tier member';
  }

  @override
  String get topTier => 'You are at the top tier';

  @override
  String progressTo(String tier) {
    return 'Progress to $tier';
  }

  @override
  String pointsToGo(String points) {
    return '$points to go';
  }

  @override
  String get pointValue => '1 point = रु 1 off. Tiers follow lifetime points earned.';

  @override
  String lockedFor(String tier) {
    return '$tier members';
  }

  @override
  String get storeVoucher => 'Store voucher';

  @override
  String get serviceVoucher => 'Service voucher';

  @override
  String get lockedShort => 'Locked';

  @override
  String needMorePoints(String points) {
    return 'Need $points more';
  }

  @override
  String get chooseAddress => 'Choose an address';

  @override
  String get manageAddresses => 'Manage addresses';

  @override
  String get rewardsStrip => 'Earn on services and shop items';

  @override
  String warrantyEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String get repairEssentials => 'Home repair essentials';

  @override
  String get repairEssentialsBody => 'Genuine spares and DIY kits';

  @override
  String get shopAll => 'Shop all';

  @override
  String get specialOffer => 'Special offer';

  @override
  String get offerTitle => 'Your home, fixed easily';

  @override
  String get offerBody => 'Book verified professionals with a warranty on every job.';

  @override
  String offerPromo(String code, String amount) {
    return 'Use code $code for $amount off repair essentials.';
  }

  @override
  String get activeBooking => 'Active booking';

  @override
  String get nextBooking => 'Next booking';

  @override
  String get popularServices => 'Popular services';

  @override
  String get popularServicesBody => 'Most booked near you';

  @override
  String fromPrice(String price) {
    return 'From $price';
  }

  @override
  String get trySearching => 'Browse by category';

  @override
  String noResults(String query) {
    return 'Nothing found for \"$query\"';
  }

  @override
  String get servicesTitle => 'Services';

  @override
  String get productsTitle => 'Products';

  @override
  String get myProfile => 'My Profile';

  @override
  String get verifiedAccount => 'Verified account';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get viewPerks => 'View perks';

  @override
  String get activeCoverage => 'Active warranty coverage';

  @override
  String coverageLine(int covered, int claims) {
    String _temp0 = intl.Intl.pluralLogic(
      covered,
      locale: localeName,
      other: '$covered jobs covered',
      one: '1 job covered',
    );
    String _temp1 = intl.Intl.pluralLogic(
      claims,
      locale: localeName,
      other: '$claims open claims',
      one: '1 open claim',
      zero: 'no open claims',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get personalInfo => 'Personal information';

  @override
  String get personalInfoBody => 'Name and phone';

  @override
  String get savedAddresses => 'Saved addresses';

  @override
  String get paymentMethods => 'Payment methods';

  @override
  String get paymentMethodsBody => 'Your default way to pay';

  @override
  String preferredIs(String method) {
    return 'Default: $method';
  }

  @override
  String inTransit(int count) {
    return '$count open';
  }

  @override
  String get invoicesWarranties => 'Invoices & service warranties';

  @override
  String get invoicesWarrantiesBody => 'Download invoices, claim warranties';

  @override
  String get rewardsVouchers => 'Fixit Rewards & vouchers';

  @override
  String vouchersAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vouchers available',
      one: '1 voucher available',
      zero: 'No vouchers yet',
    );
    return '$_temp0';
  }

  @override
  String get helpSupport => 'Help, support & FAQs';

  @override
  String get helpSupportBody => 'Call us, email us, emergency help';

  @override
  String get appSettings => 'App settings & notifications';

  @override
  String get appSettingsBody => 'Language, dark mode, text size, alerts';

  @override
  String get signOutQ => 'Log out?';

  @override
  String get signOutBody => 'You can sign in again any time with your email.';

  @override
  String appVersion(String version) {
    return 'Fixit app v$version';
  }

  @override
  String get privacyShort => 'Data handled under Nepal\'s Privacy Act 2018';

  @override
  String get emailChangeNote => 'Your email is your sign-in and can\'t be changed here.';

  @override
  String get noAddresses => 'No saved addresses';

  @override
  String get defaultLabel => 'Default';

  @override
  String get makeDefault => 'Make default';

  @override
  String get deleteAddressQ => 'Delete this address?';

  @override
  String get editAddress => 'Edit address';

  @override
  String get addressLabel => 'Label';

  @override
  String get addressLabelHint => 'Home, Office, Parents\' house…';

  @override
  String get cashBody => 'Pay the professional or courier in cash';

  @override
  String get walletDemoBody => 'Demo wallet: payments are simulated';

  @override
  String get textSize => 'Text size';

  @override
  String get textNormal => 'Normal';

  @override
  String get textLarge => 'Large';

  @override
  String get textLarger => 'Larger';

  @override
  String get notificationPrefs => 'Notifications';

  @override
  String get notifBookings => 'Booking updates';

  @override
  String get notifBookingsBody => 'Always on, so you never miss your professional';

  @override
  String get notifWarranty => 'Warranty reminders';

  @override
  String get notifPromotions => 'Offers and promotions';

  @override
  String get termsPrivacy => 'Terms & privacy';

  @override
  String get deleteAccountQ => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your name, phone and addresses are removed. Invoices are kept without your details, as the law requires. This cannot be undone.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get callUs => 'Call us';

  @override
  String get emailUs => 'Email us';

  @override
  String get faqTitle => 'Frequently asked questions';

  @override
  String get legalTermsTitle => 'Terms of use';

  @override
  String get legalTermsBody =>
      'Fixit connects you with independent and Fixit Team professionals. Prices shown before booking are estimates; the invoice shows the final amount. Cancelling is free until a professional accepts, after which the cancellation fee shown at booking applies.';

  @override
  String get legalPrivacyTitle => 'Privacy';

  @override
  String get legalPrivacyBody =>
      'Your data is handled under Nepal\'s Privacy Act, 2075 (2018). We collect only what a booking needs: your name, phone, address and job details. Your exact address is shown to a professional only after they accept.';

  @override
  String get legalDataTitle => 'Location and photos';

  @override
  String get legalDataBody =>
      'A professional\'s location is shared only while they are on the way to you and is deleted afterwards. Photos you add are private to you, the professional and Fixit staff.';

  @override
  String get legalWarrantyTitle => 'Warranty';

  @override
  String get legalWarrantyBody =>
      'Each job carries the warranty shown on its service record. Claims are answered by the professional within 24 hours, or handled by Fixit. For Fixit Team jobs, Fixit is the warranty provider.';

  @override
  String get fixitPro => 'Fixit Pro';

  @override
  String get proTag => 'PRO';

  @override
  String get teamTag => 'TEAM';

  @override
  String get navRequests => 'Requests';

  @override
  String get navAssigned => 'Assigned';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navWorkLog => 'Work log';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get job => 'Job';

  @override
  String get goBack => 'Go back';

  @override
  String get thisWeek => 'This week';

  @override
  String get thisMonth => 'This month';

  @override
  String get commission => 'Fixit commission';

  @override
  String get payout => 'Payout';

  @override
  String get earned => 'Earned';

  @override
  String get freeRevisit => 'Free revisit';

  @override
  String get salaried => 'Salaried';

  @override
  String get salariedBody =>
      'You are a Fixit Team member: this job is part of your salary, not paid per job.';

  @override
  String get reasonTooFar => 'Too far';

  @override
  String get reasonBusy => 'Busy at that time';

  @override
  String get reasonNotMySkill => 'Not my skill';

  @override
  String customerJobs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jobs with Fixit',
      one: '1 job with Fixit',
    );
    return '$_temp0';
  }

  @override
  String get newCustomer => 'New customer';

  @override
  String get urgentTag => 'Urgent';

  @override
  String get warrantyRevisitTag => 'Warranty revisit';

  @override
  String get proStatusScheduled => 'Scheduled';

  @override
  String get handedBack => 'Handed back';

  @override
  String get cancelledByCustomer => 'Cancelled by customer';

  @override
  String get startTravel => 'Start travel · On my way';

  @override
  String get markArrived => 'I\'ve arrived';

  @override
  String get startWork => 'Start work';

  @override
  String get completeJob => 'Complete job';

  @override
  String get nextJob => 'Next job';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get todaySchedule => 'Today\'s schedule';

  @override
  String get noJobsToday => 'No jobs today. Stay online to get requests.';

  @override
  String adminNote(String note) {
    return 'Note from Fixit: $note';
  }

  @override
  String get startVerification => 'Get verified';

  @override
  String get updateAndResubmit => 'Update and resubmit';

  @override
  String get pendingMeanwhile =>
      'Meanwhile, set your weekly availability so you are ready on day one.';

  @override
  String get verifyDraftShort => 'Not submitted';

  @override
  String get verifyPendingShort => 'In review';

  @override
  String get verifyApprovedShort => 'Approved';

  @override
  String get verifyNeedsInfoShort => 'Needs info';

  @override
  String get verifyRejectedShort => 'Not approved';

  @override
  String get youAreOnline => 'You\'re online';

  @override
  String get youAreOffline => 'You\'re offline';

  @override
  String get onlineBody => 'Customers can send you requests';

  @override
  String get offlineBody => 'Turn on to receive new requests';

  @override
  String get todaysJobs => 'Today\'s jobs';

  @override
  String get jobsThisMonth => 'Jobs this month';

  @override
  String get newRequests => 'New requests';

  @override
  String get hoursThisMonth => 'Hours this month';

  @override
  String get thisWeekNet => 'This week (net)';

  @override
  String ratingCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rating · $count reviews',
      one: 'Rating · 1 review',
    );
    return '$_temp0';
  }

  @override
  String get acceptanceRate => 'Acceptance rate';

  @override
  String get openClaims => 'Open claims';

  @override
  String get myShifts => 'My shifts';

  @override
  String get availability => 'Availability';

  @override
  String get warrantyClaimsShort => 'Claims';

  @override
  String get myProProfile => 'Pro profile';

  @override
  String get myProProfileBody => 'Trades, areas, bio and warranty policy';

  @override
  String get tabNew => 'New';

  @override
  String get tabAccepted => 'Accepted';

  @override
  String get tabRejected => 'Rejected';

  @override
  String get tabAssigned => 'Assigned';

  @override
  String get customerRequests => 'Customer requests';

  @override
  String get customerRequestsBody => 'Jobs near you, matched to your skills and hours';

  @override
  String get assignedJobs => 'Assigned jobs';

  @override
  String get assignedJobsBody => 'Jobs Fixit dispatch has assigned to you';

  @override
  String get notApprovedYet => 'Get verified to receive jobs';

  @override
  String get notApprovedYetBody => 'Customers only see professionals Fixit has verified.';

  @override
  String get offlineNoRequests => 'You\'re offline';

  @override
  String get noNewRequests => 'No new requests right now';

  @override
  String get noNewRequestsBody =>
      'New requests appear here instantly. Keep your availability up to date.';

  @override
  String get noAcceptedJobs => 'No accepted jobs';

  @override
  String get noRejected => 'Nothing rejected in the last 30 days';

  @override
  String get noCompletedJobs => 'No completed jobs yet';

  @override
  String get expiredTag => 'Expired';

  @override
  String rejectedBecause(String reason) {
    return 'Rejected · $reason';
  }

  @override
  String get syncedWithSchedule => 'Accepted jobs are added to your schedule automatically.';

  @override
  String expiresIn(String time) {
    return 'Expires in $time';
  }

  @override
  String get callCustomer => 'Call customer';

  @override
  String get whyReject => 'Why are you rejecting?';

  @override
  String get whyRejectBody => 'The request goes to the next professional straight away.';

  @override
  String get rejectRequest => 'Reject request';

  @override
  String get requestRejected => 'Request passed on';

  @override
  String get confirmAcceptance => 'Confirm booking acceptance';

  @override
  String get confirmAcceptanceBody => 'Review the terms and lock this slot in your schedule.';

  @override
  String scheduleVerified(String start, String end) {
    return 'Schedule verified: no overlapping jobs between $start and $end.';
  }

  @override
  String scheduleClash(String ref) {
    return 'You already have $ref at this time. Reject this request or reschedule that job.';
  }

  @override
  String get serviceRequest => 'Service request';

  @override
  String get scheduledAppointment => 'Appointment';

  @override
  String get serviceLocation => 'Location';

  @override
  String get pricingSummary => 'Pricing summary';

  @override
  String get customerEstimate => 'Customer estimate';

  @override
  String fixitCommission(int pct) {
    return 'Fixit commission ($pct%)';
  }

  @override
  String get yourPayout => 'Your payout';

  @override
  String get payoutNote => 'Final amount follows your invoice: labour, visit and parts.';

  @override
  String get paymentTerms => 'Payment terms';

  @override
  String get customerPays => 'Customer pays';

  @override
  String get depositRequired => 'Deposit from you';

  @override
  String get noneRequired => 'None (रु 0)';

  @override
  String get commitArrive =>
      'I will arrive within the time window, or tell the customer at least 30 minutes before.';

  @override
  String get confirmAccept => 'Confirm booking';

  @override
  String get stepAcceptedPro => 'Accepted';

  @override
  String get stepAcceptedProBody => 'The customer has been told and can chat with you.';

  @override
  String get stepTravel => 'On the day: start travel';

  @override
  String get stepTravelBody => 'Your live location is shared only while you travel.';

  @override
  String get stepRepair => 'Arrive and do the work';

  @override
  String get stepRepairBody => 'Take a before photo, then fix the problem.';

  @override
  String get stepRecord => 'Complete the record';

  @override
  String get stepRecordBody =>
      'Scope, parts, charges and an after photo create the invoice and warranty.';

  @override
  String get appointmentConfirmed => 'Appointment confirmed!';

  @override
  String addedToSchedule(String when) {
    return 'Added to your schedule: $when';
  }

  @override
  String get viewJob => 'View job';

  @override
  String get backToDashboard => 'Back to dashboard';

  @override
  String get mySchedule => 'My schedule';

  @override
  String get myScheduleBody => 'Upcoming jobs by day, then your history';

  @override
  String get noUpcomingJobs => 'No upcoming jobs';

  @override
  String get noUpcomingJobsBody => 'Accepted requests appear here.';

  @override
  String get jobHistory => 'History';

  @override
  String get locationSharingOn => 'On your way. Your location is shared with the customer.';

  @override
  String get flagProblem => 'Flag a problem';

  @override
  String get flagProblemBody =>
      'Can\'t make it? The job goes back to Fixit dispatch for someone else.';

  @override
  String get cancelJob => 'Cancel this job';

  @override
  String get cancelJobBody =>
      'Fixit Team will take over so the customer is still served. Frequent cancellations lower your ranking.';

  @override
  String get handBackHint => 'Reason (e.g. bike broke down)';

  @override
  String get keepJob => 'Keep job';

  @override
  String get sendToDispatch => 'Send to dispatch';

  @override
  String get handedBackDone => 'Job handed back to Fixit';

  @override
  String get jobNotFound => 'Job not found';

  @override
  String get issueDescription => 'Issue description';

  @override
  String get customerReview => 'Customer\'s review';

  @override
  String rateCustomer(String name) {
    return 'Rate $name';
  }

  @override
  String get rateCustomerBody => 'Only Fixit staff see customer ratings.';

  @override
  String get optionalNote => 'Note (optional)';

  @override
  String get thanksForRating => 'Thanks for the rating';

  @override
  String get sharingLocation => 'Sharing your location with the customer every 10 seconds.';

  @override
  String landmarkIs(String landmark) {
    return 'Landmark: $landmark';
  }

  @override
  String get exactAddressAfterAccept => 'Exact address and phone appear once you accept.';

  @override
  String get openInMaps => 'Open in Maps';

  @override
  String get costPayout => 'Cost & payout';

  @override
  String get invoiceTotal => 'Invoice total';

  @override
  String get yourEarning => 'Your earning';

  @override
  String get warrantyRevisitBody =>
      'Warranty revisit: free for the customer. Fix the original problem and complete the record.';

  @override
  String get needAfterPhoto => 'Add at least one \"after\" photo';

  @override
  String get describeWorkDone => 'Pick the work done or describe it';

  @override
  String get jobCompleted => 'Job completed';

  @override
  String jobCompletedBody(String invoice, String total) {
    return 'Invoice $invoice for $total is in the customer\'s records, with the warranty.';
  }

  @override
  String get workDoneHint => 'What did you do? (e.g. replaced cartridge, tested for leaks)';

  @override
  String get partsUsed => 'Parts used';

  @override
  String get addPart => 'Add part';

  @override
  String get noPartsUsed => 'No parts added';

  @override
  String get labourCharge => 'Labour charge';

  @override
  String get freeUnderWarranty => 'Free under warranty';

  @override
  String get photosBefore => 'Before photos';

  @override
  String get photosAfter => 'After photos';

  @override
  String get photosAfterRequired => 'At least one is required';

  @override
  String get warrantyPeriod => 'Warranty period';

  @override
  String warrantyMin(int days) {
    return 'At least $days days for this service';
  }

  @override
  String warrantyDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get paymentReceived => 'Payment received';

  @override
  String get notesForCustomer => 'Notes for the customer (optional)';

  @override
  String get submitCompletion => 'Complete job & create invoice';

  @override
  String get fromCatalogue => 'From the Fixit store';

  @override
  String get otherPart => 'Other part (type it in)';

  @override
  String get partName => 'Part name';

  @override
  String get ledgerOverline => 'Financial & service ledger';

  @override
  String get earningsDesk => 'Earnings & warranty desk';

  @override
  String get workLog => 'Work log';

  @override
  String get jobsDoneLabel => 'Jobs done';

  @override
  String get grossRevenue => 'Gross revenue';

  @override
  String get completedJobs => 'Completed';

  @override
  String get warrantyBy => 'Warranty by';

  @override
  String get pendingSettlement => 'Pending settlement';

  @override
  String get netEarnings => 'Net earnings';

  @override
  String get jobsLast7Days => 'Jobs, last 7 days';

  @override
  String get netLast7Days => 'Net per day, last 7 days';

  @override
  String get recentInvoice => 'Recent invoice';

  @override
  String paidVia(String method) {
    return 'Paid · $method';
  }

  @override
  String get customerLabel => 'Customer';

  @override
  String get transactionHistory => 'Job history';

  @override
  String get noEarningsPeriod => 'No completed jobs in this period.';

  @override
  String grossCommission(String gross, String commission) {
    return '$gross − $commission';
  }

  @override
  String get payouts => 'Payouts';

  @override
  String get payoutPending => 'Pending';

  @override
  String paidOn(String date) {
    return 'Paid $date';
  }

  @override
  String revisitScheduled(String when) {
    return 'Revisit booked for $when';
  }

  @override
  String get rejectClaim => 'Reject claim';

  @override
  String get rejectClaimBody =>
      'Fixit staff will review your reason and may still order a revisit.';

  @override
  String get rejectClaimHint => 'e.g. New leak is in a different pipe, not my work';

  @override
  String get claimSentToFixit => 'Claim sent to Fixit staff';

  @override
  String get warrantyClaimsTitle => 'Warranty claims';

  @override
  String get warrantyClaimsBody => 'Answer within 24 hours or Fixit takes over';

  @override
  String get noClaims => 'No warranty claims';

  @override
  String originalWork(String date, String scope) {
    return 'Original job $date: $scope';
  }

  @override
  String answerBy(String when) {
    return 'Answer by $when';
  }

  @override
  String yourReason(String reason) {
    return 'Your reason: $reason';
  }

  @override
  String get scheduleRevisit => 'Schedule revisit';

  @override
  String get viewRevisit => 'View revisit job';

  @override
  String get claimNeedsAnswer => 'Needs answer';

  @override
  String get daySun => 'Sunday';

  @override
  String get dayMon => 'Monday';

  @override
  String get dayTue => 'Tuesday';

  @override
  String get dayWed => 'Wednesday';

  @override
  String get dayThu => 'Thursday';

  @override
  String get dayFri => 'Friday';

  @override
  String get daySat => 'Saturday';

  @override
  String get rangeInvalid => 'Each time range must end after it starts';

  @override
  String get availabilitySaved => 'Availability saved';

  @override
  String get availabilityBody => 'Customers can only book times you are free';

  @override
  String get shiftsBody => 'Set by Fixit dispatch';

  @override
  String get availabilityMenuBody => 'Weekly hours, days off, travel buffer';

  @override
  String get weeklyHours => 'Weekly hours';

  @override
  String get weeklyHoursBody => 'Your regular pattern. Add more than one range for split shifts.';

  @override
  String get working => 'Working';

  @override
  String get dayOff => 'Day off';

  @override
  String get addTimeRange => 'Add hours';

  @override
  String get maxJobs => 'Max jobs';

  @override
  String get travelBuffer => 'Travel buffer';

  @override
  String get travelBufferBody => 'Gap kept free between jobs for travel across the valley.';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get saveAvailability => 'Save availability';

  @override
  String get shiftsSetByFixit =>
      'As a Fixit Team member, your shifts are set by Fixit dispatch. Contact dispatch to change them.';

  @override
  String get daysOff => 'Days off';

  @override
  String get daysOffBody => 'No bookings are offered to you on these days';

  @override
  String get addDayOff => 'Add';

  @override
  String get noDaysOff => 'No days off planned';

  @override
  String get holidaySuggestions => 'Public holidays';

  @override
  String get docCitizenshipFront => 'Citizenship / NID (front)';

  @override
  String get docCitizenshipBack => 'Citizenship / NID (back)';

  @override
  String get docTradeCertificate => 'Trade certificate (e.g. CTEVT)';

  @override
  String get docPoliceClearance => 'Police clearance report';

  @override
  String get docSelfie => 'Selfie holding your ID';

  @override
  String get pickTrade => 'Pick at least one trade';

  @override
  String get pickArea => 'Pick at least one area';

  @override
  String get yourTrades => 'Your trades';

  @override
  String get yourTradesBody => 'You get requests only for these';

  @override
  String get serviceAreas => 'Service areas';

  @override
  String get serviceAreasBody => 'Where you are happy to travel. The first is your base.';

  @override
  String get placeLabel => 'Your place (tole / locality)';

  @override
  String get placeHint => 'e.g. Dhapakhel, Kupondole, Gongabu';

  @override
  String placeInArea(String area) {
    return '$area area';
  }

  @override
  String get serviceAreaTag => 'Service area';

  @override
  String get nearestAreaLabel => 'Nearest service area';

  @override
  String get nearestAreaHelp =>
      'We don\'t know this place yet. Pick the closest area so nearby pros get your request.';

  @override
  String get requestAreaChange => 'Request area change';

  @override
  String get areaChangeTitle => 'Change service areas';

  @override
  String get areaChangeBody =>
      'Pick the areas you want to work in. A Fixit admin reviews the change before it goes live.';

  @override
  String get baseAreaLabel => 'Base area (where you start from)';

  @override
  String get areaChangeNoteHint => 'Why are you changing areas? (optional)';

  @override
  String get sendRequest => 'Send request';

  @override
  String get areaChangePending => 'Area change waiting for admin approval';

  @override
  String get areaChangeRejected => 'Your last area change was not approved';

  @override
  String get areaChangeSent => 'Request sent. A Fixit admin will review it.';

  @override
  String get areasLockedBody => 'You\'re verified, so area changes need admin approval.';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoUpdated => 'Photo updated';

  @override
  String get servicesYouDo => 'Services you do';

  @override
  String get servicesYouDoBody =>
      'Tick only the jobs you take. Leave all unticked to get every job in this trade.';

  @override
  String get placesYouCover => 'Places you work in';

  @override
  String get placesYouCoverBody =>
      'Type each tole or place you go to, like Dhapakhel or Kupondole, and add as many as you like. Pick a suggestion, or the nearest service area for a place we don\'t know.';

  @override
  String get addPlace => 'Add place';

  @override
  String get noPlacesYet => 'No places added yet';

  @override
  String get addAtLeastOnePlace => 'Add at least one place you work in';

  @override
  String get emailNotConfirmed =>
      'This account\'s email isn\'t confirmed yet, so it can\'t sign in. Ask Fixit support to confirm it.';

  @override
  String get invalidLogin => 'Wrong email or password. New here? Tap Create account.';

  @override
  String get alreadyRegistered => 'An account with this email already exists. Sign in instead.';

  @override
  String get yearsExperience => 'Years of experience';

  @override
  String get aboutYou => 'About you';

  @override
  String get aboutYouHint => 'e.g. Plumber for 12 years, leaks and motor repair';

  @override
  String get warrantyPolicyHint => 'e.g. Free revisit for any fault in my work';

  @override
  String get submittedTitle => 'Sent for review';

  @override
  String get submittedBody =>
      'Fixit usually reviews documents within 2 working days. We will notify you.';

  @override
  String get getVerified => 'Get verified';

  @override
  String get verifyStepNeeds => 'What you need';

  @override
  String get verifyStepTrades => 'Trades and areas';

  @override
  String get verifyStepDocs => 'Upload documents';

  @override
  String get verifyIntro =>
      'Fixit checks every professional so customers can trust who comes to their home. Each check appears as a badge on your profile, with its date.';

  @override
  String get needId => 'Citizenship or National ID';

  @override
  String get needIdBody => 'Clear photos of the front and back.';

  @override
  String get needTrade => 'Trade certificate (optional)';

  @override
  String get needTradeBody => 'CTEVT or an institute diploma earns the \"Trade certified\" badge.';

  @override
  String get needPolice => 'Police clearance (optional)';

  @override
  String get needPoliceBody =>
      'The Nepal Police clearance report earns the \"Police cleared\" badge.';

  @override
  String get needSelfie => 'A selfie';

  @override
  String get needSelfieBody => 'Holding your ID, so we can match your face.';

  @override
  String get proProtection => 'Fixit Pro protection';

  @override
  String get proProtectionBody =>
      'No joining fee. If no one is free, customers are never left waiting: Fixit Team steps in, so your rating is protected.';

  @override
  String get docsPrivate => 'Documents are stored privately and only Fixit staff can see them.';

  @override
  String get uploadedTapReplace => 'Uploaded · tap to replace';

  @override
  String get requiredDoc => 'Required';

  @override
  String get optionalDoc => 'Optional';

  @override
  String get submitForReview => 'Submit for review';

  @override
  String get noBadgesYet => 'Badges appear once Fixit has checked your documents.';

  @override
  String get exactLocation => 'Exact location';

  @override
  String get pinExactLocationBody =>
      'Pin your house on the map so the professional can drive straight to your door.';

  @override
  String get pinBaseLocationBody =>
      'Pin where you usually start work from. Customers never see this exact spot.';

  @override
  String get pinOnMap => 'Pin on map';

  @override
  String get changePin => 'Move pin';

  @override
  String get removePin => 'Remove pin';

  @override
  String get pinLocationTitle => 'Pin your location';

  @override
  String get dragMapHint => 'Move the map until the pin is on your house.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get confirmLocation => 'Confirm location';

  @override
  String get locationNotFound => 'Couldn\'t get your location. Move the map to your house instead.';

  @override
  String get locationOutsideValley =>
      'That spot is outside the Kathmandu Valley. Fixit works only inside the valley.';

  @override
  String get listView => 'List';

  @override
  String get mapView => 'Map';

  @override
  String get prosMapNote => 'Pins show each professional\'s base area, not their home.';

  @override
  String get approximateArea => 'Approximate area';

  @override
  String get noPinYet => 'The customer hasn\'t pinned the house. Use the landmark to find it.';

  @override
  String get exactPin => 'Customer\'s pinned location';
}
