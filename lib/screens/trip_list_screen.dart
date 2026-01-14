import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip_model.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';
import 'trip_form_screen.dart';

class TripsListScreen extends StatefulWidget {
  final User currentUser;
  const TripsListScreen({super.key, required this.currentUser});

  @override
  State<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends State<TripsListScreen> {
  TripStatus? _selectedStatus;
  String _searchQuery = '';
  final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  Color _statusColor(TripStatus status) {
    switch (status) {
      case TripStatus.completed:
        return Colors.green;
      case TripStatus.inProgress:
        return Colors.orange;
      case TripStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.currentUser.role == UserRole.driver;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trips'),
        actions: [
          if (_selectedStatus != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _selectedStatus = null),
            ),
          PopupMenuButton<TripStatus>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) => setState(() => _selectedStatus = status),
            itemBuilder: (_) => TripStatus.values
                .map((s) => PopupMenuItem(
                      value: s,
                      child: Text(s.name.toUpperCase()),
                    ))
                .toList(),
          ),
          // Only admins can add trips
          if (!isDriver)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _openForm(null),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by driver, vehicle, or route',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<TripWithDetails>>(
              stream: FirestoreService.instance.getTripsStreamWithDetails(
                currentUser: widget.currentUser,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No trips found.'));
                }

                var trips = snapshot.data!;

                // Filter by search query
                if (_searchQuery.isNotEmpty) {
                  trips = trips.where((t) {
                    final driverName = t.driver?.name ?? '';
                    final vehiclePlate = t.vehicle?.plateNumber ?? '';
                    final route = '${t.trip.startPoint} → ${t.trip.destination}';
                    return driverName.toLowerCase().contains(_searchQuery) ||
                        vehiclePlate.toLowerCase().contains(_searchQuery) ||
                        route.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Filter by status
                if (_selectedStatus != null) {
                  trips = trips.where((t) => t.trip.status == _selectedStatus).toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  itemCount: trips.length,
                  itemBuilder: (context, index) {
                    final t = trips[index];
                    final trip = t.trip;
                    final driver = t.driver;
                    final vehicle = t.vehicle;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  driver?.name ?? trip.driverId,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor(trip.status),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    trip.status.name.toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Vehicle: ${vehicle?.plateNumber ?? trip.vehicleId} (${vehicle?.model ?? ''})',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Route: ${trip.startPoint} → ${trip.destination}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Distance: ${trip.distance ?? 0} km',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Time: ${dateFormat.format(trip.startTime)}'
                              '${trip.endTime != null ? ' → ${dateFormat.format(trip.endTime!)}' : ''}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            // Only admins can edit/delete
                            if (!isDriver)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    tooltip: 'Edit Trip',
                                    onPressed: () => _openForm(trip),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    tooltip: 'Delete Trip',
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (_) => AlertDialog(
                                          title: const Text('Delete Trip'),
                                          content: const Text('Are you sure you want to delete this trip?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, false),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(context, true),
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(color: Colors.red),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        await FirestoreService.instance.deleteTrip(trip.id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(Trip? trip) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TripFormScreen(
          trip: trip,
          currentUser: widget.currentUser,
        ),
      ),
    );
    if (result == true) setState(() {}); // refresh
  }
}
