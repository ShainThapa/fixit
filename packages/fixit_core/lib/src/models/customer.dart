// Read models for the customer app. They are filled from the JSON returned
// by the database functions in 20261123000010_customer_flows.sql (one call
// per screen), so they are plain classes with hand-written fromJson.
import 'package:flutter/foundation.dart';

import 'booking_status.dart';
import 'enums.dart';

typedef Json = Map<String, dynamic>;

DateTime? _dt(Object? v) => v == null ? null : DateTime.parse(v as String).toLocal();
int _int(Object? v) => v == null ? 0 : (v as num).toInt();
double _dbl(Object? v) => v == null ? 0 : (v as num).toDouble();
List<String> _strings(Object? v) => v == null ? const [] : List<String>.from(v as List);
List<Json> _list(Object? v) => v == null ? const [] : List<Json>.from(v as List);

/// Picks the Nepali text when the app is in Nepali and one exists.
String localized(String en, String? ne, String languageCode) =>
    languageCode == 'ne' && ne != null && ne.isNotEmpty ? ne : en;

enum PaymentMethod {
  cash,
  esewa,
  khalti;

  static PaymentMethod parse(Object? v) => values.asNameMap()[v] ?? cash;
}

BookingStatus parseBookingStatus(Object? v) => switch (v) {
  'awaiting_dispatch' => BookingStatus.awaitingDispatch,
  'on_the_way' => BookingStatus.onTheWay,
  'in_progress' => BookingStatus.inProgress,
  'cancelled_by_customer' => BookingStatus.cancelledByCustomer,
  'cancelled_by_pro' => BookingStatus.cancelledByPro,
  final String s => BookingStatus.values.asNameMap()[s] ?? BookingStatus.requested,
  _ => BookingStatus.requested,
};

// ---------------------------------------------------------------- pros ------

enum BadgeType {
  idVerified,
  tradeCertified,
  policeCleared,
  backgroundChecked;

  static BadgeType? parse(Object? v) => switch (v) {
    'id_verified' => idVerified,
    'trade_certified' => tradeCertified,
    'police_cleared' => policeCleared,
    'background_checked' => backgroundChecked,
    _ => null,
  };
}

@immutable
class VerificationBadge {
  const VerificationBadge({required this.type, this.checkedAt, this.referenceNo});
  final BadgeType type;
  final DateTime? checkedAt;
  final String? referenceNo;
}

/// What a customer sees about a professional on a card.
@immutable
class ProCard {
  const ProCard({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.proType = ProType.independent,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.jobsCompleted = 0,
    this.experienceYears = 0,
    this.badges = const [],
    this.distanceKm,
    this.baseArea,
  });

  factory ProCard.fromJson(Json j) => ProCard(
    id: j['id'] as String,
    fullName: (j['full_name'] as String?) ?? '',
    avatarUrl: j['avatar_url'] as String?,
    proType: j['pro_type'] == 'fixit_team' ? ProType.fixitTeam : ProType.independent,
    ratingAvg: _dbl(j['rating_avg']),
    ratingCount: _int(j['rating_count']),
    jobsCompleted: _int(j['jobs_completed']),
    experienceYears: _int(j['experience_years']),
    distanceKm: j['distance_km'] == null ? null : _dbl(j['distance_km']),
    baseArea: j['base_lat'] == null ? null : GeoPoint(_dbl(j['base_lat']), _dbl(j['base_lng'])),
    badges: [
      // available_pros returns badge names; pro_card returns objects.
      for (final b in (j['badges'] as List? ?? const []))
        if (b is String && BadgeType.parse(b) != null)
          VerificationBadge(type: BadgeType.parse(b)!)
        else if (b is Map && BadgeType.parse(b['badge']) != null)
          VerificationBadge(
            type: BadgeType.parse(b['badge'])!,
            checkedAt: _dt(b['checked_at']),
            referenceNo: b['reference_no'] as String?,
          ),
    ],
  );

  final String id;
  final String fullName;
  final String? avatarUrl;
  final ProType proType;
  final double ratingAvg;
  final int ratingCount;
  final int jobsCompleted;
  final int experienceYears;
  final List<VerificationBadge> badges;
  final double? distanceKm;

  /// Centre of the pro's base area (approximate, never their home).
  final GeoPoint? baseArea;

  bool get isFixitTeam => proType == ProType.fixitTeam;
  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
  String get initials =>
      fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();
}

@immutable
class Review {
  const Review({
    required this.rating,
    this.tags = const [],
    this.body,
    this.createdAt,
    this.reviewer = '',
    this.serviceName = '',
    this.serviceNameNe,
    this.verified = false,
  });

