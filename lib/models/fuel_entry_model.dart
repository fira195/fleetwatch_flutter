import 'package:cloud_firestore/cloud_firestore.dart';

class FuelEntry {
  final String id;
  final String vehicleId;
  final String driverId;
  final double liters;
  final double cost;
  final DateTime date;
  final String? notes;

  const FuelEntry({
    required this.id,
    required this.vehicleId,
    required this.driverId,
    required this.liters,
    required this.cost,
    required this.date,
    this.notes,
  });

  // Convert from Firestore document
  factory FuelEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FuelEntry(
      id: doc.id,
      vehicleId: data['vehicleId'] ?? '',
      driverId: data['driverId'] ?? '',
      liters: (data['liters'] as num?)?.toDouble() ?? 0.0,
      cost: (data['cost'] as num?)?.toDouble() ?? 0.0,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'],
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'driverId': driverId,
      'liters': liters,
      'cost': cost,
      'date': Timestamp.fromDate(date),
      'notes': notes,
    };
  }

  // Create copy with updated fields
  FuelEntry copyWith({
    String? id,
    String? vehicleId,
    String? driverId,
    double? liters,
    double? cost,
    DateTime? date,
    String? notes,
  }) {
    return FuelEntry(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      driverId: driverId ?? this.driverId,
      liters: liters ?? this.liters,
      cost: cost ?? this.cost,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }

  // Validation method
  bool isValid() {
    return vehicleId.isNotEmpty &&
        driverId.isNotEmpty &&
        liters > 0 &&
        cost > 0;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FuelEntry &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.driverId == driverId &&
        other.liters == liters &&
        other.cost == cost &&
        other.date == date &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      vehicleId,
      driverId,
      liters,
      cost,
      date,
      notes,
    );
  }

  @override
  String toString() {
    return 'FuelEntry(id: $id, vehicleId: $vehicleId, driverId: $driverId, liters: $liters, cost: $cost, date: $date, notes: $notes)';
  }
}