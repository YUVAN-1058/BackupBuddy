// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/mock_data_service.dart';
import '../theme/app_colors.dart';

/// Central UI state container separated cleanly from widgets so Serverpod RPC
/// integration can plug into these methods later without rewriting screens.
class AppState extends ChangeNotifier {
  AppState() {
    _rides = MockDataService.buildInitialRides();
    _bookings = MockDataService.buildInitialBookings(_rides);
    _requests = MockDataService.buildInitialRequests();
    _drivers = List<DriverProfile>.from(MockDataService.drivers);
    _passengers = List<PassengerProfile>.from(MockDataService.passengers);
    _replacements = MockDataService.buildReplacementOptions();
    _groupAllocations = MockDataService.buildGroupRecoveryAllocations();
    _cancellations = MockDataService.buildCancellationHistory();
    _notifications = MockDataService.buildNotifications();
    _emergencyContacts = MockDataService.buildEmergencyContacts();
    _disputes = MockDataService.buildDisputes();
    _ratings = MockDataService.buildRatingHistory();
  }

  // Auth / session state
  bool _splashCompleted = false;
  bool _isAuthenticated = false;
  UserRole _currentRole = UserRole.passenger;
  String _userName = MockDataService.currentPassenger.name;
  String _userEmail = MockDataService.currentPassenger.email;
  String _userPhone = MockDataService.currentPassenger.phone;

  // Preferences
  bool _pushNotifications = true;
  bool _recoveryAlerts = true;
  bool _fareChangeAlerts = true;
  bool _shareLiveLocation = true;
  bool _hidePhoneNumber = true;

  // Recovery banner & active flow flags
  bool _recoveryActive = true;
  CancellationReason? _latestCancellationReason =
      CancellationReason.vehicleBreakdown;
  String _latestCancellationNote =
      'Vehicle breakdown reported near Silk Board. Searching best route matches.';

  // Domain collections
  late List<SharedRide> _rides;
  late List<Booking> _bookings;
  late List<BookingRequest> _requests;
  late List<DriverProfile> _drivers;
  late List<PassengerProfile> _passengers;
  late List<ReplacementDriverOption> _replacements;
  late List<VehicleAllocationGroup> _groupAllocations;
  late List<CancellationEvent> _cancellations;
  late List<NotificationItem> _notifications;
  late List<EmergencyContact> _emergencyContacts;
  late List<DisputeCase> _disputes;
  late List<RatingRecord> _ratings;

  // Getters
  bool get splashCompleted => _splashCompleted;
  bool get isAuthenticated => _isAuthenticated;
  UserRole get currentRole => _currentRole;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;

  bool get pushNotifications => _pushNotifications;
  bool get recoveryAlerts => _recoveryAlerts;
  bool get fareChangeAlerts => _fareChangeAlerts;
  bool get shareLiveLocation => _shareLiveLocation;
  bool get hidePhoneNumber => _hidePhoneNumber;

  bool get recoveryActive => _recoveryActive;
  CancellationReason? get latestCancellationReason => _latestCancellationReason;
  String get latestCancellationNote => _latestCancellationNote;

  List<SharedRide> get rides => List.unmodifiable(_rides);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<BookingRequest> get requests => List.unmodifiable(_requests);
  List<DriverProfile> get drivers => List.unmodifiable(_drivers);
  List<PassengerProfile> get passengers => List.unmodifiable(_passengers);
  List<ReplacementDriverOption> get replacements =>
      List.unmodifiable(_replacements);
  List<VehicleAllocationGroup> get groupAllocations =>
      List.unmodifiable(_groupAllocations);
  List<CancellationEvent> get cancellations =>
      List.unmodifiable(_cancellations);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  List<EmergencyContact> get emergencyContacts =>
      List.unmodifiable(_emergencyContacts);
  List<DisputeCase> get disputes => List.unmodifiable(_disputes);
  List<RatingRecord> get ratings => List.unmodifiable(_ratings);

  DriverProfile get currentDriver => _drivers.first;
  PassengerProfile get currentPassenger => _passengers.first;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get pendingRequestCount =>
      _requests.where((r) => r.status == 'Pending').length;

  int get totalGroupPassengers =>
      _groupAllocations.fold<int>(0, (sum, g) => sum + g.passengers.length);

  int get confirmedGroupPassengers =>
      _groupAllocations.fold<int>(0, (sum, g) => sum + g.acceptedCount);

  bool get isGroupFullyRecovered =>
      totalGroupPassengers > 0 &&
      confirmedGroupPassengers == totalGroupPassengers;

  // --- Auth actions ---
  void completeSplash() {
    if (_splashCompleted) return;
    _splashCompleted = true;
    notifyListeners();
  }