  factory Review.fromJson(Json j) => Review(
    rating: _int(j['rating']),
    tags: _strings(j['tags']),
    body: j['body'] as String?,
    createdAt: _dt(j['created_at']),
    reviewer: (j['reviewer'] as String?) ?? '',
    serviceName: (j['service_name'] as String?) ?? '',
    serviceNameNe: j['service_name_ne'] as String?,
    verified: j['verified'] == true,
  );

  final int rating;
  final List<String> tags;
  final String? body;
  final DateTime? createdAt;
  final String reviewer;
  final String serviceName;
  final String? serviceNameNe;
  final bool verified;
}

/// The full profile shown before choosing a professional.
@immutable
class ProProfile {
  const ProProfile({
    required this.card,
    this.bio,
    this.warrantyPolicy,
    this.acceptanceRate = 0,
    this.skills = const [],
    this.areas = const [],
    this.reviews = const [],
  });

  factory ProProfile.fromJson(Json j) => ProProfile(
    card: ProCard.fromJson(j),
    bio: j['bio'] as String?,
    warrantyPolicy: j['warranty_policy'] as String?,
    acceptanceRate: _dbl(j['acceptance_rate']),
    skills: [for (final s in _list(j['skills'])) (s['name'] as String, s['name_ne'] as String?)],
    areas: [for (final a in _list(j['areas'])) (a['name'] as String, a['name_ne'] as String?)],
    reviews: _list(j['reviews']).map(Review.fromJson).toList(),
  );

  final ProCard card;
  final String? bio;
  final String? warrantyPolicy;
  final double acceptanceRate;
  final List<(String, String?)> skills;
  final List<(String, String?)> areas;
  final List<Review> reviews;
}

// ------------------------------------------------------------- booking ------

/// A bookable time window and how many independent pros are free then.
@immutable
class TimeSlot {
  const TimeSlot({required this.start, required this.end, this.proCount = 0, this.teamAvailable = false});

  factory TimeSlot.fromJson(Json j) => TimeSlot(
    start: _dt(j['slot_start'])!,
    end: _dt(j['slot_end'])!,
    proCount: _int(j['pro_count']),
    teamAvailable: j['team_available'] == true,
  );

  final DateTime start;
  final DateTime end;
  final int proCount;
  final bool teamAvailable;

  bool get bookable => proCount > 0 || teamAvailable;
}

/// Everything the customer chose in the booking flow.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.serviceId,
    required this.addressId,
    required this.asap,
    this.start,
    this.urgent = false,
    this.chips = const [],
    this.description = '',
    this.payment = PaymentMethod.cash,
    this.proId,
    this.useFixitTeam = false,
    this.voucherId,
  });

  final int serviceId;
  final String addressId;
  final bool asap;
  final DateTime? start;
  final bool urgent;
  final List<String> chips;
  final String description;
  final PaymentMethod payment;
  final String? proId;
  final bool useFixitTeam;
  final String? voucherId;
}

@immutable
class BookingCreated {
  const BookingCreated({
    required this.id,
    required this.ref,
    required this.status,
    required this.fixitTeam,
    required this.start,
  });

  factory BookingCreated.fromJson(Json j) => BookingCreated(
    id: j['id'] as String,
    ref: j['ref'] as String,
    status: parseBookingStatus(j['status']),
    fixitTeam: j['fulfilment_type'] == 'fixit_team',
    start: _dt(j['scheduled_start'])!,
  );

  final String id;
  final String ref;
  final BookingStatus status;
  final bool fixitTeam;
  final DateTime start;
}

@immutable
class BookingEvent {
  const BookingEvent({required this.to, this.from, this.note, required this.at});
  factory BookingEvent.fromJson(Json j) => BookingEvent(
    to: parseBookingStatus(j['to_status']),
    from: j['from_status'] == null ? null : parseBookingStatus(j['from_status']),
    note: j['note'] as String?,
    at: _dt(j['created_at'])!,
  );
  final BookingStatus to;
  final BookingStatus? from;
  final String? note;
  final DateTime at;
}

@immutable
class SnapshotAddress {
  const SnapshotAddress({required this.district, required this.wardTole, required this.landmark, this.lat, this.lng});
  factory SnapshotAddress.fromJson(Json j) => SnapshotAddress(
    district: District.values.asNameMap()[j['district']] ?? District.kathmandu,
    wardTole: (j['ward_tole'] as String?) ?? '',
    landmark: (j['landmark'] as String?) ?? '',
    lat: j['lat'] == null ? null : _dbl(j['lat']),
    lng: j['lng'] == null ? null : _dbl(j['lng']),
  );
  final District district;
  final String wardTole;
  final String landmark;
  final double? lat;
  final double? lng;
}

@immutable
class GeoPoint {
  const GeoPoint(this.lat, this.lng, {this.updatedAt});
  final double lat;
  final double lng;
  final DateTime? updatedAt;
}

