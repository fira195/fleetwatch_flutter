import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vehicle_model.dart';
import '../models/user_model.dart';
import '../models/fuel_entry_model.dart';
import '../models/maintenance_reminder_model.dart';
import '../models/trip_model.dart';

class TripWithDetails {
  final Trip trip;
  final User? driver;
  final Vehicle? vehicle;

  TripWithDetails({required this.trip, this.driver, this.vehicle});
}

class FuelEntryWithDetails {
  final FuelEntry fuelEntry;
  final User? driver;
  final Vehicle? vehicle;

  FuelEntryWithDetails({required this.fuelEntry, this.driver, this.vehicle});
}

class MaintenanceWithDetails {
  final MaintenanceReminder reminder;
  final Vehicle? vehicle;

  MaintenanceWithDetails({required this.reminder, this.vehicle});
}

class FirestoreService {
  // Singleton instance
  FirestoreService._privateConstructor();
  static final FirestoreService instance =
      FirestoreService._privateConstructor();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new document to a collection
  /// If [docId] is provided, it will create/overwrite the document with that ID
  Future<void> addData({
    required String collection,
    required Map<String, dynamic> data,
    String? docId,
  }) async {
    if (docId != null) {
      await _firestore.collection(collection).doc(docId).set(data);
    } else {
      await _firestore.collection(collection).add(data);
    }
  }

