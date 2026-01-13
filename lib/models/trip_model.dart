import 'package:cloud_firestore/cloud_firestore.dart';

enum TripStatus { planned, inProgress, completed, cancelled }

class Trip {
  final String id;
  final String vehicleId;
  final String driverId;
  final String startPoint;
  final String destination;
  final DateTime startTime;
  final DateTime? endTime;
  final double? distance;
  final TripStatus status;

  const Trip({
    required this.id,
    required this.vehicleId,
    required this.driverId,
    required this.startPoint,
    required this.destination,
    required this.startTime,
    this.endTime,
    this.distance,
    required this.status,
  });

  // Convert from Firestore document
  factory Trip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Trip(
      id: doc.id,
      vehicleId: data['vehicleId'] ?? '',
      driverId: data['driverId'] ?? '',
      startPoint: data['startPoint'] ?? '',
      destination: data['destination'] ?? '',
      startTime: (data['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (data['endTime'] as Timestamp?)?.toDate(),
      distance: (data['distance'] as num?)?.toDouble(),
      status: TripStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => TripStatus.planned,
      ),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'driverId': driverId,
      'startPoint': startPoint,
      'destination': destination,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': endTime != null ? Timestamp.fromDate(endTime!) : null,
      'distance': distance,
      'status': status.name,
    };
  }

  // Create copy with updated fields
  Trip copyWith({
    String? id,
    String? vehicleId,
    String? driverId,
    String? startPoint,
    String? destination,
    DateTime? startTime,
    DateTime? endTime,
    double? distance,
    TripStatus? status,
  }) {
    return Trip(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      driverId: driverId ?? this.driverId,
      startPoint: startPoint ?? this.startPoint,
      destination: destination ?? this.destination,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      distance: distance ?? this.distance,
      status: status ?? this.status,
    );
  }

  // Validation method
  bool isValid() {
    return vehicleId.isNotEmpty &&
        driverId.isNotEmpty &&
        startPoint.isNotEmpty &&
        destination.isNotEmpty &&
        (endTime == null || endTime!.isAfter(startTime));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Trip &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.driverId == driverId &&
        other.startPoint == startPoint &&
        other.destination == destination &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.distance == distance &&
        other.status == status;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      vehicleId,
      driverId,
      startPoint,
      destination,
      startTime,
      endTime,
      distance,
      status,
    );
  }

  @override
  String toString() {
    return 'Trip(id: $id, vehicleId: $vehicleId, driverId: $driverId, startPoint: $startPoint, destination: $destination, startTime: $startTime, endTime: $endTime, distance: $distance, status: $status)';
  }
}