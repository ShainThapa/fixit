import 'dart:async';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// In-memory auth: the demo password or a new sign-up signs the user in;
/// `verifyEmailOtp` with code 123456 does too.
class FakeAuthRepository implements AuthRepository {
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _user;
  final sentCodes = <({String email, UserRole? role})>[];
  final signUps = <({String email, UserRole? role})>[];

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _user;

  void _set(AppUser? user) {
    _user = user;
    _controller.add(user);
  }

  @override
  Future<void> sendEmailOtp(String email, {UserRole? role}) async => sentCodes.add((email: email, role: role));

  @override
  Future<void> verifyEmailOtp({required String email, required String code}) async {
    if (code != '123456') throw const AuthFailure('Invalid code');
    _set(AppUser(id: 'user-1', email: email));
  }

  @override
  Future<void> signInWithGoogle() async => throw const AuthFailure('Not in tests');

  /// The local backend has Google off; tests can switch it on.
  bool googleEnabled = false;

  @override
  Future<bool> isGoogleEnabled() async => googleEnabled;

  @override
  Future<void> signInWithPassword({required String email, required String password}) async {
    // Simulates the backend being down (e.g. Docker stopped).
    if (password == 'offline') throw const AuthFailure('raw socket error', isNetwork: true);
    if (password != 'FixitDemo2026!') throw const AuthFailure('Invalid login credentials');
    _set(AppUser(id: 'user-1', email: email));
  }

  @override
  Future<bool> signUpWithPassword({required String email, required String password, UserRole? role}) async {
    signUps.add((email: email, role: role));
    _set(AppUser(id: 'user-1', email: email));
    return true;
  }

  @override
  Future<void> signOut() async => _set(null);
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.role = UserRole.customer, this.onboarded = false});

  UserRole role;
  bool onboarded;
  OnboardingData? saved;

  @override
  Future<Profile?> fetchProfile(String userId) async => Profile(
    id: userId,
    role: role,
    fullName: saved?.fullName ?? '',
    phone: saved?.phone,
    onboardedAt: onboarded ? DateTime(2026, 11, 22) : null,
  );

  @override
  Future<Professional?> fetchProfessional(String userId) async =>
      role == UserRole.professional ? Professional(id: userId) : null;

  @override
  Future<List<Address>> fetchAddresses(String userId) async => [
    if (saved != null)
      saved!.address.copyWith(id: 'a1', isDefault: true)
    else if (onboarded)
      const Address(
        id: 'a1',
        district: District.kathmandu,
        areaId: 1,
        wardTole: 'Ward 10, Shantinagar',
        landmark: 'Opposite Everest Bank',
        isDefault: true,
      ),
  ];

  @override
  Future<void> completeOnboarding(OnboardingData data) async {
    saved = data;
    role = data.role;
    onboarded = true;
  }

  @override
  Future<void> updateLanguage(String userId, String languageCode) async {}
}

class FakeCatalogueRepository implements CatalogueRepository {
  @override
  Future<List<Category>> fetchCategories() async => const [
    Category(id: 1, slug: 'plumbing', name: 'Plumbing', nameNe: 'प्लम्बिङ', icon: 'plumbing'),
    Category(id: 2, slug: 'electrical', name: 'Electrical', icon: 'electrical_services'),
    Category(id: 3, slug: 'cleaning', name: 'Cleaning', icon: 'cleaning_services'),
  ];

  @override
  Future<List<Service>> fetchServices(int categoryId) async =>
      categoryId == 1 ? const [fakeLeakingTap, fakeBlockedDrain] : const [];

  @override
  Future<List<Service>> fetchAllServices() async => const [fakeLeakingTap, fakeBlockedDrain];

  @override
  Future<List<ServiceArea>> fetchServiceAreas() async => const [
    ServiceArea(id: 1, district: District.kathmandu, name: 'Baneshwor', nameNe: 'बानेश्वर', lat: 27.6915, lng: 85.3420),
    ServiceArea(id: 2, district: District.kathmandu, name: 'Thamel'),
    ServiceArea(id: 9, district: District.lalitpur, name: 'Patan'),
  ];

