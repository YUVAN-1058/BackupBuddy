// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// User role driving separate dashboards and navigation flows.
enum UserRole {
  passenger('Passenger', 'Find safe shared rides & instant backup recovery'),
  driver('Driver', 'Share routes, fill seats & earn reliably'),
  admin('Fleet Operator / Admin', 'Monitor fleet, recoveries & disputes');

  const UserRole(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum BookingStatus {
  upcoming('Upcoming', Color(0xFF1652B8), Color(0xFFEAF2FF)),
  active('Active', Color(0xFF0D9488), Color(0xFFE6F7F5)),
  completed('Completed', Color(0xFF059669), Color(0xFFE6F7F0)),
  cancelled('Cancelled', Color(0xFFDC2626), Color(0xFFFEECEC)),
  recovered('Recovered', Color(0xFF0284C7), Color(0xFFE6F4FC)),
  recovering('Recovering', Color(0xFFD97706), Color(0xFFFEF3E2));

  const BookingStatus(this.label, this.color, this.softColor);
  final String label;
  final Color color;
  final Color softColor;
}

enum CancellationReason {
  emergency(
    'Emergency',
    'Medical or family emergency (eligible for review as justified)',
    true,
  ),
  vehicleBreakdown(
    'Vehicle Breakdown',
    'Mechanical issue or tyre puncture (justified with proof)',
    true,
  ),
  personalReason(
    'Personal Reason',
    'Non-emergency personal schedule change (reviewed)',
    false,
  ),
  other('Other', 'Specify reason for operator investigation', false);

  const CancellationReason(this.label, this.hint, this.typicallyJustified);
  final String label;
  final String hint;
  final bool typicallyJustified;
}

enum ReviewVerdict {
  pendingReview('Pending Review', Color(0xFFD97706), Color(0xFFFEF3E2)),
  justified('Justified', Color(0xFF059669), Color(0xFFE6F7F0)),
  unjustified('Unjustified', Color(0xFFDC2626), Color(0xFFFEECEC)),
  appealed('Under Appeal', Color(0xFF6366F1), Color(0xFFEEF2FF));

  const ReviewVerdict(this.label, this.color, this.softColor);
  final String label;
  final Color color;
  final Color softColor;
}

enum RecoveryAcceptanceStatus {
  pending('Awaiting Approval'),
  accepted('Accepted'),
  declined('Declined'),
  operatorAssigned('Operator Assigned');

  const RecoveryAcceptanceStatus(this.label);
  final String label;
}

enum NotificationCategory {
  booking('Booking', Icons.confirmation_number_outlined),
  acceptance('Driver Accepted', Icons.verified_outlined),
  cancellation('Cancellation Alert', Icons.cancel_outlined),
  backupFound('Backup Found', Icons.sync_rounded),
  replacement('Replacement Request', Icons.swap_horiz_rounded),
  fareChange('Fare Update', Icons.receipt_long_outlined),
  passengerAccepted('Passenger Approved', Icons.how_to_reg_outlined),
  reminder('Trip Reminder', Icons.alarm_outlined),
  rating('Rating Reminder', Icons.star_outline_rounded),
  dispute('Dispute Update', Icons.gavel_outlined);

  const NotificationCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

class VehicleInfo {
  const VehicleInfo({
    required this.model,
    required this.registrationNumber,
    required this.color,
    required this.totalSeats,
    required this.fuelType,
    required this.isVerified,
    this.insuranceValidUntil = 'Mar 2027',
    this.rcVerified = true,
  });

  final String model;
  final String registrationNumber;
  final String color;
  final int totalSeats;
  final String fuelType;
  final bool isVerified;
  final String insuranceValidUntil;
  final bool rcVerified;
}

class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.initials,
    required this.phone,
    required this.email,
    required this.rating,
    required this.reliabilityScore,
    required this.completedRides,
    required this.totalCancellations,
    required this.justifiedCancellations,
    required this.unjustifiedCancellations,
    required this.isVerified,
    required this.vehicle,
    this.isAvailable = true,
    this.todayEarnings = 0,
    this.avatarColor = const Color(0xFF1652B8),
    this.memberSince = '2024',
  });

  final String id;
  final String name;
  final String initials;
  final String phone;
  final String email;
  final double rating;
  final double reliabilityScore; // 0..100 internal metric
  final int completedRides;
  final int totalCancellations;
  final int justifiedCancellations;
  final int unjustifiedCancellations;
  final bool isVerified;
  final VehicleInfo vehicle;
  final bool isAvailable;
  final double todayEarnings;
  final Color avatarColor;
  final String memberSince;

  double get completionRate {
    final total = completedRides + totalCancellations;
    if (total == 0) return 100;
    return (completedRides / total) * 100;
  }