  /// Get all documents from a collection
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> getData({
    required String collection,
  }) async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs;
  }

  /// Get a single document by ID
  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument({
    required String collection,
    required String docId,
  }) async {
    return await _firestore.collection(collection).doc(docId).get();
  }

  /// Update a document by ID
  Future<void> updateData({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  /// Delete a document by ID
  Future<void> deleteData({
    required String collection,
    required String docId,
  }) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  // Add a user (driver or admin)
  Future<void> addUser(User user) async {
    await addData(collection: 'users', data: user.toFirestore());
  }

  // Update a user
  Future<void> updateUser(String id, User user) async {
    await updateData(collection: 'users', docId: id, data: user.toFirestore());
  }

  // Delete a user
  Future<void> deleteUser(String id) async {
    await deleteData(collection: 'users', docId: id);
  }

  // Stream all users
  Stream<List<User>> getUsersStream() {
    return _firestore
        .collection('users')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => User.fromFirestore(doc)).toList(),
        );
  }

  // Stream only drivers
  Stream<List<User>> getDriversStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'driver')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => User.fromFirestore(doc)).toList(),
        );
  }

  // Stream only admins (optional)
  Stream<List<User>> getAdminsStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'admin')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => User.fromFirestore(doc)).toList(),
        );
  }

  // Get a single user by ID
  Future<User?> getUserById(String id) async {
    final doc = await getDocument(collection: 'users', docId: id);
    if (!doc.exists) return null;
    return User.fromFirestore(doc);
  }

  // Add a vehicle
  Future<void> addVehicle(Vehicle vehicle) async {
    await _firestore.collection('vehicles').add(vehicle.toFirestore());
  }

  // Update a vehicle
  Future<void> updateVehicle(String id, Vehicle vehicle) async {
    await _firestore
        .collection('vehicles')
        .doc(id)
        .update(vehicle.toFirestore());
  }

  // Delete a vehicle
  Future<void> deleteVehicle(String id) async {
    await _firestore.collection('vehicles').doc(id).delete();
  }

  // Stream all vehicles
  Stream<List<Vehicle>> getVehiclesStream() {
    return _firestore
        .collection('vehicles')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Vehicle.fromFirestore(doc)).toList(),
        );
  }

  // Add Fuel Entry
  Future<void> addFuelEntry(FuelEntry entry) async {
    await _firestore.collection('fuel_entries').add(entry.toFirestore());
  }

  // Update Fuel Entry
  Future<void> updateFuelEntry(String id, FuelEntry entry) async {
    await _firestore
        .collection('fuel_entries')
        .doc(id)
        .update(entry.toFirestore());
  }

  // Delete Fuel Entry
  Future<void> deleteFuelEntry(String id) async {
    await _firestore.collection('fuel_entries').doc(id).delete();
  }

  // Stream Fuel Entries
  Stream<List<FuelEntry>> getFuelEntriesStream({
    String? driverId,
    String? vehicleId,
  }) {
    Query query = _firestore.collection('fuel_entries');

    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    if (vehicleId != null)
      query = query.where('vehicleId', isEqualTo: vehicleId);

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => FuelEntry.fromFirestore(doc)).toList(),
    );
  }

  Stream<List<FuelEntryWithDetails>> getFuelEntriesWithDetails({
    String? driverId,
    String? vehicleId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Query query = _firestore.collection('fuel_entries');

    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    if (vehicleId != null)
      query = query.where('vehicleId', isEqualTo: vehicleId);
    if (startDate != null)
      query = query.where(
        'date',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    if (endDate != null)
      query = query.where(
        'date',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );

    return query.snapshots().asyncMap((snapshot) async {
      final entries = snapshot.docs
          .map((doc) => FuelEntry.fromFirestore(doc))
          .toList();

      final driverIds = entries.map((e) => e.driverId).toSet().toList();
      final vehicleIds = entries.map((e) => e.vehicleId).toSet().toList();

      final driverDocs = await _firestore
          .collection('users')
          .where(
            FieldPath.documentId,
            whereIn: driverIds.isEmpty ? ['dummy'] : driverIds,
          )
          .get();
      final drivers = {
        for (var d in driverDocs.docs) d.id: User.fromFirestore(d),
      };

      final vehicleDocs = await _firestore
          .collection('vehicles')
          .where(
            FieldPath.documentId,
            whereIn: vehicleIds.isEmpty ? ['dummy'] : vehicleIds,
          )
          .get();
      final vehicles = {
        for (var v in vehicleDocs.docs) v.id: Vehicle.fromFirestore(v),
      };

      return entries
          .map(
            (e) => FuelEntryWithDetails(
              fuelEntry: e,
              driver: drivers[e.driverId],
              vehicle: vehicles[e.vehicleId],
            ),
          )
          .toList();
    });
  }

  // Add Maintenance Reminder
  Future<void> addMaintenanceReminder(MaintenanceReminder reminder) async {
    await addData(
      collection: 'maintenance_reminders',
      data: reminder.toFirestore(),
    );
  }

  // Update Maintenance Reminder
  Future<void> updateMaintenanceReminder(
    String id,
    MaintenanceReminder reminder,
  ) async {
    await updateData(
      collection: 'maintenance_reminders',
      docId: id,
      data: reminder.toFirestore(),
    );
  }

  // Delete Maintenance Reminder
  Future<void> deleteMaintenanceReminder(String id) async {
    await deleteData(collection: 'maintenance_reminders', docId: id);
  }

  // Stream Maintenance Reminders
  Stream<List<MaintenanceReminder>> getMaintenanceRemindersStream({
    String? vehicleId,
    MaintenanceStatus? status,
  }) {
    Query query = _firestore.collection('maintenance_reminders');

    if (vehicleId != null)
      query = query.where('vehicleId', isEqualTo: vehicleId);
    if (status != null) query = query.where('status', isEqualTo: status.name);

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => MaintenanceReminder.fromFirestore(doc))
          .toList(),
    );
  }

  // Get single Maintenance Reminder
  Future<MaintenanceReminder?> getMaintenanceReminderById(String id) async {
    final doc = await getDocument(
      collection: 'maintenance_reminders',
      docId: id,
    );
    if (!doc.exists) return null;
    return MaintenanceReminder.fromFirestore(doc);
  }

 Stream<List<MaintenanceWithDetails>> getMaintenanceWithDetails({
  String? vehicleId,
  MaintenanceStatus? status,
}) {
  Query query = _firestore.collection('maintenance_reminders');

  if (vehicleId != null && vehicleId.isNotEmpty) {
    query = query.where('vehicleId', isEqualTo: vehicleId);
  }
  if (status != null) query = query.where('status', isEqualTo: status.name);

  return query.snapshots().asyncMap((snapshot) async {
    final reminders = snapshot.docs
        .map((doc) => MaintenanceReminder.fromFirestore(doc))
        .toList();

    // Only keep non-empty vehicle IDs
    final vehicleIds = reminders
        .map((r) => r.vehicleId)
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    Map<String, Vehicle> vehicles = {};
    if (vehicleIds.isNotEmpty) {
      final vehicleDocs = await _firestore
          .collection('vehicles')
          .where(FieldPath.documentId, whereIn: vehicleIds)
          .get();

      vehicles = {
        for (var v in vehicleDocs.docs) v.id: Vehicle.fromFirestore(v),
      };
    }

    // Combine reminders with vehicle details
    return reminders
        .map(
          (r) => MaintenanceWithDetails(
            reminder: r,
            vehicle: vehicles[r.vehicleId],
          ),
        )
        .toList();
  });
}


  // Add a Trip
  Future<void> addTrip(Trip trip) async {
    await addData(collection: 'trips', data: trip.toFirestore());
  }

  // Update a Trip
  Future<void> updateTrip(String id, Trip trip) async {
    await updateData(collection: 'trips', docId: id, data: trip.toFirestore());
  }

  // Delete a Trip
  Future<void> deleteTrip(String id) async {
    await deleteData(collection: 'trips', docId: id);
  }

  // Get a single Trip by ID
  Future<Trip?> getTripById(String id) async {
    final doc = await getDocument(collection: 'trips', docId: id);
    if (!doc.exists) return null;
    return Trip.fromFirestore(doc);
  }

  // Stream all Trips with optional filters