/// A booking as the customer sees it. List rows fill the first group of
/// fields; the detail call also fills address, events, location, etc.
@immutable
class Booking {
  const Booking({
    required this.id,
    required this.ref,
    required this.status,
    required this.serviceId,
    required this.serviceName,
    this.serviceNameNe,
    required this.categoryId,
    required this.categoryIcon,
    required this.categoryName,
    this.categoryNameNe,
    required this.scheduledStart,
    required this.scheduledEnd,
    this.fixitTeam = false,
    this.urgent = false,
    this.asap = false,
    this.chips = const [],
    this.problemText,
    this.estimatedMin = 0,
    this.estimatedMax = 0,
    this.discount = 0,
    this.payment = PaymentMethod.cash,
    this.cancelReason,
    this.cancellationFee = 0,
    this.areaId = 0,
    this.areaName = '',
    this.areaNameNe,
    this.landmark = '',
    this.pro,
    this.recordId,
    this.recordTotal,
    this.warrantyExpiresAt,
    this.reviewed = false,
    this.createdAt,
    // detail only
    this.address,
    this.proPhone,
    this.events = const [],
    this.photos = const [],
    this.location,
    this.conversationId,
    this.unread = 0,
    this.openDispute = false,
    this.areaCenter,
  });

  factory Booking.fromJson(Json j) => Booking(
    id: j['id'] as String,
    ref: j['ref'] as String,
    status: parseBookingStatus(j['status']),
    serviceId: _int(j['service_id']),
    serviceName: (j['service_name'] as String?) ?? '',
    serviceNameNe: j['service_name_ne'] as String?,
    categoryId: _int(j['category_id']),
    categoryIcon: (j['category_icon'] as String?) ?? '',
    categoryName: (j['category_name'] as String?) ?? '',
    categoryNameNe: j['category_name_ne'] as String?,
    scheduledStart: _dt(j['scheduled_start'])!,
    scheduledEnd: _dt(j['scheduled_end'])!,
    fixitTeam: j['fulfilment_type'] == 'fixit_team',
    urgent: j['urgent'] == true,
    asap: j['asap'] == true,
    chips: _strings(j['problem_chips']),
    problemText: j['problem_text'] as String?,
    estimatedMin: _int(j['estimated_min']),
    estimatedMax: _int(j['estimated_max']),
    discount: _int(j['discount']),
    payment: PaymentMethod.parse(j['payment_method']),
    cancelReason: j['cancel_reason'] as String?,
    cancellationFee: _int(j['cancellation_fee']),
    areaId: _int(j['area_id']),
    areaName: (j['area_name'] as String?) ?? '',
    areaNameNe: j['area_name_ne'] as String?,
    landmark: (j['landmark'] as String?) ?? '',
    pro: j['pro'] == null ? null : ProCard.fromJson(j['pro'] as Json),
    recordId: j['record_id'] as String?,
    recordTotal: j['record_total'] == null ? null : _int(j['record_total']),
    warrantyExpiresAt: _dt(j['warranty_expires_at']),
    reviewed: j['reviewed'] == true,
    createdAt: _dt(j['created_at']),
    address: j['address'] == null ? null : SnapshotAddress.fromJson(j['address'] as Json),
    proPhone: j['pro_phone'] as String?,
    events: _list(j['events']).map(BookingEvent.fromJson).toList(),
    photos: _strings(j['photos']),
    location: j['location'] == null
        ? null
        : GeoPoint(_dbl(j['location']['lat']), _dbl(j['location']['lng']), updatedAt: _dt(j['location']['updated_at'])),
    conversationId: j['conversation_id'] as String?,
    unread: _int(j['unread']),
    openDispute: j['open_dispute'] == true,
    areaCenter: j['area_lat'] == null ? null : GeoPoint(_dbl(j['area_lat']), _dbl(j['area_lng'])),
  );

  final String id;
  final String ref;
  final BookingStatus status;
  final int serviceId;
  final String serviceName;
  final String? serviceNameNe;
  final int categoryId;
  final String categoryIcon;
  final String categoryName;
  final String? categoryNameNe;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final bool fixitTeam;
  final bool urgent;
  final bool asap;
  final List<String> chips;
  final String? problemText;
  final int estimatedMin;
  final int estimatedMax;
  final int discount;
  final PaymentMethod payment;
  final String? cancelReason;
  final int cancellationFee;
  final int areaId;
  final String areaName;
  final String? areaNameNe;
  final String landmark;
  final ProCard? pro;
  final String? recordId;
  final int? recordTotal;
  final DateTime? warrantyExpiresAt;
  final bool reviewed;
  final DateTime? createdAt;
  final SnapshotAddress? address;
  final String? proPhone;
  final List<BookingEvent> events;
  final List<String> photos;
  final GeoPoint? location;
  final String? conversationId;
  final int unread;
  final bool openDispute;
  final GeoPoint? areaCenter;