  DriverProfile copyWith({
    bool? isAvailable,
    double? reliabilityScore,
    int? totalCancellations,
    int? justifiedCancellations,
    int? unjustifiedCancellations,
    double? todayEarnings,
    int? completedRides,
  }) {
    return DriverProfile(
      id: id,
      name: name,
      initials: initials,
      phone: phone,
      email: email,
      rating: rating,
      reliabilityScore: reliabilityScore ?? this.reliabilityScore,
      completedRides: completedRides ?? this.completedRides,
      totalCancellations: totalCancellations ?? this.totalCancellations,
      justifiedCancellations:
          justifiedCancellations ?? this.justifiedCancellations,
      unjustifiedCancellations:
          unjustifiedCancellations ?? this.unjustifiedCancellations,
      isVerified: isVerified,
      vehicle: vehicle,
      isAvailable: isAvailable ?? this.isAvailable,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      avatarColor: avatarColor,
      memberSince: memberSince,
    );
  }
}

class PassengerProfile {
  const PassengerProfile({
    required this.id,
    required this.name,
    required this.initials,
    required this.phone,
    required this.email,
    required this.rating,
    required this.reliabilityScore,
    required this.completedBookings,
    required this.noShowCount,
    required this.punctualityRate,
    required this.statusLabel,
    this.avatarColor = const Color(0xFF0D9488),
    this.memberSince = '2025',
  });

  final String id;
  final String name;
  final String initials;
  final String phone;
  final String email;
  final double rating;
  final double reliabilityScore;
  final int completedBookings;
  final int noShowCount;
  final double punctualityRate;
  final String statusLabel;
  final Color avatarColor;
  final String memberSince;
}

class RouteStop {
  const RouteStop({
    required this.code,
    required this.name,
    required this.kmFromStart,
    required this.mapPosition, // normalized 0..1 coordinates
  });

  final String code;
  final String name;
  final double kmFromStart;
  final Offset mapPosition;
}

class PassengerSegment {
  const PassengerSegment({
    required this.passengerId,
    required this.passengerName,
    required this.pickupStopIndex,
    required this.dropStopIndex,
    required this.seats,
    required this.color,
    this.rating = 4.8,
  });

  final String passengerId;
  final String passengerName;
  final int pickupStopIndex;
  final int dropStopIndex;
  final int seats;
  final Color color;
  final double rating;
}

class FareBreakdown {
  const FareBreakdown({
    required this.passengerId,
    required this.passengerLabel,
    required this.distanceKm,
    required this.seats,
    required this.baseFare,
    required this.distanceCharge,
    required this.sharedAdjustment,
    required this.platformAndSafetyFee,
    required this.finalFare,
    required this.soloEquivalentFare,
    required this.overlapSharePercent,
  });

  final String passengerId;
  final String passengerLabel;
  final double distanceKm;
  final int seats;
  final double baseFare;
  final double distanceCharge;
  final double sharedAdjustment; // negative when savings apply
  final double platformAndSafetyFee;
  final double finalFare;
  final double soloEquivalentFare;
  final double overlapSharePercent;

  double get savings =>
      (soloEquivalentFare - finalFare).clamp(0, double.infinity);
}

class SharedRide {
  const SharedRide({
    required this.id,
    required this.driver,
    required this.origin,
    required this.destination,
    required this.stops,
    required this.departureTime,
    required this.dateLabel,
    required this.estimatedMinutes,
    required this.totalDistanceKm,
    required this.totalRouteFare,
    required this.totalSeats,
    required this.availableSeats,
    required this.extraDetourKm,
    required this.routeOverlapPercent,
    required this.segments,
    this.isActive = false,
    this.isBackupCandidate = false,
    this.boardingOtp = '4829',
  });

  final String id;
  final DriverProfile driver;
  final String origin;
  final String destination;
  final List<RouteStop> stops;
  final String departureTime;
  final String dateLabel;
  final int estimatedMinutes;
  final double totalDistanceKm;
  final double totalRouteFare;
  final int totalSeats;
  final int availableSeats;
  final double extraDetourKm;
  final double routeOverlapPercent;
  final List<PassengerSegment> segments;
  final bool isActive;
  final bool isBackupCandidate;
  final String boardingOtp;

  SharedRide copyWith({
    int? availableSeats,
    List<PassengerSegment>? segments,
    bool? isActive,
  }) {
    return SharedRide(
      id: id,
      driver: driver,
      origin: origin,
      destination: destination,
      stops: stops,
      departureTime: departureTime,
      dateLabel: dateLabel,
      estimatedMinutes: estimatedMinutes,
      totalDistanceKm: totalDistanceKm,
      totalRouteFare: totalRouteFare,
      totalSeats: totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      extraDetourKm: extraDetourKm,
      routeOverlapPercent: routeOverlapPercent,
      segments: segments ?? this.segments,
      isActive: isActive ?? this.isActive,
      isBackupCandidate: isBackupCandidate,
      boardingOtp: boardingOtp,
    );
  }
}

