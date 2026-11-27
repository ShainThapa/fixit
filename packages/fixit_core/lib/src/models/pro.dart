// Read models for the professional app (from pro_* SQL functions in
// 20261123000011_pro_flows.sql).
import 'package:flutter/foundation.dart';

import 'booking_status.dart';
import 'customer.dart';
import 'enums.dart';

DateTime? _dt(Object? v) => v == null ? null : DateTime.parse(v as String).toLocal();
int _int(Object? v) => v == null ? 0 : (v as num).toInt();
double _dbl(Object? v) => v == null ? 0 : (v as num).toDouble();
List<String> _strings(Object? v) => v == null ? const [] : List<String>.from(v as List);

enum OfferStatus {
  pending,
  accepted,
  rejected,
  expired,
  withdrawn;

  static OfferStatus? parse(Object? v) => v == null ? null : values.asNameMap()[v];
}

enum RejectReason {
  tooFar('too_far'),
  busy('busy'),
  notMySkill('not_my_skill'),
  other('other');

  const RejectReason(this.code);
  final String code;
}

@immutable
class CustomerCard {
  const CustomerCard({required this.id, required this.firstName, this.fullName = '', this.jobs = 0});
  factory CustomerCard.fromJson(Json j) => CustomerCard(
    id: j['id'] as String,
    firstName: (j['first_name'] as String?) ?? '',
    fullName: (j['full_name'] as String?) ?? '',
    jobs: _int(j['jobs']),
  );
  final String id;
  final String firstName;
  final String fullName;
  final int jobs;
}

/// A request or job as the professional sees it.
@immutable
class ProJob {
  const ProJob({
    required this.id,
    required this.ref,
    required this.status,
    required this.serviceId,
    required this.serviceName,
    this.serviceNameNe,
    required this.categoryIcon,
    required this.categoryName,
    this.categoryNameNe,
    required this.scheduledStart,
    required this.scheduledEnd,
    required this.customer,
    this.fixitTeam = false,
    this.urgent = false,
    this.asap = false,
    this.chips = const [],
    this.problemText,
    this.estimatedMin = 0,
    this.estimatedMax = 0,
    this.payoutMin = 0,
    this.payoutMax = 0,
    this.payment = PaymentMethod.cash,
    this.isWarrantyRevisit = false,
    this.defaultWarrantyDays = 0,
    this.quickChips = const [],
    this.areaName = '',
    this.areaNameNe,
    this.locality,
    this.landmark = '',
    this.areaCenter,
    this.base,
    this.distanceKm,
    this.photos = const [],
    this.offerId,
    this.offerStatus,
    this.offerExpiresAt,
    this.offerReason,
    this.address,
    this.customerPhone,
    this.conversationId,
    this.unread = 0,
    this.recordId,
    this.invoiceNo,
    this.recordTotal,
    this.recordCommission,
    this.customerRated = false,
    this.customerReview,
    this.events = const [],
  });