  @override
  Future<List<Locality>> fetchLocalities() async => const [
    Locality(id: 1, district: District.kathmandu, name: 'Shantinagar', nameNe: 'शान्तिनगर', areaId: 1),
    Locality(id: 2, district: District.lalitpur, name: 'Dhapakhel', areaId: 9),
  ];
}

// ------------------------------------------------------- customer fakes -----

const fakeLeakingTap = Service(
  id: 11,
  categoryId: 1,
  name: 'Leaking tap',
  priceMin: 500,
  priceMax: 1200,
  quickChips: ['leaking', 'dripping'],
);
const fakeBlockedDrain = Service(id: 12, categoryId: 1, name: 'Blocked drain', priceMin: 800, priceMax: 2000);

const fakePro = ProCard(
  id: 'pro-1',
  fullName: 'Ram Bahadur Thapa',
  ratingAvg: 4.8,
  ratingCount: 107,
  jobsCompleted: 214,
  experienceYears: 12,
  distanceKm: 1.2,
  baseArea: GeoPoint(27.6915, 85.3420),
  badges: [
    VerificationBadge(type: BadgeType.idVerified),
    VerificationBadge(type: BadgeType.tradeCertified),
  ],
);

class FakeBookingRepository implements BookingRepository {
  FakeBookingRepository({this.noPros = false});
  bool noPros;
  final requests = <BookingRequest>[];
  final bookings = <Booking>[];
  final cancelled = <String>[];

  @override
  Future<List<TimeSlot>> availableSlots({required int serviceId, required int areaId, required DateTime day}) async => [
    for (final h in [10, 12, 14])
      TimeSlot(
        start: DateTime(day.year, day.month, day.day, h),
        end: DateTime(day.year, day.month, day.day, h + 2),
        proCount: noPros ? 0 : 1,
        teamAvailable: true,
      ),
  ];

  @override
  Future<List<ProCard>> availablePros({
    required int serviceId,
    required int areaId,
    required DateTime start,
    required DateTime end,
    GeoPoint? near,
  }) async => noPros ? const [] : const [fakePro];

  @override
  Future<DateTime?> earliestTeamSlot({required int serviceId, required int areaId, required DateTime from}) async =>
      from;

  @override
  Future<ProProfile?> proProfile(String proId) async =>
      const ProProfile(card: fakePro, bio: 'Plumber for 12 years.', warrantyPolicy: 'Free revisit.');

  @override
  Future<BookingCreated> createBooking(BookingRequest request) async {
    requests.add(request);
    final created = BookingCreated(
      id: 'b-${requests.length}',
      ref: 'BK-00010${requests.length}',
      status: BookingStatus.requested,
      fixitTeam: request.useFixitTeam,
      start: request.start ?? DateTime.now().add(const Duration(hours: 1)),
    );
    bookings.add(
      Booking(
        id: created.id,
        ref: created.ref,
        status: request.useFixitTeam ? BookingStatus.awaitingDispatch : BookingStatus.requested,
        serviceId: request.serviceId,
        serviceName: 'Leaking tap',
        categoryId: 1,
        categoryIcon: 'plumbing',
        categoryName: 'Plumbing',
        scheduledStart: created.start,
        scheduledEnd: created.start.add(const Duration(hours: 2)),
        fixitTeam: request.useFixitTeam,
        estimatedMin: 500,
        estimatedMax: 1200,
        areaName: 'Baneshwor',
        landmark: 'Opposite Everest Bank',
      ),
    );
    return created;
  }

  @override
  Future<void> uploadBookingPhotos(String bookingId, List<PickedPhoto> photos) async {}

  @override
  Future<List<Booking>> myBookings() async => [...bookings];

  @override
  Future<Booking?> bookingDetail(String bookingId) async => bookings.where((b) => b.id == bookingId).firstOrNull;

  @override
  Stream<void> changes() => const Stream.empty();