Stream<List<TripWithDetails>> getTripsStreamWithDetails({
  User? currentUser,
  String? vehicleId,
  DateTime? startDate,
  DateTime? endDate,
  String? status,
}) {
  Query query = _firestore.collection('trips');

  // Filter by driver if current user is a driver
  if (currentUser != null && currentUser.role == UserRole.driver) {
    query = query.where('driverId', isEqualTo: currentUser.id);
  } else if (currentUser != null && vehicleId != null) {
    query = query.where('vehicleId', isEqualTo: vehicleId);
  }

  if (status != null && status.isNotEmpty) {
    query = query.where('status', isEqualTo: status);
  }
  if (startDate != null) {
    query = query.where(
      'startTime',
      isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
    );
  }
  if (endDate != null) {
    query = query.where(
      'startTime',
      isLessThanOrEqualTo: Timestamp.fromDate(endDate),
    );
  }

  return query.snapshots().asyncMap((snapshot) async {
    final trips = snapshot.docs.map((doc) => Trip.fromFirestore(doc)).toList();

    // Get driver and vehicle details
    final driverIds = trips.map((t) => t.driverId).toSet().toList();
    final vehicleIds = trips.map((t) => t.vehicleId).toSet().toList();

    Map<String, User> drivers = {};
    if (driverIds.isNotEmpty) {
      final driverDocs = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: driverIds)
          .get();
      drivers = {for (var d in driverDocs.docs) d.id: User.fromFirestore(d)};
    }

    Map<String, Vehicle> vehicles = {};
    if (vehicleIds.isNotEmpty) {
      final vehicleDocs = await _firestore
          .collection('vehicles')
          .where(FieldPath.documentId, whereIn: vehicleIds)
          .get();
      vehicles = {for (var v in vehicleDocs.docs) v.id: Vehicle.fromFirestore(v)};
    }

    return trips
        .map((t) => TripWithDetails(
              trip: t,
              driver: drivers[t.driverId],
              vehicle: vehicles[t.vehicleId],
            ))
        .toList();
  });
}
}