  factory ProJob.fromJson(Json j) {
    final record = j['record'] as Map?;
    final review = j['review'] as Map?;
    return ProJob(
      id: j['id'] as String,
      ref: j['ref'] as String,
      status: parseBookingStatus(j['status']),
      serviceId: _int(j['service_id']),
      serviceName: (j['service_name'] as String?) ?? '',
      serviceNameNe: j['service_name_ne'] as String?,
      categoryIcon: (j['category_icon'] as String?) ?? '',
      categoryName: (j['category_name'] as String?) ?? '',
      categoryNameNe: j['category_name_ne'] as String?,
      scheduledStart: _dt(j['scheduled_start'])!,
      scheduledEnd: _dt(j['scheduled_end'])!,
      customer: CustomerCard.fromJson(Map<String, dynamic>.from(j['customer'] as Map)),
      fixitTeam: j['fulfilment_type'] == 'fixit_team',
      urgent: j['urgent'] == true,
      asap: j['asap'] == true,
      chips: _strings(j['problem_chips']),
      problemText: j['problem_text'] as String?,
      estimatedMin: _int(j['estimated_min']),
      estimatedMax: _int(j['estimated_max']),
      payoutMin: _int(j['payout_min']),
      payoutMax: _int(j['payout_max']),
      payment: PaymentMethod.parse(j['payment_method']),
      isWarrantyRevisit: j['warranty_claim_id'] != null,
      defaultWarrantyDays: _int(j['default_warranty_days']),
      quickChips: _strings(j['quick_chips']),
      areaName: (j['area_name'] as String?) ?? '',
      areaNameNe: j['area_name_ne'] as String?,
      locality: j['locality'] as String?,
      landmark: (j['landmark'] as String?) ?? '',
      areaCenter: j['area_lat'] == null ? null : GeoPoint(_dbl(j['area_lat']), _dbl(j['area_lng'])),
      base: j['base_lat'] == null ? null : GeoPoint(_dbl(j['base_lat']), _dbl(j['base_lng'])),
      distanceKm: j['distance_km'] == null ? null : _dbl(j['distance_km']),
      photos: _strings(j['photos']),
      offerId: j['offer_id'] as String?,
      offerStatus: OfferStatus.parse(j['offer_status']),
      offerExpiresAt: _dt(j['offer_expires_at']),
      offerReason: j['offer_reason'] as String?,
      address: j['address'] == null ? null : SnapshotAddress.fromJson(Map<String, dynamic>.from(j['address'] as Map)),
      customerPhone: j['customer_phone'] as String?,
      conversationId: j['conversation_id'] as String?,
      unread: _int(j['unread']),
      recordId: record?['id'] as String?,
      invoiceNo: record?['invoice_no'] as String?,
      recordTotal: record == null ? null : _int(record['total']),
      recordCommission: record == null ? null : _int(record['commission']),
      customerRated: j['customer_rated'] == true,
      customerReview: review == null
          ? null
          : Review(rating: _int(review['rating']), body: review['body'] as String?, tags: _strings(review['tags'])),
      events: [
        for (final e in (j['events'] as List? ?? const [])) BookingEvent.fromJson(Map<String, dynamic>.from(e as Map)),
      ],
    );
  }

  final String id;
  final String ref;
  final BookingStatus status;
  final int serviceId;
  final String serviceName;
  final String? serviceNameNe;
  final String categoryIcon;
  final String categoryName;
  final String? categoryNameNe;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final CustomerCard customer;
  final bool fixitTeam;
  final bool urgent;
  final bool asap;
  final List<String> chips;
  final String? problemText;
  final int estimatedMin;
  final int estimatedMax;
  final int payoutMin;
  final int payoutMax;
  final PaymentMethod payment;
  final bool isWarrantyRevisit;
  final int defaultWarrantyDays;
  final List<String> quickChips;
  final String areaName;
  final String? areaNameNe;

  /// The place the customer typed (Dhapakhel); [areaName] is its service area.
  final String? locality;
  final String landmark;
  final GeoPoint? areaCenter;
  final GeoPoint? base;
  final double? distanceKm;
  final List<String> photos;
  final String? offerId;
  final OfferStatus? offerStatus;
  final DateTime? offerExpiresAt;
  final String? offerReason;
  final SnapshotAddress? address;
  final String? customerPhone;
  final String? conversationId;
  final int unread;
  final String? recordId;
  final String? invoiceNo;
  final int? recordTotal;
  final int? recordCommission;
  final bool customerRated;
  final Review? customerReview;
  final List<BookingEvent> events;

  /// A pending offer the pro still has to answer.
  bool isOpenRequest(DateTime now) =>
      offerStatus == OfferStatus.pending &&
      (offerExpiresAt?.isAfter(now) ?? false) &&
      status == BookingStatus.requested;

  /// Where the pro is heading: the exact pin, else the area centre.
  GeoPoint? get destination => address?.lat != null ? GeoPoint(address!.lat!, address!.lng!) : areaCenter;

