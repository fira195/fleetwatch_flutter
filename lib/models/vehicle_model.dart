import 'package:cloud_firestore/cloud_firestore.dart';

enum VehicleStatus { active, inactive, maintenance }

class Vehicle {
  final String id;
  final String plateNumber;
  final String model;
  final String? assignedDriverId;
  final VehicleStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.model,
    this.assignedDriverId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Firestore document
  factory Vehicle.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Vehicle(
      id: doc.id,
      plateNumber: data['plateNumber'] ?? '',
      model: data['model'] ?? '',
      assignedDriverId: data['assignedDriverId'],
      status: VehicleStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => VehicleStatus.inactive,
      ),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'plateNumber': plateNumber,
      'model': model,
      'assignedDriverId': assignedDriverId,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create copy with updated fields
  Vehicle copyWith({
    String? id,
    String? plateNumber,
    String? model,
    String? assignedDriverId,
    VehicleStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      model: model ?? this.model,
      assignedDriverId: assignedDriverId ?? this.assignedDriverId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Validation method
  bool isValid() {
    return plateNumber.isNotEmpty && model.isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vehicle &&
        other.id == id &&
        other.plateNumber == plateNumber &&
        other.model == model &&
        other.assignedDriverId == assignedDriverId &&
        other.status == status &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      plateNumber,
      model,
      assignedDriverId,
      status,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'Vehicle(id: $id, plateNumber: $plateNumber, model: $model, assignedDriverId: $assignedDriverId, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}