  /// Which tab of "My Bookings" this booking belongs to.
  BookingTab get tab => switch (status) {
    BookingStatus.onTheWay || BookingStatus.arrived || BookingStatus.inProgress => BookingTab.active,
    BookingStatus.requested ||
    BookingStatus.awaitingDispatch ||
    BookingStatus.accepted ||
    BookingStatus.rejected ||
    BookingStatus.expired ||
    BookingStatus.cancelledByPro => BookingTab.upcoming,
    BookingStatus.completed || BookingStatus.closed || BookingStatus.disputed => BookingTab.past,
    BookingStatus.cancelledByCustomer => BookingTab.cancelled,
  };

  bool get canCancel => status.canTransitionTo(BookingStatus.cancelledByCustomer);

  /// Cancelling is free until a professional accepts.
  bool get cancelHasFee => status == BookingStatus.accepted;

  bool get canReschedule =>
      const {BookingStatus.requested, BookingStatus.awaitingDispatch, BookingStatus.accepted}.contains(status);

  bool get canTrack => status == BookingStatus.onTheWay;

  bool get canReview =>
      (status == BookingStatus.completed || status == BookingStatus.closed) && !reviewed && pro != null;

  bool get canChat => conversationId != null && pro != null;

  bool get canReport =>
      !openDispute &&
      const {
        BookingStatus.accepted,
        BookingStatus.onTheWay,
        BookingStatus.arrived,
        BookingStatus.inProgress,
        BookingStatus.completed,
        BookingStatus.closed,
      }.contains(status);
}

enum BookingTab { active, upcoming, past, cancelled }

// -------------------------------------------------------------- records -----

enum ClaimStatus {
  submitted,
  accepted,
  revisitScheduled,
  resolved,
  rejected,
  escalated;

  static ClaimStatus parse(Object? v) => switch (v) {
    'revisit_scheduled' => revisitScheduled,
    final String s => values.asNameMap()[s] ?? submitted,
    _ => submitted,
  };

  bool get isOpen => this != resolved && this != rejected;
}

@immutable
class WarrantyClaim {
  const WarrantyClaim({
    required this.id,
    required this.status,
    required this.description,
    this.preferredStart,
    this.rejectReason,
    this.respondBy,
    this.createdAt,
    this.updatedAt,
  });
  factory WarrantyClaim.fromJson(Json j) => WarrantyClaim(
    id: j['id'] as String,
    status: ClaimStatus.parse(j['status']),
    description: (j['description'] as String?) ?? '',
    preferredStart: _dt(j['preferred_start']),
    rejectReason: j['reject_reason'] as String?,
    respondBy: _dt(j['respond_by']),
    createdAt: _dt(j['created_at']),
    updatedAt: _dt(j['updated_at']),
  );
  final String id;
  final ClaimStatus status;
  final String description;
  final DateTime? preferredStart;
  final String? rejectReason;
  final DateTime? respondBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

@immutable
class RecordPart {
  const RecordPart({required this.name, required this.qty, required this.unitPrice});
  final String name;
  final int qty;
  final int unitPrice;
  int get total => qty * unitPrice;
}

/// A completed job's digital service record: invoice, scope and warranty.
@immutable
class ServiceRecord {
  const ServiceRecord({
    required this.id,
    required this.bookingId,
    required this.bookingRef,
    required this.invoiceNo,
    required this.serviceId,
    required this.serviceName,
    this.serviceNameNe,
    required this.categoryId,
    required this.categoryIcon,
    required this.categoryName,
    this.categoryNameNe,
    required this.pro,
    required this.completedAt,
    required this.warrantyExpiresAt,
    this.warrantyDays = 0,
    this.warrantyByFixit = false,
    this.scopeChips = const [],
    this.scopeText,
    this.labourCharge = 0,
    this.visitCharge = 0,
    this.partsTotal = 0,
    this.discount = 0,
    required this.total,
    this.proNotes,
    this.payment = PaymentMethod.cash,
    this.parts = const [],
    this.photos = const [],
    this.claims = const [],
    this.address,
    this.reviewed = false,
  });