  void signIn({
    required UserRole role,
    String? name,
    String? email,
    String? phone,
  }) {
    _splashCompleted = true;
    _currentRole = role;
    _isAuthenticated = true;
    if (name != null && name.trim().isNotEmpty) _userName = name.trim();
    if (email != null && email.trim().isNotEmpty) _userEmail = email.trim();
    if (phone != null && phone.trim().isNotEmpty) _userPhone = phone.trim();
    if (role == UserRole.driver && (name == null || name.isEmpty)) {
      _userName = currentDriver.name;
      _userEmail = currentDriver.email;
      _userPhone = currentDriver.phone;
    } else if (role == UserRole.admin && (name == null || name.isEmpty)) {
      _userName = 'Aditi Rao (Ops Lead)';
      _userEmail = 'ops.lead@backupbuddy.in';
      _userPhone = '+91 80 4123 9900';
    } else if (role == UserRole.passenger && (name == null || name.isEmpty)) {
      _userName = currentPassenger.name;
      _userEmail = currentPassenger.email;
      _userPhone = currentPassenger.phone;
    }
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _currentRole = role;
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // --- Passenger booking flow ---
  void confirmBooking({
    required SharedRide ride,
    required String pickupName,
    required String dropName,
    required int seats,
    required double distanceKm,
    required double fare,
  }) {
    final bookingId = 'BK-${9100 + _bookings.length}';
    _bookings = [
      Booking(
        id: bookingId,
        ride: ride,
        pickupName: pickupName,
        dropName: dropName,
        seats: seats,
        distanceKm: distanceKm,
        fare: fare,
        status: BookingStatus.upcoming,
        dateLabel: '${ride.dateLabel} · ${ride.departureTime}',
        boardingOtp: ride.boardingOtp,
      ),
      ..._bookings,
    ];

    final idx = _rides.indexWhere((r) => r.id == ride.id);
    if (idx != -1) {
      final updatedSeats = (_rides[idx].availableSeats - seats).clamp(0, 12);
      _rides = List<SharedRide>.from(_rides)
        ..[idx] = _rides[idx].copyWith(availableSeats: updatedSeats);
    }

    _pushNotification(
      category: NotificationCategory.booking,
      title: 'Booking Confirmed · $bookingId',
      body:
          '$pickupName → $dropName ($seats seat${seats > 1 ? 's' : ''}) · ₹${fare.toStringAsFixed(0)}',
    );
    notifyListeners();
  }

  // --- Driver flows ---
  void toggleDriverAvailability(bool value) {
    _drivers = List<DriverProfile>.from(_drivers)
      ..[0] = _drivers[0].copyWith(isAvailable: value);
    notifyListeners();
  }

  void publishRide({
    required String origin,
    required String destination,
    required String dateLabel,
    required String departureTime,
    required int seats,
    required double totalFare,
    required double distanceKm,
    required String routeNotes,
  }) {
    final stops = [
      RouteStop(
        code: 'A',
        name: origin,
        kmFromStart: 0,
        mapPosition: const Offset(0.16, 0.78),
      ),
      RouteStop(
        code: 'B',
        name: 'Midpoint Hub',
        kmFromStart: distanceKm * 0.45,
        mapPosition: const Offset(0.48, 0.50),
      ),
      RouteStop(
        code: 'D',
        name: destination,
        kmFromStart: distanceKm,
        mapPosition: const Offset(0.84, 0.22),
      ),
    ];

    final newRide = SharedRide(
      id: 'RIDE-${1100 + _rides.length}',
      driver: currentDriver,
      origin: origin,
      destination: destination,
      stops: stops,
      departureTime: departureTime,
      dateLabel: dateLabel,
      estimatedMinutes: (distanceKm * 1.5).round().clamp(15, 180),
      totalDistanceKm: distanceKm,
      totalRouteFare: totalFare,
      totalSeats: seats,
      availableSeats: seats,
      extraDetourKm: 0,
      routeOverlapPercent: 100,
      boardingOtp: '5519',
      segments: const [],
    );

    _rides = [newRide, ..._rides];
    _pushNotification(
      category: NotificationCategory.booking,
      title: 'Ride Published · ${newRide.id}',
      body: '$origin → $destination · $seats seats · $routeNotes',
    );
    notifyListeners();
  }

  void respondToBookingRequest(String requestId, bool accept) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = _requests[idx];
    _requests = List<BookingRequest>.from(_requests)
      ..[idx] = req.copyWith(status: accept ? 'Accepted' : 'Rejected');
    _pushNotification(
      category: accept
          ? NotificationCategory.acceptance
          : NotificationCategory.cancellation,
      title: accept ? 'Request Accepted' : 'Request Declined',
      body: '${req.passengerName} (${req.pickup} → ${req.drop})',
    );
    notifyListeners();
  }

