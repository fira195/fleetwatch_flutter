import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class DashboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> loadStats(User user) async {
    try {
      if (user.role == UserRole.admin) {
        return await _loadAdminStats();
      } else {
        return await _loadDriverStats(user.id);
      }
    } catch (_) {
      return _demoData(user.role);
    }
  }

  Future<Map<String, dynamic>> _loadAdminStats() async {
    final vehiclesSnapshot = await _firestore.collection('vehicles').get();
    final tripsSnapshot = await _firestore.collection('trips').get();

    // Total fuel cost: sum 'cost' from fuel_entries
    final fuelSnapshot = await _firestore.collection('fuel_entries').get();
    double totalFuelCost = 0;
    for (var doc in fuelSnapshot.docs) {
      final data = doc.data();
      totalFuelCost += (data['cost'] as num?)?.toDouble() ?? 0;
    }

    // Count upcoming maintenance
    final maintenanceSnapshot = await _firestore
        .collection('maintenance_reminders')
        .where('status', isEqualTo: 'upcoming')
        .get();
    int upcomingMaintenance = maintenanceSnapshot.docs.length;

    return {
      'totalVehicles': vehiclesSnapshot.docs.length,
      'totalTrips': tripsSnapshot.docs.length,
      'totalFuelCost': totalFuelCost,
      'upcomingMaintenance': upcomingMaintenance,
    };
  }

  Future<Map<String, dynamic>> _loadDriverStats(String driverId) async {
    final tripsSnapshot = await _firestore
        .collection('trips')
        .where('driverId', isEqualTo: driverId)
        .get();

    // Fuel cost for this driver
    final fuelSnapshot = await _firestore
        .collection('fuel_entries')
        .where('driverId', isEqualTo: driverId)
        .get();
    double myFuelCost = 0;
    for (var doc in fuelSnapshot.docs) {
      final data = doc.data();
      myFuelCost += (data['cost'] as num?)?.toDouble() ?? 0;
    }

    // Upcoming maintenance for this driver’s vehicles
    final driverVehicleSnapshot = await _firestore
        .collection('vehicles')
        .where('assignedDriverId', isEqualTo: driverId)
        .get();

    int myUpcomingMaintenance = 0;
    for (var vehicleDoc in driverVehicleSnapshot.docs) {
      final maintenanceSnapshot = await _firestore
          .collection('maintenance_reminders')
          .where('vehicleId', isEqualTo: vehicleDoc.id)
          .where('status', isEqualTo: 'upcoming')
          .get();
      myUpcomingMaintenance += maintenanceSnapshot.docs.length;
    }

    return {
      'myTrips': tripsSnapshot.docs.length,
      'myVehicles': driverVehicleSnapshot.docs.length,
      'myFuelCost': myFuelCost,
      'myUpcomingMaintenance': myUpcomingMaintenance,
    };
  }

  Map<String, dynamic> _demoData(UserRole role) {
    if (role == UserRole.admin) {
      return {
        'totalVehicles': 0,
        'totalTrips': 0,
        'totalFuelCost': 0,
        'upcomingMaintenance': 0,
      };
    } else {
      return {
        'myTrips': 0,
        'myVehicles': 1,
        'myFuelCost': 0,
        'myUpcomingMaintenance': 0,
      };
    }
  }
}