  @override
  Future<int> cancel(String bookingId, String reason) async {
    cancelled.add(bookingId);
    return 0;
  }

  @override
  Future<void> reschedule(String bookingId, DateTime start) async {}

  @override
  Future<void> reportProblem(String bookingId, String text) async {}

  @override
  Future<int> submitReview({
    required String bookingId,
    required int rating,
    List<String> tags = const [],
    String body = '',
  }) async => 20;

  @override
  Future<List<PopularService>> popularServices() async => const [];

  @override
  Future<String?> signedUrl(String bucket, String path) async => null;
}

class FakeRecordRepository implements RecordRepository {
  FakeRecordRepository({this.records = const []});
  List<ServiceRecord> records;
  final claims = <({String recordId, String description, DateTime? preferredStart})>[];

  @override
  Future<List<ServiceRecord>> myRecords() async => records;

  @override
  Future<HouseholdHistory> householdHistory() async => const HouseholdHistory();

  @override
  Future<String> createClaim({
    required ServiceRecord record,
    required String description,
    List<PickedPhoto> photos = const [],
    DateTime? preferredStart,
  }) async {
    claims.add((recordId: record.id, description: description, preferredStart: preferredStart));
    return 'claim-1';
  }
}

const fakeTap = Product(id: 'p-1', categoryId: 1, name: 'Chrome bib tap', price: 650, stock: 40);
const fakeTape = Product(id: 'p-2', categoryId: 1, name: 'Teflon tape', price: 120, stock: 3);

class FakeStoreRepository implements StoreRepository {
  final orders = <({List<CartLine> lines, PaymentMethod payment, int points, String? paymentRef})>[];

  @override
  Future<List<ProductCategory>> categories() async => const [ProductCategory(id: 1, name: 'Taps & fittings')];

  @override
  Future<List<Product>> products() async => const [fakeTap, fakeTape];

  @override
  Future<List<PromoCode>> activePromos() async => const [];

  @override
  Future<PromoCode?> findPromo(String code) async => code.toUpperCase() == 'FIXIT10'
      ? const PromoCode(code: 'FIXIT10', percent: true, amount: 10, maxDiscount: 300)
      : null;

  @override
  Future<PlacedOrder> placeOrder({
    required List<CartLine> lines,
    required PaymentMethod payment,
    int points = 0,
    String? promoCode,
    String? voucherId,
    String? addressId,
    String? bookingId,
    String? paymentRef,
  }) async {
    orders.add((lines: lines, payment: payment, points: points, paymentRef: paymentRef));
    return (id: 'o-1', ref: 'OR-TEST01', total: lines.fold(0, (s, l) => s + l.total) + 100);
  }

  @override
  Future<List<StoreOrder>> myOrders() async => const [];

  @override
  Future<void> cancelOrder(String orderId) async {}

  @override
  Future<({int fee, int freeAbove})> deliveryRules() async => (fee: 100, freeAbove: 2000);
}

class FakeRewardsRepository implements RewardsRepository {
  FakeRewardsRepository({this.welcomeEligible = false});

  /// A new customer who can still redeem the welcome offer.
  bool welcomeEligible;
  bool welcomeClaimed = false;

  @override
  Future<RewardsSummary> summary() async => RewardsSummary(
    ledger: [LedgerEntry(points: 250, reason: 'welcome_bonus', at: DateTime(2026, 11, 1))],
    rules: const [
      RewardRule(key: 'tier_silver', points: 500),
      RewardRule(key: 'tier_gold', points: 1500),
    ],
  );

  @override
  Future<List<RewardItem>> catalog() async => const [];

  @override
  Future<List<Voucher>> myVouchers() async => [
    if (welcomeClaimed)
      Voucher(
        id: 'welcome-1',
        code: 'WELCOME-TEST',
        kind: 'booking',
        value: 1000,
        expiresAt: DateTime.now().add(const Duration(days: 6)),
        fullValue: true,
      ),
  ];

  @override
  Future<Voucher> redeem(int rewardId) async => throw const AppFailure('Not in tests');