  factory ServiceRecord.fromJson(Json j) => ServiceRecord(
    id: j['id'] as String,
    bookingId: j['booking_id'] as String,
    bookingRef: (j['booking_ref'] as String?) ?? '',
    invoiceNo: j['invoice_no'] as String,
    serviceId: _int(j['service_id']),
    serviceName: (j['service_name'] as String?) ?? '',
    serviceNameNe: j['service_name_ne'] as String?,
    categoryId: _int(j['category_id']),
    categoryIcon: (j['category_icon'] as String?) ?? '',
    categoryName: (j['category_name'] as String?) ?? '',
    categoryNameNe: j['category_name_ne'] as String?,
    pro: ProCard.fromJson(j['pro'] as Json),
    completedAt: _dt(j['completed_at'])!,
    warrantyExpiresAt: _dt(j['warranty_expires_at'])!,
    warrantyDays: _int(j['warranty_days']),
    warrantyByFixit: j['warranty_by_fixit'] == true,
    scopeChips: _strings(j['scope_chips']),
    scopeText: j['scope_text'] as String?,
    labourCharge: _int(j['labour_charge']),
    visitCharge: _int(j['visit_charge']),
    partsTotal: _int(j['parts_total']),
    discount: _int(j['discount']),
    total: _int(j['total']),
    proNotes: j['pro_notes'] as String?,
    payment: PaymentMethod.parse(j['payment_method']),
    parts: [
      for (final p in _list(j['parts']))
        RecordPart(name: p['name'] as String, qty: _int(p['qty']), unitPrice: _int(p['unit_price'])),
    ],
    photos: [for (final p in _list(j['photos'])) (kind: p['kind'] as String, path: p['path'] as String)],
    claims: _list(j['claims']).map(WarrantyClaim.fromJson).toList(),
    address: j['address'] == null ? null : SnapshotAddress.fromJson(j['address'] as Json),
    reviewed: j['reviewed'] == true,
  );

  final String id;
  final String bookingId;
  final String bookingRef;
  final String invoiceNo;
  final int serviceId;
  final String serviceName;
  final String? serviceNameNe;
  final int categoryId;
  final String categoryIcon;
  final String categoryName;
  final String? categoryNameNe;
  final ProCard pro;
  final DateTime completedAt;
  final DateTime warrantyExpiresAt;
  final int warrantyDays;
  final bool warrantyByFixit;
  final List<String> scopeChips;
  final String? scopeText;
  final int labourCharge;
  final int visitCharge;
  final int partsTotal;
  final int discount;
  final int total;
  final String? proNotes;
  final PaymentMethod payment;
  final List<RecordPart> parts;
  final List<({String kind, String path})> photos;
  final List<WarrantyClaim> claims;
  final SnapshotAddress? address;
  final bool reviewed;

  bool warrantyActive(DateTime now) => warrantyExpiresAt.isAfter(now);

  /// Whole days left (rounded up), 0 once expired.
  int warrantyDaysLeft(DateTime now) {
    final left = warrantyExpiresAt.difference(now);
    if (left.isNegative) return 0;
    return (left.inMinutes / (24 * 60)).ceil();
  }

  WarrantyClaim? get openClaim => claims.where((c) => c.status.isOpen).firstOrNull;

  bool canClaim(DateTime now) => warrantyActive(now) && openClaim == null;
}

@immutable
class HouseholdHistory {
  const HouseholdHistory({this.years = const [], this.categories = const [], this.suggestions = const []});

  factory HouseholdHistory.fromJson(Json j) => HouseholdHistory(
    years: [for (final y in _list(j['years'])) (year: _int(y['year']), total: _int(y['total']), jobs: _int(y['jobs']))],
    categories: [
      for (final c in _list(j['categories']))
        (
          categoryId: _int(c['category_id']),
          name: c['name'] as String,
          nameNe: c['name_ne'] as String?,
          icon: (c['icon'] as String?) ?? '',
          jobs: _int(c['jobs']),
          total: _int(c['total']),
        ),
    ],
    suggestions: [
      for (final s in _list(j['suggestions']))
        MaintenanceSuggestion(
          serviceId: _int(s['service_id']),
          categoryId: _int(s['category_id']),
          serviceName: s['service_name'] as String,
          serviceNameNe: s['service_name_ne'] as String?,
          lastDone: _dt(s['last_done'])!,
          dueAt: _dt(s['due_at'])!,
          intervalMonths: _int(s['interval_months']),
        ),
    ],
  );

  final List<({int year, int total, int jobs})> years;
  final List<({int categoryId, String name, String? nameNe, String icon, int jobs, int total})> categories;
  final List<MaintenanceSuggestion> suggestions;
}

@immutable
class MaintenanceSuggestion {
  const MaintenanceSuggestion({
    required this.serviceId,
    required this.categoryId,
    required this.serviceName,
    this.serviceNameNe,
    required this.lastDone,
    required this.dueAt,
    required this.intervalMonths,
  });
  final int serviceId;
  final int categoryId;
  final String serviceName;
  final String? serviceNameNe;
  final DateTime lastDone;
  final DateTime dueAt;
  final int intervalMonths;

