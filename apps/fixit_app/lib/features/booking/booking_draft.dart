import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the customer has chosen so far in the booking flow. Kept in memory
/// only; each step reads and updates it.
class BookingDraft {
  const BookingDraft({
    this.service,
    this.chips = const [],
    this.description = '',
    this.photos = const [],
    this.urgent = false,
    this.asap = false,
    this.slot,
    this.proId,
    this.proName,
    this.useFixitTeam = false,
    this.addressId,
    this.payment,
    this.voucherId,
  });

  final Service? service;
  final List<String> chips;
  final String description;
  final List<PickedPhoto> photos;
  final bool urgent;
  final bool asap;
  final TimeSlot? slot;

  /// Null with useFixitTeam false = "Let Fixit choose the best match".
  final String? proId;
  final String? proName;
  final bool useFixitTeam;
  final String? addressId;
  final PaymentMethod? payment;
  final String? voucherId;

  /// Start/end used to look up professionals: ASAP is the next two hours
  /// starting about an hour from now (same rule as create_booking in SQL).
  (DateTime, DateTime)? window(DateTime now) {
    if (asap) {
      final base = DateTime(now.year, now.month, now.day, now.hour).add(const Duration(hours: 1));
      final start = base.add(Duration(minutes: ((now.minute / 15).ceil() * 15)));
      return (start, start.add(const Duration(hours: 2)));
    }
    if (slot == null) return null;
    return (slot!.start, slot!.end);
  }

  bool get hasTime => asap || slot != null;

  BookingDraft copyWith({
    Service? service,
    List<String>? chips,
    String? description,
    List<PickedPhoto>? photos,
    bool? urgent,
    bool? asap,
    TimeSlot? Function()? slot,
    String? Function()? proId,
    String? Function()? proName,
    bool? useFixitTeam,
    String? addressId,
    PaymentMethod? payment,
    String? Function()? voucherId,
  }) => BookingDraft(
    service: service ?? this.service,
    chips: chips ?? this.chips,
    description: description ?? this.description,
    photos: photos ?? this.photos,
    urgent: urgent ?? this.urgent,
    asap: asap ?? this.asap,
    slot: slot != null ? slot() : this.slot,
    proId: proId != null ? proId() : this.proId,
    proName: proName != null ? proName() : this.proName,
    useFixitTeam: useFixitTeam ?? this.useFixitTeam,
    addressId: addressId ?? this.addressId,
    payment: payment ?? this.payment,
    voucherId: voucherId != null ? voucherId() : this.voucherId,
  );
}

class BookingDraftController extends Notifier<BookingDraft> {
  @override
  BookingDraft build() => const BookingDraft();

  /// Starts a fresh draft for [service].
  void start(Service service) => state = BookingDraft(service: service);

  void update(BookingDraft Function(BookingDraft d) change) => state = change(state);

  void reset() => state = const BookingDraft();
}

final bookingDraftProvider = NotifierProvider<BookingDraftController, BookingDraft>(BookingDraftController.new);

/// The address the booking is for: the chosen one, else the default.
final draftAddressProvider = Provider<Address?>((ref) {
  final id = ref.watch(bookingDraftProvider.select((d) => d.addressId));
  final list = ref.watch(myAddressesProvider).value ?? const [];
  return list.where((a) => a.id == id).firstOrNull ?? list.where((a) => a.isDefault).firstOrNull ?? list.firstOrNull;
});