  @override
  Future<WelcomeOffer> welcomeOffer() async => WelcomeOffer(
    value: 1000,
    endsAt: DateTime.now().add(const Duration(days: 6)),
    eligible: welcomeEligible && !welcomeClaimed,
    voucherId: welcomeClaimed ? 'welcome-1' : null,
    voucherExpiresAt: welcomeClaimed ? DateTime.now().add(const Duration(days: 6)) : null,
  );

  @override
  Future<void> claimWelcomeOffer() async => welcomeClaimed = true;
}

class FakeChatRepository implements ChatRepository {
  @override
  String? get myId => 'user-1';

  @override
  Future<Conversation?> conversation(String conversationId) async => null;

  @override
  Stream<List<ChatMessage>> messages(String conversationId) => Stream.value(const []);

  @override
  Future<void> send(String conversationId, String body) async {}

  @override
  Future<void> sendPhoto(String conversationId, String bookingId, PickedPhoto photo) async {}

  @override
  Future<void> markRead(String conversationId) async {}

  @override
  Future<String?> photoUrl(String path) async => null;
}

class FakeNotificationRepository implements NotificationRepository {
  @override
  Stream<List<AppNotification>> watch() => Stream.value(const []);

  @override
  Future<void> markRead(int id) async {}

  @override
  Future<void> markAllRead() async {}
}

class FakeAccountRepository implements AccountRepository {
  @override
  Future<AccountDetails> details() async => const AccountDetails(email: 'aasha@example.com', referralCode: 'ABC12345');

  @override
  Future<void> updateProfile({required String fullName, required String? phone}) async {}

  @override
  Future<void> setPreferredPayment(PaymentMethod method) async {}

  @override
  Future<void> setNotificationPrefs(NotificationPrefs prefs) async {}

  final savedAddresses = <Address>[];

  @override
  Future<void> saveAddress(Address address) async => savedAddresses.add(address);

  @override
  Future<void> deleteAddress(String id) async {}

  @override
  Future<void> setDefaultAddress(String id) async {}

  @override
  Future<List<Faq>> faqs() async => const [];

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<Map<String, Object?>> appSettings() async => const {'cancellation_fee': 200};
}

/// Fakes for every customer repository; pass the ones a test inspects.
List<Override> customerOverrides({
  FakeBookingRepository? bookings,
  FakeRecordRepository? records,
  FakeStoreRepository? store,
  FakeProRepository? pro,
  FakeRewardsRepository? rewards,
}) => [
  proRepositoryProvider.overrideWithValue(pro ?? FakeProRepository()),
  bookingRepositoryProvider.overrideWithValue(bookings ?? FakeBookingRepository()),
  recordRepositoryProvider.overrideWithValue(records ?? FakeRecordRepository()),
  storeRepositoryProvider.overrideWithValue(store ?? FakeStoreRepository()),
  rewardsRepositoryProvider.overrideWithValue(rewards ?? FakeRewardsRepository()),
  chatRepositoryProvider.overrideWithValue(FakeChatRepository()),
  notificationRepositoryProvider.overrideWithValue(FakeNotificationRepository()),
  accountRepositoryProvider.overrideWithValue(FakeAccountRepository()),
];

// ---------------------------------------------------------- pro fakes -------

