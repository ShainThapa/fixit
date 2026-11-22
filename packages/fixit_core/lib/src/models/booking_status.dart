import 'package:json_annotation/json_annotation.dart';

/// Booking lifecycle. Mirrors the Postgres `booking_status` enum.
///
/// The allowed transitions below are the same table as the
/// `booking_transition_allowed()` SQL function. The database is the source of
/// truth (a trigger rejects anything else); this copy lets the UI show only
/// actions that will succeed.
enum BookingStatus {
  requested,
  @JsonValue('awaiting_dispatch')
  awaitingDispatch,
  accepted,
  rejected,
  expired,
  @JsonValue('on_the_way')
  onTheWay,
  arrived,
  @JsonValue('in_progress')
  inProgress,
  completed,
  @JsonValue('cancelled_by_customer')
  cancelledByCustomer,
  @JsonValue('cancelled_by_pro')
  cancelledByPro,
  disputed,
  closed;

  static const _transitions = <BookingStatus, Set<BookingStatus>>{
    requested: {accepted, rejected, expired, awaitingDispatch, cancelledByCustomer},
    // Every offer failed: re-offer, hand to Fixit Team, or the customer gives up.
    rejected: {requested, awaitingDispatch, cancelledByCustomer},
    expired: {requested, awaitingDispatch, cancelledByCustomer},
    awaitingDispatch: {accepted, cancelledByCustomer},
    // awaitingDispatch from accepted = no-show / pro cancelled -> Fixit Team.
    accepted: {onTheWay, cancelledByCustomer, cancelledByPro, awaitingDispatch},
    onTheWay: {arrived, cancelledByPro, awaitingDispatch, disputed},
    arrived: {inProgress, disputed},
    inProgress: {completed, disputed},
    completed: {closed, disputed},
    cancelledByPro: {requested, awaitingDispatch},
    disputed: {completed, closed},
    cancelledByCustomer: {},
    closed: {},
  };

  bool canTransitionTo(BookingStatus next) => _transitions[this]!.contains(next);

  bool get isTerminal => _transitions[this]!.isEmpty;

  /// Statuses where the job is underway (shown on the "Active booking" card).
  bool get isActive => const {accepted, onTheWay, arrived, inProgress}.contains(this);
}