  /// The next step button on the job screen, if any.
  BookingStatus? get nextStep => switch (status) {
    BookingStatus.accepted => BookingStatus.onTheWay,
    BookingStatus.onTheWay => BookingStatus.arrived,
    BookingStatus.arrived => BookingStatus.inProgress,
    BookingStatus.inProgress => BookingStatus.completed,
    _ => null,
  };

  bool get isLive => const {
    BookingStatus.accepted,
    BookingStatus.onTheWay,
    BookingStatus.arrived,
    BookingStatus.inProgress,
  }.contains(status);

  bool get isDone => status == BookingStatus.completed || status == BookingStatus.closed;

  bool get canHandBack => status == BookingStatus.accepted || status == BookingStatus.onTheWay;
}

@immutable
class ProDashboard {
  const ProDashboard({
    this.online = false,
    this.proType = ProType.independent,
    this.verification = VerificationStatus.draft,
    this.verificationNote,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.jobsCompleted = 0,
    this.acceptanceRate = 100,
    this.commissionPercent = 15,
    this.newRequests = 0,
    this.todayJobs = 0,
    this.weekGross = 0,
    this.weekNet = 0,
    this.monthJobs = 0,
    this.monthHours = 0,
    this.openClaims = 0,
    this.docs = const [],
  });

  factory ProDashboard.fromJson(Json j) => ProDashboard(
    online: j['online'] == true,
    proType: j['pro_type'] == 'fixit_team' ? ProType.fixitTeam : ProType.independent,
    verification: switch (j['verification_status']) {
      'pending' => VerificationStatus.pending,
      'approved' => VerificationStatus.approved,
      'needs_info' => VerificationStatus.needsInfo,
      'rejected' => VerificationStatus.rejected,
      _ => VerificationStatus.draft,
    },
    verificationNote: j['verification_note'] as String?,
    ratingAvg: _dbl(j['rating_avg']),
    ratingCount: _int(j['rating_count']),
    jobsCompleted: _int(j['jobs_completed']),
    acceptanceRate: _dbl(j['acceptance_rate']),
    commissionPercent: _dbl(j['commission_percent']),
    newRequests: _int(j['new_requests']),
    todayJobs: _int(j['today_jobs']),
    weekGross: _int(j['week_gross']),
    weekNet: _int(j['week_net']),
    monthJobs: _int(j['month_jobs']),
    monthHours: _dbl(j['month_hours']),
    openClaims: _int(j['open_claims']),
    docs: _strings(j['docs']),
  );

  final bool online;
  final ProType proType;
  final VerificationStatus verification;
  final String? verificationNote;
  final double ratingAvg;
  final int ratingCount;
  final int jobsCompleted;
  final double acceptanceRate;
  final double commissionPercent;
  final int newRequests;
  final int todayJobs;
  final int weekGross;
  final int weekNet;
  final int monthJobs;
  final double monthHours;
  final int openClaims;
  final List<String> docs;

  bool get isFixitTeam => proType == ProType.fixitTeam;
  bool get approved => verification == VerificationStatus.approved;

  /// Draft / needs info / rejected: the pro can (re)submit documents.
  bool get canSubmit => const {
    VerificationStatus.draft,
    VerificationStatus.needsInfo,
    VerificationStatus.rejected,
  }.contains(verification);
}

@immutable
class EarningJob {
  const EarningJob({
    required this.recordId,
    required this.bookingId,
    required this.invoiceNo,
    required this.completedAt,
    required this.serviceName,
    this.serviceNameNe,
    this.categoryIcon = '',
    this.customer = '',
    this.areaName = '',
    required this.gross,
    required this.commission,
    this.payment = PaymentMethod.cash,
    this.labour = 0,
    this.partsTotal = 0,
    this.warrantyDays = 0,
    this.warrantyExpiresAt,
    this.scopeText,
  });