  // --- Cancellation Detection & Backup Recovery ---
  void triggerDriverCancellation({
    required SharedRide ride,
    required CancellationReason reason,
    required String notes,
  }) {
    _recoveryActive = true;
    _latestCancellationReason = reason;
    _latestCancellationNote = notes.isEmpty ? reason.hint : notes;

    final affected = ride.segments.isEmpty ? 3 : ride.segments.length;
    final event = CancellationEvent(
      id: 'CAN-${710 + _cancellations.length}',
      rideId: ride.id,
      routeLabel: '${ride.origin} → ${ride.destination}',
      driverName: ride.driver.name,
      affectedPassengers: affected,
      reason: reason,
      notes: _latestCancellationNote,
      timestampLabel: 'Just now',
      recoveryStatus: 'Backup ride search active',
      verdict: ReviewVerdict.pendingReview,
    );
    _cancellations = [event, ..._cancellations];

    _drivers = List<DriverProfile>.from(_drivers)
      ..[0] = _drivers[0].copyWith(
        totalCancellations: _drivers[0].totalCancellations + 1,
      );

    _pushNotification(
      category: NotificationCategory.cancellation,
      title: 'Cancellation Detected · ${ride.id}',
      body:
          'Reason: ${reason.label}. Marked Pending Review — no automatic penalty applied.',
    );
    _pushNotification(
      category: NotificationCategory.backupFound,
      title: 'Backup Matching Started',
      body: 'Searching compatible drivers for $affected affected passenger(s).',
    );
    notifyListeners();
  }

  void respondReplacementAsDriver(String optionId, bool accept) {
    final idx = _replacements.indexWhere((o) => o.id == optionId);
    if (idx == -1) return;
    _replacements = List<ReplacementDriverOption>.from(_replacements)
      ..[idx] = _replacements[idx].copyWith(
        driverAccepted: accept,
        driverRequestStatus: accept ? 'Accepted' : 'Rejected',
      );
    notifyListeners();
  }

  void respondReplacementAsPassenger(String optionId, bool accept) {
    final idx = _replacements.indexWhere((o) => o.id == optionId);
    if (idx == -1) return;
    final target = _replacements[idx];
    _replacements = List<ReplacementDriverOption>.from(_replacements)
      ..[idx] = target.copyWith(
        passengerStatus: accept
            ? RecoveryAcceptanceStatus.accepted
            : RecoveryAcceptanceStatus.declined,
      );
    if (accept) {
      _recoveryActive = false;
      _pushNotification(
        category: NotificationCategory.passengerAccepted,
        title: 'Replacement Ride Approved',
        body:
            'Confirmed with ${target.driver.name} at ₹${target.revisedFare.toStringAsFixed(0)}. ETA ${target.etaMinutes} min.',
      );
    }
    notifyListeners();
  }

  void updateGroupPassengerStatus(
    String groupId,
    String passengerId,
    RecoveryAcceptanceStatus status,
  ) {
    final gIdx = _groupAllocations.indexWhere((g) => g.id == groupId);
    if (gIdx == -1) return;
    final group = _groupAllocations[gIdx];
    final updatedPassengers = group.passengers.map((p) {
      if (p.passengerId == passengerId) return p.copyWith(status: status);
      return p;
    }).toList();
    _groupAllocations = List<VehicleAllocationGroup>.from(_groupAllocations)
      ..[gIdx] = group.copyWith(passengers: updatedPassengers);

    if (isGroupFullyRecovered) {
      _pushNotification(
        category: NotificationCategory.backupFound,
        title: 'Group Recovery Completed (8/8)',
        body:
            'All passengers accepted replacements or were assigned by operator.',
      );
    }
    notifyListeners();
  }

  void operatorResolveRemainingGroup() {
    _groupAllocations = _groupAllocations.map((g) {
      return g.copyWith(
        passengers: g.passengers.map((p) {
          if (p.status == RecoveryAcceptanceStatus.pending ||
              p.status == RecoveryAcceptanceStatus.declined) {
            return p.copyWith(
              status: RecoveryAcceptanceStatus.operatorAssigned,
            );
          }
          return p;
        }).toList(),
      );
    }).toList();
    notifyListeners();
  }

  // --- Ratings ---
  void submitRating({
    required String toName,
    required String rideRoute,
    required Map<String, double> criteria,
    required List<String> tags,
    required String comment,
    String? bookingId,
  }) {
    final overall = criteria.values.isEmpty
        ? 5.0
        : criteria.values.reduce((a, b) => a + b) / criteria.values.length;

    _ratings = [
      RatingRecord(
        id: 'rt_${_ratings.length + 10}',
        fromName: _userName,
        toName: toName,
        rideRoute: rideRoute,
        overallStars: overall,
        criteria: criteria,
        tags: tags,
        comment: comment,
        dateLabel: 'Today, 19 Dec',
      ),
      ..._ratings,
    ];

    if (bookingId != null) {
      final bIdx = _bookings.indexWhere((b) => b.id == bookingId);
      if (bIdx != -1) {
        _bookings = List<Booking>.from(_bookings)
          ..[bIdx] = _bookings[bIdx].copyWith(hasRated: true);
      }
    }
    notifyListeners();
  }