  /// Whole months since the job was last done.
  int monthsAgo(DateTime now) =>
      (now.year - lastDone.year) * 12 + now.month - lastDone.month - (now.day < lastDone.day ? 1 : 0);
}

// ---------------------------------------------------------------- store -----

@immutable
class ProductCategory {
  const ProductCategory({required this.id, required this.name, this.nameNe});
  factory ProductCategory.fromJson(Json j) =>
      ProductCategory(id: _int(j['id']), name: j['name'] as String, nameNe: j['name_ne'] as String?);
  final int id;
  final String name;
  final String? nameNe;
}

@immutable
class Product {
  const Product({
    required this.id,
    required this.categoryId,
    required this.name,
    this.nameNe,
    this.description,
    this.imageUrl,
    required this.price,
    this.stock = 0,
    this.lowStockAt = 5,
  });

  factory Product.fromJson(Json j) => Product(
    id: j['id'] as String,
    categoryId: _int(j['category_id']),
    name: j['name'] as String,
    nameNe: j['name_ne'] as String?,
    description: j['description'] as String?,
    imageUrl: j['image_url'] as String?,
    price: _int(j['price']),
    stock: _int(j['stock']),
    lowStockAt: _int(j['low_stock_at'] ?? 5),
  );

  final String id;
  final int categoryId;
  final String name;
  final String? nameNe;
  final String? description;
  final String? imageUrl;
  final int price;
  final int stock;
  final int lowStockAt;

  bool get inStock => stock > 0;
  bool get lowStock => stock > 0 && stock <= lowStockAt;
}

@immutable
class CartLine {
  const CartLine({required this.product, required this.qty});
  final Product product;
  final int qty;
  int get total => product.price * qty;
  CartLine copyWith({int? qty}) => CartLine(product: product, qty: qty ?? this.qty);
}

enum OrderStatus {
  placed,
  packed,
  outForDelivery,
  delivered,
  cancelled;

  static OrderStatus parse(Object? v) => v == 'out_for_delivery' ? outForDelivery : values.asNameMap()[v] ?? placed;
}

@immutable
class OrderItem {
  const OrderItem({required this.productId, required this.name, required this.qty, required this.unitPrice});
  final String productId;
  final String name;
  final int qty;
  final int unitPrice;
}

@immutable
class StoreOrder {
  const StoreOrder({
    required this.id,
    required this.ref,
    required this.status,
    required this.payment,
    required this.subtotal,
    required this.total,
    this.discount = 0,
    this.pointsRedeemed = 0,
    this.deliveryFee = 0,
    this.items = const [],
    required this.createdAt,
    this.deliveredAt,
    this.bookingRef,
    this.promoCode,
    this.addressLine,
  });

  factory StoreOrder.fromJson(Json j) => StoreOrder(
    id: j['id'] as String,
    ref: j['ref'] as String,
    status: OrderStatus.parse(j['status']),
    payment: PaymentMethod.parse(j['payment_method']),
    subtotal: _int(j['subtotal']),
    total: _int(j['total']),
    discount: _int(j['discount']),
    pointsRedeemed: _int(j['points_redeemed']),
    deliveryFee: _int(j['delivery_fee']),
    items: [
      for (final i in _list(j['items']))
        OrderItem(
          productId: i['product_id'] as String,
          name: i['name'] as String,
          qty: _int(i['qty']),
          unitPrice: _int(i['unit_price']),
        ),
    ],
    createdAt: _dt(j['created_at'])!,
    deliveredAt: _dt(j['delivered_at']),
    bookingRef: j['booking_ref'] as String?,
    promoCode: j['promo_code'] as String?,
    addressLine: j['address'] == null ? null : '${j['address']['ward_tole']} · ${j['address']['landmark']}',
  );

  final String id;
  final String ref;
  final OrderStatus status;
  final PaymentMethod payment;
  final int subtotal;
  final int total;
  final int discount;
  final int pointsRedeemed;
  final int deliveryFee;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final String? bookingRef;
  final String? promoCode;
  final String? addressLine;

  int get itemCount => items.fold(0, (n, i) => n + i.qty);
  bool get isOpen => status != OrderStatus.delivered && status != OrderStatus.cancelled;
}

@immutable
class PromoCode {
  const PromoCode({required this.code, required this.percent, required this.amount, this.maxDiscount});
  factory PromoCode.fromJson(Json j) => PromoCode(
    code: j['code'] as String,
    percent: j['kind'] == 'percent',
    amount: _int(j['amount']),
    maxDiscount: j['max_discount'] == null ? null : _int(j['max_discount']),
  );
  final String code;
  final bool percent;
  final int amount;
  final int? maxDiscount;