class BookingRequest {
  const BookingRequest({
    required this.id,
    required this.rideId,
    required this.passengerName,
    required this.passengerInitials,
    required this.passengerRating,
    required this.pickup,
    required this.drop,
    required this.seatsRequested,
    required this.estimatedFare,
    required this.distanceKm,
    this.status = 'Pending',
  });

  final String id;
  final String rideId;
  final String passengerName;
  final String passengerInitials;
  final double passengerRating;
  final String pickup;
  final String drop;
  final int seatsRequested;
  final double estimatedFare;
  final double distanceKm;
  final String status; // Pending, Accepted, Rejected

  BookingRequest copyWith({String? status}) {
    return BookingRequest(
      id: id,
      rideId: rideId,
      passengerName: passengerName,
      passengerInitials: passengerInitials,
      passengerRating: passengerRating,
      pickup: pickup,
      drop: drop,
      seatsRequested: seatsRequested,
      estimatedFare: estimatedFare,
      distanceKm: distanceKm,
      status: status ?? this.status,
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.ride,
    required this.pickupName,
    required this.dropName,
    required this.seats,
    required this.distanceKm,
    required this.fare,
    required this.status,
    required this.dateLabel,
    required this.boardingOtp,
    this.hasRated = false,
    this.recoveredFromDriver,
    this.cancellationReason,
  });

  final String id;
  final SharedRide ride;
  final String pickupName;
  final String dropName;
  final int seats;
  final double distanceKm;
  final double fare;
  final BookingStatus status;
  final String dateLabel;
  final String boardingOtp;
  final bool hasRated;
  final String? recoveredFromDriver;
  final String? cancellationReason;

  Booking copyWith({
    BookingStatus? status,
    bool? hasRated,
    String? recoveredFromDriver,
    String? cancellationReason,
    SharedRide? ride,
    double? fare,
  }) {
    return Booking(
      id: id,
      ride: ride ?? this.ride,
      pickupName: pickupName,
      dropName: dropName,
      seats: seats,
      distanceKm: distanceKm,
      fare: fare ?? this.fare,
      status: status ?? this.status,
      dateLabel: dateLabel,
      boardingOtp: boardingOtp,
      hasRated: hasRated ?? this.hasRated,
      recoveredFromDriver: recoveredFromDriver ?? this.recoveredFromDriver,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }
}

class CancellationEvent {
  const CancellationEvent({
    required this.id,
    required this.rideId,
    required this.routeLabel,
    required this.driverName,
    required this.affectedPassengers,
    required this.reason,
    required this.notes,
    required this.timestampLabel,
    required this.recoveryStatus,
    required this.verdict,
    this.reliabilityDelta = 0,
    this.appealMessage,
  });

  final String id;
  final String rideId;
  final String routeLabel;
  final String driverName;
  final int affectedPassengers;
  final CancellationReason reason;
  final String notes;
  final String timestampLabel;
  final String recoveryStatus;
  final ReviewVerdict verdict;
  final double reliabilityDelta;
  final String? appealMessage;

  CancellationEvent copyWith({
    ReviewVerdict? verdict,
    double? reliabilityDelta,
    String? recoveryStatus,
    String? appealMessage,
  }) {
    return CancellationEvent(
      id: id,
      rideId: rideId,
      routeLabel: routeLabel,
      driverName: driverName,
      affectedPassengers: affectedPassengers,
      reason: reason,
      notes: notes,
      timestampLabel: timestampLabel,
      recoveryStatus: recoveryStatus ?? this.recoveryStatus,
      verdict: verdict ?? this.verdict,
      reliabilityDelta: reliabilityDelta ?? this.reliabilityDelta,
      appealMessage: appealMessage ?? this.appealMessage,
    );
  }
}

class ReplacementDriverOption {
  const ReplacementDriverOption({
    required this.id,
    required this.driver,
    required this.routeMatchPercent,
    required this.availableSeats,
    required this.etaMinutes,
    required this.additionalDistanceKm,
    required this.revisedFare,
    required this.originalFare,
    this.driverAccepted = true,
    this.passengerStatus = RecoveryAcceptanceStatus.pending,
    this.driverRequestStatus = 'Accepted',
  });

  final String id;
  final DriverProfile driver;
  final double routeMatchPercent;
  final int availableSeats;
  final int etaMinutes;
  final double additionalDistanceKm;
  final double revisedFare;
  final double originalFare;
  final bool driverAccepted;
  final RecoveryAcceptanceStatus passengerStatus;
  final String driverRequestStatus; // Pending, Accepted, Rejected

  double get fareDiff => revisedFare - originalFare;