  void toggleFlagRating(String id) {
    final idx = _ratings.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _ratings = List<RatingRecord>.from(_ratings)
      ..[idx] = _ratings[idx].copyWith(isFlagged: !_ratings[idx].isFlagged);
    notifyListeners();
  }

  // --- Admin Review & Disputes ---
  void reviewCancellation(String id, ReviewVerdict verdict) {
    final idx = _cancellations.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    final event = _cancellations[idx];
    final delta = verdict == ReviewVerdict.unjustified ? -3.5 : 0.0;
    _cancellations = List<CancellationEvent>.from(_cancellations)
      ..[idx] = event.copyWith(verdict: verdict, reliabilityDelta: delta);

    // Update internal driver reliability score ONLY after unjustified review is confirmed.
    // Public star rating is intentionally NOT automatically reduced.
    if (verdict == ReviewVerdict.unjustified) {
      final dIdx = _drivers.indexWhere((d) => d.name == event.driverName);
      if (dIdx != -1) {
        final d = _drivers[dIdx];
        _drivers = List<DriverProfile>.from(_drivers)
          ..[dIdx] = d.copyWith(
            reliabilityScore: (d.reliabilityScore - 3.5).clamp(40, 100),
            unjustifiedCancellations: d.unjustifiedCancellations + 1,
          );
      }
    }
    notifyListeners();
  }

  void submitDispute({
    required String subject,
    required String description,
    String? cancellationId,
  }) {
    _disputes = [
      DisputeCase(
        id: 'DSP-${210 + _disputes.length}',
        userName: _userName,
        userRole: _currentRole.label,
        subject: subject,
        description: description,
        submittedDate: 'Today, 19 Dec',
        verdict: ReviewVerdict.appealed,
      ),
      ..._disputes,
    ];
    if (cancellationId != null) {
      final idx = _cancellations.indexWhere((c) => c.id == cancellationId);
      if (idx != -1) {
        _cancellations = List<CancellationEvent>.from(_cancellations)
          ..[idx] = _cancellations[idx].copyWith(
            verdict: ReviewVerdict.appealed,
            appealMessage: description,
          );
      }
    }
    _pushNotification(
      category: NotificationCategory.dispute,
      title: 'Appeal Submitted',
      body: '$subject is now queued for operator review.',
    );
    notifyListeners();
  }

  void resolveDispute(String id, ReviewVerdict verdict, String note) {
    final idx = _disputes.indexWhere((d) => d.id == id);
    if (idx == -1) return;
    _disputes = List<DisputeCase>.from(_disputes)
      ..[idx] = _disputes[idx].copyWith(verdict: verdict, resolutionNote: note);
    notifyListeners();
  }

  // --- Notifications & Safety ---
  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications = List<NotificationItem>.from(_notifications)
      ..[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void addEmergencyContact(String name, String relation, String phone) {
    _emergencyContacts = [
      ..._emergencyContacts,
      EmergencyContact(
        id: 'ec_${_emergencyContacts.length + 1}',
        name: name,
        relation: relation,
        phone: phone,
      ),
    ];
    notifyListeners();
  }

  void updatePreferences({
    bool? pushNotifications,
    bool? recoveryAlerts,
    bool? fareChangeAlerts,
    bool? shareLiveLocation,
    bool? hidePhoneNumber,
  }) {
    if (pushNotifications != null) _pushNotifications = pushNotifications;
    if (recoveryAlerts != null) _recoveryAlerts = recoveryAlerts;
    if (fareChangeAlerts != null) _fareChangeAlerts = fareChangeAlerts;
    if (shareLiveLocation != null) _shareLiveLocation = shareLiveLocation;
    if (hidePhoneNumber != null) _hidePhoneNumber = hidePhoneNumber;
    notifyListeners();
  }

  void _pushNotification({
    required NotificationCategory category,
    required String title,
    required String body,
  }) {
    _notifications = [
      NotificationItem(
        id: 'n_${DateTime.now().microsecondsSinceEpoch}',
        category: category,
        title: title,
        body: body,
        timeAgo: 'Just now',
        isRead: false,
      ),
      ..._notifications,
    ];
  }

  Color avatarColorForRole(UserRole role) {
    switch (role) {
      case UserRole.passenger:
        return AppColors.teal;
      case UserRole.driver:
        return AppColors.blue;
      case UserRole.admin:
        return AppColors.navy;
    }
  }
}

/// Simple InheritedNotifier wrapper so any screen can access [AppState].
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