  /// Same maths as place_order() in SQL; the server's number is final.
  int discountFor(int subtotal) {
    var d = percent ? subtotal * amount ~/ 100 : amount;
    if (maxDiscount != null && d > maxDiscount!) d = maxDiscount!;
    return d > subtotal ? subtotal : d;
  }
}

// -------------------------------------------------------------- rewards -----

enum RewardTier { bronze, silver, gold }

@immutable
class LedgerEntry {
  const LedgerEntry({required this.points, required this.reason, required this.at, this.bookingId});
  factory LedgerEntry.fromJson(Json j) => LedgerEntry(
    points: _int(j['points']),
    reason: j['reason'] as String,
    at: _dt(j['created_at'])!,
    bookingId: j['booking_id'] as String?,
  );
  final int points;
  final String reason;
  final DateTime at;
  final String? bookingId;
}

@immutable
class RewardRule {
  const RewardRule({required this.key, required this.points, this.perAmount});
  factory RewardRule.fromJson(Json j) => RewardRule(
    key: j['key'] as String,
    points: _int(j['points']),
    perAmount: j['per_amount'] == null ? null : _int(j['per_amount']),
  );
  final String key;
  final int points;
  final int? perAmount;
}

/// Balance and tier, worked out from the ledger and the admin's rules.
@immutable
class RewardsSummary {
  const RewardsSummary({required this.ledger, required this.rules});

  final List<LedgerEntry> ledger;
  final List<RewardRule> rules;

  int get balance => ledger.fold(0, (s, e) => s + e.points);

  /// Tiers follow lifetime points earned, so spending never drops a tier.
  int get lifetimeEarned => ledger.where((e) => e.points > 0).fold(0, (s, e) => s + e.points);

  int rule(String key, int fallback) => rules.where((r) => r.key == key).firstOrNull?.points ?? fallback;

  int get silverAt => rule('tier_silver', 500);
  int get goldAt => rule('tier_gold', 1500);

  RewardTier get tier => lifetimeEarned >= goldAt
      ? RewardTier.gold
      : lifetimeEarned >= silverAt
      ? RewardTier.silver
      : RewardTier.bronze;

  RewardTier? get nextTier => switch (tier) {
    RewardTier.bronze => RewardTier.silver,
    RewardTier.silver => RewardTier.gold,
    RewardTier.gold => null,
  };

  int get nextTierAt => tier == RewardTier.bronze ? silverAt : goldAt;

  int get pointsToNextTier => nextTier == null ? 0 : (nextTierAt - lifetimeEarned).clamp(0, nextTierAt);

  /// 0..1 progress from the current tier to the next.
  double get tierProgress {
    if (nextTier == null) return 1;
    final from = tier == RewardTier.bronze ? 0 : silverAt;
    return ((lifetimeEarned - from) / (nextTierAt - from)).clamp(0, 1).toDouble();
  }
}

@immutable
class RewardItem {
  const RewardItem({
    required this.id,
    required this.kind,
    required this.title,
    this.titleNe,
    this.description,
    this.descriptionNe,
    required this.value,
    required this.pointsCost,
    this.categoryId,
    this.minTier,
  });
  factory RewardItem.fromJson(Json j) => RewardItem(
    id: _int(j['id']),
    kind: j['kind'] as String,
    title: j['title'] as String,
    titleNe: j['title_ne'] as String?,
    description: j['description'] as String?,
    descriptionNe: j['description_ne'] as String?,
    value: _int(j['value']),
    pointsCost: _int(j['points_cost']),
    categoryId: j['category_id'] == null ? null : _int(j['category_id']),
    minTier: switch (j['min_tier']) {
      'silver' => RewardTier.silver,
      'gold' => RewardTier.gold,
      _ => null,
    },
  );
  final int id;
  final String kind; // booking | store
  final String title;
  final String? titleNe;
  final String? description;
  final String? descriptionNe;
  final int value;
  final int pointsCost;
  final int? categoryId;
  final RewardTier? minTier;

  bool unlockedFor(RewardTier tier) => minTier == null || tier.index >= minTier!.index;
}

/// The one-time welcome offer for new customers.
@immutable
class WelcomeOffer {
  const WelcomeOffer({
    this.value = 0,
    this.endsAt,
    this.eligible = false,
    this.voucherId,
    this.voucherExpiresAt,
    this.used = false,
  });
  factory WelcomeOffer.fromJson(Json j) => WelcomeOffer(
    value: _int(j['value']),
    endsAt: _dt(j['ends_at']),
    eligible: j['eligible'] == true,
    voucherId: j['voucher_id'] as String?,
    voucherExpiresAt: _dt(j['voucher_expires_at']),
    used: j['used'] == true,
  );

  final int value;

  /// Last moment to redeem it (a week after joining).
  final DateTime? endsAt;

  /// Can redeem now: a customer, within the week, not redeemed yet.
  final bool eligible;
  final String? voucherId;
  final DateTime? voucherExpiresAt;
  final bool used;