  factory EarningJob.fromJson(Json j) => EarningJob(
    recordId: j['record_id'] as String,
    bookingId: j['booking_id'] as String,
    invoiceNo: j['invoice_no'] as String,
    completedAt: _dt(j['completed_at'])!,
    serviceName: (j['service_name'] as String?) ?? '',
    serviceNameNe: j['service_name_ne'] as String?,
    categoryIcon: (j['category_icon'] as String?) ?? '',
    customer: (j['customer'] as String?) ?? '',
    areaName: (j['area_name'] as String?) ?? '',
    gross: _int(j['gross']),
    commission: _int(j['commission']),
    payment: PaymentMethod.parse(j['payment_method']),
    labour: _int(j['labour']),
    partsTotal: _int(j['parts_total']),
    warrantyDays: _int(j['warranty_days']),
    warrantyExpiresAt: _dt(j['warranty_expires_at']),
    scopeText: j['scope_text'] as String?,
  );

  final String recordId;
  final String bookingId;
  final String invoiceNo;
  final DateTime completedAt;
  final String serviceName;
  final String? serviceNameNe;
  final String categoryIcon;
  final String customer;
  final String areaName;
  final int gross;
  final int commission;
  final PaymentMethod payment;
  final int labour;
  final int partsTotal;
  final int warrantyDays;
  final DateTime? warrantyExpiresAt;
  final String? scopeText;

  int get net => gross - commission;
}

@immutable
class Payout {
  const Payout({
    required this.periodStart,
    required this.periodEnd,
    required this.gross,
    required this.commission,
    required this.net,
    this.paidAt,
  });
  factory Payout.fromJson(Json j) => Payout(
    periodStart: DateTime.parse(j['period_start'] as String),
    periodEnd: DateTime.parse(j['period_end'] as String),
    gross: _int(j['gross']),
    commission: _int(j['commission']),
    net: _int(j['net']),
    paidAt: _dt(j['paid_at']),
  );
  final DateTime periodStart;
  final DateTime periodEnd;
  final int gross;
  final int commission;
  final int net;
  final DateTime? paidAt;
}

/// Earnings for a period, worked out from the per-job list.
@immutable
class EarningsSummary {
  const EarningsSummary({required this.jobs, this.payouts = const []});
  final List<EarningJob> jobs;
  final List<Payout> payouts;

  List<EarningJob> between(DateTime from, DateTime to) =>
      jobs.where((j) => !j.completedAt.isBefore(from) && j.completedAt.isBefore(to)).toList();

  static int grossOf(Iterable<EarningJob> j) => j.fold(0, (s, x) => s + x.gross);
  static int netOf(Iterable<EarningJob> j) => j.fold(0, (s, x) => s + x.net);
  static int commissionOf(Iterable<EarningJob> j) => j.fold(0, (s, x) => s + x.commission);

  /// Net earned since the last paid payout period (not yet settled).
  int pendingSettlement() {
    final paid = payouts
        .where((p) => p.paidAt != null)
        .map((p) => p.periodEnd)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return netOf(paid == null ? jobs : jobs.where((j) => j.completedAt.isAfter(paid.add(const Duration(days: 1)))));
  }

  /// Net per day for the 7 days ending [today] (oldest first).
  List<({DateTime day, int net})> lastSevenDays(DateTime today) {
    final start = DateTime(today.year, today.month, today.day).subtract(const Duration(days: 6));
    return [
      for (var i = 0; i < 7; i++)
        () {
          final d = start.add(Duration(days: i));
          return (day: d, net: netOf(between(d, d.add(const Duration(days: 1)))));
        }(),
    ];
  }
}

@immutable
class ProClaim {
  const ProClaim({
    required this.id,
    required this.status,
    required this.description,
    this.photoPaths = const [],
    this.preferredStart,
    this.respondBy,
    this.rejectReason,
    required this.createdAt,
    this.revisitBookingId,
    required this.recordId,
    required this.bookingId,
    required this.invoiceNo,
    this.scopeText,
    required this.completedAt,
    required this.warrantyExpiresAt,
    required this.serviceName,
    this.serviceNameNe,
    this.categoryIcon = '',
    required this.customer,
    this.areaName = '',
    this.landmark = '',
  });

