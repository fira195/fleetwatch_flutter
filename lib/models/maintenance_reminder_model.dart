import 'package:cloud_firestore/cloud_firestore.dart';

enum MaintenanceStatus { upcoming, overdue, completed }

class MaintenanceReminder {
  final String id;
  final String vehicleId;
  final String description;
  final DateTime scheduledDate;
  final MaintenanceStatus status;
  final String? notes;

  const MaintenanceReminder({
    required this.id,
    required this.vehicleId,
    required this.description,
    required this.scheduledDate,
    required this.status,
    this.notes,
  });

  // Convert from Firestore document
  factory MaintenanceReminder.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MaintenanceReminder(
      id: doc.id,
      vehicleId: data['vehicleId'] ?? '',
      description: data['description'] ?? '',
      scheduledDate: (data['scheduledDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: MaintenanceStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => MaintenanceStatus.upcoming,
      ),
      notes: data['notes'],
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'description': description,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
      'status': status.name,
      'notes': notes,
    };
  }

  // Create copy with updated fields
  MaintenanceReminder copyWith({
    String? id,
    String? vehicleId,
    String? description,
    DateTime? scheduledDate,
    MaintenanceStatus? status,
    String? notes,
  }) {
    return MaintenanceReminder(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  // Validation method
  bool isValid() {
    return vehicleId.isNotEmpty &&
        description.isNotEmpty &&
        scheduledDate.isAfter(DateTime.now().subtract(const Duration(days: 1)));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MaintenanceReminder &&
        other.id == id &&
        other.vehicleId == vehicleId &&
        other.description == description &&
        other.scheduledDate == scheduledDate &&
        other.status == status &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      vehicleId,
      description,
      scheduledDate,
      status,
      notes,
    );
  }

  @override
  String toString() {
    return 'MaintenanceReminder(id: $id, vehicleId: $vehicleId, description: $description, scheduledDate: $scheduledDate, status: $status, notes: $notes)';
  }
}