ProJob fakeProJob({
  String id = 'j-1',
  BookingStatus status = BookingStatus.requested,
  OfferStatus? offer = OfferStatus.pending,
  DateTime? start,
}) {
  final s = start ?? DateTime.now().add(const Duration(days: 1));
  return ProJob(
    id: id,
    ref: 'BK-0000${id.hashCode % 90 + 10}',
    status: status,
    serviceId: 11,
    serviceName: 'Motor / pump repair',
    categoryIcon: 'plumbing',
    categoryName: 'Plumbing',
    scheduledStart: s,
    scheduledEnd: s.add(const Duration(hours: 2)),
    customer: const CustomerCard(id: 'c-1', firstName: 'Nirmala', fullName: 'Nirmala Pandey', jobs: 2),
    chips: const ['no pressure'],
    problemText: 'Pump hums but no water.',
    estimatedMin: 1200,
    estimatedMax: 4000,
    payoutMin: 1020,
    payoutMax: 3400,
    defaultWarrantyDays: 30,
    quickChips: const ['no pressure', 'noise'],
    areaName: 'Koteshwor',
    landmark: 'Near Jadibuti chowk temple',
    distanceKm: 1.2,
    offerId: offer == null ? null : 'o-$id',
    offerStatus: offer,
    offerExpiresAt: offer == OfferStatus.pending ? DateTime.now().add(const Duration(minutes: 14)) : null,
    address: status == BookingStatus.requested
        ? null
        : const SnapshotAddress(
            district: District.kathmandu,
            wardTole: 'Ward 32',
            landmark: 'Near temple',
            lat: 27.68,
            lng: 85.35,
          ),
    customerPhone: status == BookingStatus.requested ? null : '+9779861000403',
    conversationId: status == BookingStatus.requested ? null : 'conv-1',
  );
}

class FakeProRepository implements ProRepository {
  FakeProRepository({
    this.verification = VerificationStatus.approved,
    this.team = false,
    List<ProJob>? requests,
    List<ProJob>? jobs,
  }) : _requests = requests ?? [fakeProJob()],
       _jobs = jobs ?? [];

  VerificationStatus verification;
  bool team;
  bool online = true;
  final List<ProJob> _requests;
  final List<ProJob> _jobs;
  final responses = <({String offerId, bool accept, RejectReason? reason})>[];
  final statuses = <String>[];
  final completions = <({String bookingId, int labour, int warrantyDays, int photos})>[];
  List<AvailabilityRange>? savedRanges;
  int? savedBuffer;
  final docs = <String, String>{};
  Set<int> cats = {};
  Set<int> services = {};
  Set<int> areas = {};
  List<ProPlace> places = [];
  ({List<ProPlace> places, int baseAreaId, String? note})? areaRequest;
  String? avatar;
  bool submitted = false;

  ProJob _replace(ProJob j, BookingStatus s, {OfferStatus? offer}) =>
      fakeProJob(id: j.id, status: s, offer: offer ?? j.offerStatus, start: j.scheduledStart);

  @override
  Future<ProDashboard> dashboard() async => ProDashboard(
    online: online,
    proType: team ? ProType.fixitTeam : ProType.independent,
    verification: verification,
    ratingAvg: 4.8,
    ratingCount: 107,
    jobsCompleted: 214,
    acceptanceRate: 92,
    newRequests: _requests.where((r) => r.offerStatus == OfferStatus.pending).length,
    todayJobs: 1,
    weekNet: 1700,
    docs: docs.keys.toList(),
  );

  @override
  Future<void> setOnline(bool online) async => this.online = online;

  @override
  Future<List<ProJob>> requests() async => [..._requests];

  @override
  Future<List<ProJob>> jobs() async => [..._jobs];

  @override
  Future<ProJob?> job(String bookingId) async => [..._jobs, ..._requests].where((j) => j.id == bookingId).firstOrNull;

  @override
  Stream<void> changes() => const Stream.empty();

  @override
  Future<void> respondToOffer(String offerId, {required bool accept, RejectReason? reason}) async {
    responses.add((offerId: offerId, accept: accept, reason: reason));
    final i = _requests.indexWhere((r) => r.offerId == offerId);
    final r = _requests.removeAt(i);
    if (accept) {
      _jobs.add(_replace(r, BookingStatus.accepted, offer: OfferStatus.accepted));
    } else {
      _requests.add(_replace(r, BookingStatus.requested, offer: OfferStatus.rejected));
    }
  }

  @override
  Future<void> setStatus(String bookingId, String status) async {
    statuses.add(status);
    final i = _jobs.indexWhere((j) => j.id == bookingId);
    _jobs[i] = _replace(_jobs[i], parseBookingStatus(status));
  }

  @override
  Future<void> shareLocation(String bookingId, double lat, double lng) async {}