  factory ProClaim.fromJson(Json j) => ProClaim(
    id: j['id'] as String,
    status: ClaimStatus.parse(j['status']),
    description: (j['description'] as String?) ?? '',
    photoPaths: _strings(j['photo_paths']),
    preferredStart: _dt(j['preferred_start']),
    respondBy: _dt(j['respond_by']),
    rejectReason: j['reject_reason'] as String?,
    createdAt: _dt(j['created_at'])!,
    revisitBookingId: j['revisit_booking_id'] as String?,
    recordId: j['record_id'] as String,
    bookingId: j['booking_id'] as String,
    invoiceNo: j['invoice_no'] as String,
    scopeText: j['scope_text'] as String?,
    completedAt: _dt(j['completed_at'])!,
    warrantyExpiresAt: _dt(j['warranty_expires_at'])!,
    serviceName: (j['service_name'] as String?) ?? '',
    serviceNameNe: j['service_name_ne'] as String?,
    categoryIcon: (j['category_icon'] as String?) ?? '',
    customer: CustomerCard.fromJson(Map<String, dynamic>.from(j['customer'] as Map)),
    areaName: (j['area_name'] as String?) ?? '',
    landmark: (j['landmark'] as String?) ?? '',
  );

  final String id;
  final ClaimStatus status;
  final String description;
  final List<String> photoPaths;
  final DateTime? preferredStart;
  final DateTime? respondBy;
  final String? rejectReason;
  final DateTime createdAt;
  final String? revisitBookingId;
  final String recordId;
  final String bookingId;
  final String invoiceNo;
  final String? scopeText;
  final DateTime completedAt;
  final DateTime warrantyExpiresAt;
  final String serviceName;
  final String? serviceNameNe;
  final String categoryIcon;
  final CustomerCard customer;
  final String areaName;
  final String landmark;

  bool get needsAnswer => status == ClaimStatus.submitted;
}

/// One time range on one weekday (0 = Sunday … 6 = Saturday).
@immutable
class AvailabilityRange {
  const AvailabilityRange({required this.weekday, required this.start, required this.end, this.maxPerDay = 4});
  factory AvailabilityRange.fromJson(Json j) => AvailabilityRange(
    weekday: _int(j['weekday']),
    start: _minutes(j['start_time'] as String),
    end: _minutes(j['end_time'] as String),
    maxPerDay: _int(j['max_bookings_day'] ?? 4),
  );

  /// Minutes after midnight.
  final int weekday;
  final int start;
  final int end;
  final int maxPerDay;