  /// Redeemed, still unused and not expired.
  bool readyToUse(DateTime now) => voucherId != null && !used && (voucherExpiresAt?.isAfter(now) ?? false);
}

@immutable
class Voucher {
  const Voucher({
    required this.id,
    required this.code,
    required this.kind,
    required this.value,
    this.categoryId,
    required this.expiresAt,
    this.usedAt,
    this.fullValue = false,
  });
  factory Voucher.fromJson(Json j) => Voucher(
    id: j['id'] as String,
    code: j['code'] as String,
    kind: j['kind'] as String,
    value: _int(j['value']),
    categoryId: j['category_id'] == null ? null : _int(j['category_id']),
    expiresAt: _dt(j['expires_at'])!,
    usedAt: _dt(j['used_at']),
    fullValue: j['full_value'] == true,
  );
  final String id;
  final String code;
  final String kind;
  final int value;
  final int? categoryId;
  final DateTime expiresAt;
  final DateTime? usedAt;

  /// The welcome offer: covers the final bill up to [value], and the whole
  /// voucher is used even when the job costs less.
  final bool fullValue;

  /// How much comes off a booking whose estimate starts at [priceMin].
  int discountFor(int priceMin) => fullValue ? value : (value > priceMin ? priceMin : value);

  bool usable(DateTime now) => usedAt == null && expiresAt.isAfter(now);
  bool fitsBooking(int categoryId) => kind == 'booking' && (this.categoryId == null || this.categoryId == categoryId);
}

// ------------------------------------------------------ chat & notifs -------

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    this.body,
    this.photoPath,
    required this.createdAt,
    this.readAt,
  });
  factory ChatMessage.fromJson(Json j) => ChatMessage(
    id: _int(j['id']),
    senderId: j['sender_id'] as String,
    body: j['body'] as String?,
    photoPath: j['photo_path'] as String?,
    createdAt: _dt(j['created_at'])!,
    readAt: _dt(j['read_at']),
  );
  final int id;
  final String senderId;
  final String? body;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime? readAt;
}

@immutable
class Conversation {
  const Conversation({required this.id, required this.bookingId, this.closedAt});
  factory Conversation.fromJson(Json j) =>
      Conversation(id: j['id'] as String, bookingId: j['booking_id'] as String, closedAt: _dt(j['closed_at']));
  final String id;
  final String bookingId;
  final DateTime? closedAt;
  bool get readOnly => closedAt != null;
}

@immutable
class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.data = const {},
  });
  factory AppNotification.fromJson(Json j) => AppNotification(
    id: _int(j['id']),
    kind: j['kind'] as String,
    title: j['title'] as String,
    body: j['body'] as String,
    createdAt: _dt(j['created_at'])!,
    readAt: _dt(j['read_at']),
    data: Map<String, dynamic>.from((j['data'] as Map?) ?? const {}),
  );
  final int id;
  final String kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;
  final Json data;
  bool get unread => readAt == null;
}

@immutable
class Faq {
  const Faq({required this.question, this.questionNe, required this.answer, this.answerNe});
  factory Faq.fromJson(Json j) => Faq(
    question: j['question'] as String,
    questionNe: j['question_ne'] as String?,
    answer: j['answer'] as String,
    answerNe: j['answer_ne'] as String?,
  );
  final String question;
  final String? questionNe;
  final String answer;
  final String? answerNe;
}

/// Editable profile fields and preferences.
@immutable
class NotificationPrefs {
  const NotificationPrefs({this.bookings = true, this.warranty = true, this.promotions = true});
  factory NotificationPrefs.fromJson(Json? j) => NotificationPrefs(
    bookings: j?['bookings'] != false,
    warranty: j?['warranty'] != false,
    promotions: j?['promotions'] != false,
  );
  final bool bookings;
  final bool warranty;
  final bool promotions;
  Json toJson() => {'bookings': bookings, 'warranty': warranty, 'promotions': promotions};
  NotificationPrefs copyWith({bool? bookings, bool? warranty, bool? promotions}) => NotificationPrefs(
    bookings: bookings ?? this.bookings,
    warranty: warranty ?? this.warranty,
    promotions: promotions ?? this.promotions,
  );
}

@immutable
class AccountDetails {
  const AccountDetails({
    this.email,
    this.preferredPayment = PaymentMethod.cash,
    this.prefs = const NotificationPrefs(),
    this.referralCode,
  });
  final String? email;
  final PaymentMethod preferredPayment;
  final NotificationPrefs prefs;
  final String? referralCode;
}

/// A photo picked on the device, ready to upload.
@immutable
class PickedPhoto {
  const PickedPhoto({required this.name, required this.bytes});
  final String name;
  final Uint8List bytes;
}