  ReplacementDriverOption copyWith({
    RecoveryAcceptanceStatus? passengerStatus,
    String? driverRequestStatus,
    bool? driverAccepted,
  }) {
    return ReplacementDriverOption(
      id: id,
      driver: driver,
      routeMatchPercent: routeMatchPercent,
      availableSeats: availableSeats,
      etaMinutes: etaMinutes,
      additionalDistanceKm: additionalDistanceKm,
      revisedFare: revisedFare,
      originalFare: originalFare,
      driverAccepted: driverAccepted ?? this.driverAccepted,
      passengerStatus: passengerStatus ?? this.passengerStatus,
      driverRequestStatus: driverRequestStatus ?? this.driverRequestStatus,
    );
  }
}

class GroupPassengerAllocation {
  const GroupPassengerAllocation({
    required this.passengerId,
    required this.passengerName,
    required this.pickupPoint,
    required this.revisedFare,
    required this.status,
  });

  final String passengerId;
  final String passengerName;
  final String pickupPoint;
  final double revisedFare;
  final RecoveryAcceptanceStatus status;

  GroupPassengerAllocation copyWith({RecoveryAcceptanceStatus? status}) {
    return GroupPassengerAllocation(
      passengerId: passengerId,
      passengerName: passengerName,
      pickupPoint: pickupPoint,
      revisedFare: revisedFare,
      status: status ?? this.status,
    );
  }
}

class VehicleAllocationGroup {
  const VehicleAllocationGroup({
    required this.id,
    required this.label,
    required this.driverName,
    required this.vehicleModel,
    required this.registrationNumber,
    required this.reliabilityScore,
    required this.totalCapacity,
    required this.pickupLocation,
    required this.etaMinutes,
    required this.accentColor,
    required this.passengers,
  });

  final String id;
  final String label; // e.g., Vehicle A
  final String driverName;
  final String vehicleModel;
  final String registrationNumber;
  final double reliabilityScore;
  final int totalCapacity;
  final String pickupLocation;
  final int etaMinutes;
  final Color accentColor;
  final List<GroupPassengerAllocation> passengers;

  int get acceptedCount => passengers
      .where(
        (p) =>
            p.status == RecoveryAcceptanceStatus.accepted ||
            p.status == RecoveryAcceptanceStatus.operatorAssigned,
      )
      .length;

  VehicleAllocationGroup copyWith({
    List<GroupPassengerAllocation>? passengers,
  }) {
    return VehicleAllocationGroup(
      id: id,
      label: label,
      driverName: driverName,
      vehicleModel: vehicleModel,
      registrationNumber: registrationNumber,
      reliabilityScore: reliabilityScore,
      totalCapacity: totalCapacity,
      pickupLocation: pickupLocation,
      etaMinutes: etaMinutes,
      accentColor: accentColor,
      passengers: passengers ?? this.passengers,
    );
  }
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.isRead = false,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String body;
  final String timeAgo;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      category: category,
      title: title,
      body: body,
      timeAgo: timeAgo,
      isRead: isRead ?? this.isRead,
    );
  }
}

class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.name,
    required this.relation,
    required this.phone,
  });

  final String id;
  final String name;
  final String relation;
  final String phone;
}

class DisputeCase {
  const DisputeCase({
    required this.id,
    required this.userName,
    required this.userRole,
    required this.subject,
    required this.description,
    required this.submittedDate,
    required this.verdict,
    this.resolutionNote,
  });

  final String id;
  final String userName;
  final String userRole;
  final String subject;
  final String description;
  final String submittedDate;
  final ReviewVerdict verdict;
  final String? resolutionNote;

  DisputeCase copyWith({ReviewVerdict? verdict, String? resolutionNote}) {
    return DisputeCase(
      id: id,
      userName: userName,
      userRole: userRole,
      subject: subject,
      description: description,
      submittedDate: submittedDate,
      verdict: verdict ?? this.verdict,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}

class RatingRecord {
  const RatingRecord({
    required this.id,
    required this.fromName,
    required this.toName,
    required this.rideRoute,
    required this.overallStars,
    required this.criteria,
    required this.tags,
    required this.comment,
    required this.dateLabel,
    this.isFlagged = false,
  });

  final String id;
  final String fromName;
  final String toName;
  final String rideRoute;
  final double overallStars;
  final Map<String, double> criteria;
  final List<String> tags;
  final String comment;
  final String dateLabel;
  final bool isFlagged;

  RatingRecord copyWith({bool? isFlagged}) {
    return RatingRecord(
      id: id,
      fromName: fromName,
      toName: toName,
      rideRoute: rideRoute,
      overallStars: overallStars,
      criteria: criteria,
      tags: tags,
      comment: comment,
      dateLabel: dateLabel,
      isFlagged: isFlagged ?? this.isFlagged,
    );
  }
}