  static int _minutes(String hhmmss) {
    final p = hhmmss.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  static String hhmm(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

  Json toJson() => {'weekday': weekday, 'start': hhmm(start), 'end': hhmm(end), 'max': maxPerDay};

  AvailabilityRange copyWith({int? start, int? end, int? maxPerDay}) => AvailabilityRange(
    weekday: weekday,
    start: start ?? this.start,
    end: end ?? this.end,
    maxPerDay: maxPerDay ?? this.maxPerDay,
  );

  bool get valid => end > start;
}

@immutable
class DayOff {
  const DayOff({this.id, required this.day, this.reason});
  factory DayOff.fromJson(Json j) =>
      DayOff(id: j['id'] as String?, day: DateTime.parse(j['day'] as String), reason: j['reason'] as String?);
  final String? id;
  final DateTime day;
  final String? reason;
}

@immutable
class Holiday {
  const Holiday({required this.day, required this.name, this.nameNe});
  factory Holiday.fromJson(Json j) =>
      Holiday(day: DateTime.parse(j['day'] as String), name: j['name'] as String, nameNe: j['name_ne'] as String?);
  final DateTime day;
  final String name;
  final String? nameNe;
}

@immutable
class ProAvailability {
  const ProAvailability({
    this.ranges = const [],
    this.daysOff = const [],
    this.holidays = const [],
    this.travelBufferMin = 30,
    this.shifts = const [],
  });
  final List<AvailabilityRange> ranges;
  final List<DayOff> daysOff;
  final List<Holiday> holidays;
  final int travelBufferMin;

  /// Fixit Team shifts (set by the admin, read-only for the pro).
  final List<AvailabilityRange> shifts;
}

/// A place a pro covers: typed or picked (Dhapakhel), and its service area.
@immutable
class ProPlace {
  const ProPlace({required this.name, required this.areaId});

  factory ProPlace.fromJson(Map<String, Object?> j) =>
      ProPlace(name: j['name'] as String, areaId: (j['area_id'] as num).toInt());

  final String name;
  final int areaId;

  Map<String, Object?> toJson() => {'name': name, 'area_id': areaId};

  @override
  bool operator ==(Object other) => other is ProPlace && other.name == name && other.areaId == areaId;

  @override
  int get hashCode => Object.hash(name, areaId);
}

/// A verified pro's request to change service areas, decided by an admin.
@immutable
class AreaChangeRequest {
  const AreaChangeRequest({
    required this.id,
    required this.areaIds,
    required this.baseAreaId,
    this.places = const [],
    required this.status,
    this.note,
    this.adminNote,
    required this.createdAt,
  });

  factory AreaChangeRequest.fromJson(Map<String, Object?> j) => AreaChangeRequest(
    id: j['id'] as String,
    areaIds: {for (final a in (j['area_ids'] as List? ?? const [])) (a as num).toInt()},
    baseAreaId: (j['base_area_id'] as num).toInt(),
    places: [for (final p in (j['places'] as List? ?? const [])) ProPlace.fromJson(Map<String, Object?>.from(p as Map))],
    status: j['status'] as String,
    note: j['note'] as String?,
    adminNote: j['admin_note'] as String?,
    createdAt: DateTime.parse(j['created_at'] as String),
  );

  final String id;
  final Set<int> areaIds;
  final int baseAreaId;
  final List<ProPlace> places;

  /// pending, approved or rejected.
  final String status;
  final String? note;
  final String? adminNote;
  final DateTime createdAt;

  bool get isPending => status == 'pending';
}

/// The pro's own editable profile (bio, skills, areas, documents).
@immutable
class ProSetup {
  const ProSetup({
    this.bio,
    this.experienceYears = 0,
    this.warrantyPolicy,
    this.categoryIds = const {},
    this.serviceIds = const {},
    this.areaIds = const {},
    this.places = const [],
    this.baseAreaId,
    this.approved = false,
    this.avatarUrl,
    this.latestAreaRequest,
    this.documents = const {},
    this.badges = const [],
  });
  final String? bio;
  final int experienceYears;
  final String? warrantyPolicy;
  final Set<int> categoryIds;

  /// Specific services the pro picked. A trade with none picked means the pro
  /// does every service in it.
  final Set<int> serviceIds;
  final Set<int> areaIds;

  /// Places the pro covers; [areaIds] are their service areas. Pros set up
  /// before places existed have none (their areas stand in for them).
  final List<ProPlace> places;
  final int? baseAreaId;

  /// Verified pros change their areas through [AreaChangeRequest]s.
  final bool approved;
  final String? avatarUrl;
  final AreaChangeRequest? latestAreaRequest;

  /// doc_type -> storage path.
  final Map<String, String> documents;
  final List<VerificationBadge> badges;
}

/// Verification documents, in upload order. [required] ones are needed to
/// submit (the SQL submit_verification() checks the same three).
enum DocumentType {
  citizenshipFront('citizenship_front', required: true),
  citizenshipBack('citizenship_back', required: true),
  tradeCertificate('trade_certificate'),
  policeClearance('police_clearance'),
  selfie('selfie', required: true);

  const DocumentType(this.code, {this.required = false});
  final String code;
  final bool required;
}