  @override
  Future<void> handBack(String bookingId, String reason) async => _jobs.removeWhere((j) => j.id == bookingId);

  @override
  Future<List<String>> uploadRecordPhotos(String bookingId, List<({String kind, PickedPhoto photo})> photos) async => [
    for (var i = 0; i < photos.length; i++) 'u/$bookingId/$i.jpg',
  ];

  @override
  Future<({String recordId, String invoiceNo, int total})> completeJob({
    required String bookingId,
    required List<String> scopeChips,
    required String scopeText,
    required List<({String name, int qty, int unitPrice, String? productId})> parts,
    required int labour,
    required int visit,
    required int warrantyDays,
    required List<({String kind, String path})> photos,
    required String notes,
    required PaymentMethod payment,
  }) async {
    completions.add((bookingId: bookingId, labour: labour, warrantyDays: warrantyDays, photos: photos.length));
    final i = _jobs.indexWhere((j) => j.id == bookingId);
    _jobs[i] = _replace(_jobs[i], BookingStatus.completed);
    return (recordId: 'r-9', invoiceNo: 'FX-2026-000099', total: labour + visit);
  }

  @override
  Future<void> rateCustomer({
    required String bookingId,
    required String customerId,
    required int rating,
    String body = '',
  }) async => ratings.add((rating: rating, body: body));

  final ratings = <({int rating, String body})>[];

  @override
  Future<EarningsSummary> earnings() async => EarningsSummary(
    jobs: [
      EarningJob(
        recordId: 'r-1',
        bookingId: 'b-1',
        invoiceNo: 'FX-2026-000001',
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
        serviceName: 'Pipe burst',
        gross: 2000,
        commission: 300,
      ),
    ],
  );

  @override
  Future<List<ProClaim>> claims() async => const [];

  /// Bonuses already awarded (NPR).
  List<int> awardedBonuses = [];

  @override
  Future<List<int>> bonuses() async => awardedBonuses;

  @override
  Future<String?> respondToClaim(String claimId, {required bool accept, DateTime? revisit, String? reason}) async =>
      null;

  @override
  Future<ProAvailability> availability() async => ProAvailability(
    ranges: [for (var d = 0; d <= 5; d++) AvailabilityRange(weekday: d, start: 540, end: 1080)],
    holidays: [Holiday(day: DateTime.now().add(const Duration(days: 30)), name: 'Maghe Sankranti')],
  );

  @override
  Future<void> saveAvailability(List<AvailabilityRange> ranges, int travelBufferMin) async {
    savedRanges = ranges;
    savedBuffer = travelBufferMin;
  }

  @override
  Future<void> addDayOff(DateTime day, String? reason) async {}

  @override
  Future<void> removeDayOff(String id) async {}

  @override
  Future<ProSetup> setup() async => ProSetup(
    categoryIds: cats,
    serviceIds: services,
    areaIds: areas,
    places: places,
    approved: verification == VerificationStatus.approved,
    avatarUrl: avatar,
    documents: Map.of(docs),
  );

  @override
  Future<void> saveSetup({
    required String bio,
    required int experienceYears,
    required String warrantyPolicy,
    required Set<int> categoryIds,
    required Set<int> serviceIds,
    required List<ProPlace>? places,
  }) async {
    cats = categoryIds;
    services = serviceIds;
    if (places != null) {
      this.places = places;
      areas = {for (final p in places) p.areaId};
    }
  }

  @override
  Future<void> requestAreaChange({required List<ProPlace> places, required int baseAreaId, String? note}) async =>
      areaRequest = (places: places, baseAreaId: baseAreaId, note: note);

  @override
  Future<String> uploadAvatar(PickedPhoto photo) async => avatar = 'https://example.test/avatar.jpg';

  @override
  Future<void> uploadDocument(DocumentType type, PickedPhoto photo) async => docs[type.code] = 'p';

  @override
  Future<void> submitVerification() async {
    submitted = true;
    verification = VerificationStatus.pending;
  }

  @override
  Future<String?> signedUrl(String bucket, String path) async => null;
}
