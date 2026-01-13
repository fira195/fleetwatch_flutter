import 'package:flutter/material.dart';
import '../models/trip_model.dart';
import '../models/vehicle_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class TripFormScreen extends StatefulWidget {
  final Trip? trip; // null = new
  final User currentUser;

  const TripFormScreen({
    super.key,
    this.trip,
    required this.currentUser,
  });

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService.instance;

  final TextEditingController _startPointController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _distanceController = TextEditingController();

  String? _selectedVehicleId;
  String? _selectedDriverId;
  DateTime _startTime = DateTime.now();
  DateTime? _endTime;
  TripStatus _status = TripStatus.planned;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.trip != null) {
      final trip = widget.trip!;
      _selectedVehicleId = trip.vehicleId;
      _selectedDriverId = trip.driverId;
      _startPointController.text = trip.startPoint;
      _destinationController.text = trip.destination;
      _startTime = trip.startTime;
      _endTime = trip.endTime;
      _distanceController.text = trip.distance?.toString() ?? '';
      _status = trip.status;
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endTime ?? _startTime,
      firstDate: _startTime,
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _endTime = picked);
  }

  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null || _selectedDriverId == null) return;

    setState(() => _isLoading = true);

    final trip = Trip(
      id: widget.trip?.id ?? '',
      vehicleId: _selectedVehicleId!,
      driverId: _selectedDriverId!,
      startPoint: _startPointController.text.trim(),
      destination: _destinationController.text.trim(),
      startTime: _startTime,
      endTime: _endTime,
      distance: double.tryParse(_distanceController.text),
      status: _status,
    );

    try {
      if (widget.trip == null) {
        await _firestoreService.addTrip(trip);
      } else {
        await _firestoreService.updateTrip(trip.id, trip);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving trip: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTrip() async {
    if (widget.trip == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Trip'),
        content: const Text('Are you sure you want to delete this trip?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    try {
      await _firestoreService.deleteTrip(widget.trip!.id);
      if (mounted) Navigator.of(context).pop(true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip == null ? 'Add Trip' : 'Edit Trip'),
        actions: [
          if (widget.trip != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTrip,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    // Vehicle Dropdown
                    StreamBuilder<List<Vehicle>>(
                      stream: _firestoreService.getVehiclesStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const CircularProgressIndicator();
                        final validVehicles = snapshot.data!.where((v) => v.id.isNotEmpty).toList();

                        // Reset selected vehicle if it no longer exists
                        if (_selectedVehicleId != null &&
                            !validVehicles.any((v) => v.id == _selectedVehicleId)) {
                          _selectedVehicleId = null;
                        }

                        return DropdownButtonFormField<String>(
                          value: _selectedVehicleId,
                          decoration: const InputDecoration(
                            labelText: 'Vehicle',
                            border: OutlineInputBorder(),
                          ),
                          items: validVehicles
                              .map((v) => DropdownMenuItem(
                                    value: v.id,
                                    child: Text('${v.plateNumber} (${v.model})'),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedVehicleId = val),
                          validator: (val) => val == null ? 'Select a vehicle' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Driver Dropdown
                    StreamBuilder<List<User>>(
                      stream: _firestoreService.getDriversStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const CircularProgressIndicator();
                        final validDrivers = snapshot.data!.where((d) => d.id.isNotEmpty).toList();

                        // Reset selected driver if it no longer exists
                        if (_selectedDriverId != null &&
                            !validDrivers.any((d) => d.id == _selectedDriverId)) {
                          _selectedDriverId = null;
                        }

                        return DropdownButtonFormField<String>(
                          value: _selectedDriverId,
                          decoration: const InputDecoration(
                            labelText: 'Driver',
                            border: OutlineInputBorder(),
                          ),
                          items: validDrivers
                              .map((d) => DropdownMenuItem(
                                    value: d.id,
                                    child: Text(d.name),
                                  ))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedDriverId = val),
                          validator: (val) => val == null ? 'Select a driver' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Start Point
                    TextFormField(
                      controller: _startPointController,
                      decoration: const InputDecoration(
                        labelText: 'Start Point',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Enter start point' : null,
                    ),
                    const SizedBox(height: 16),
                    // Destination
                    TextFormField(
                      controller: _destinationController,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Enter destination' : null,
                    ),
                    const SizedBox(height: 16),
                    // Distance
                    TextFormField(
                      controller: _distanceController,
                      decoration: const InputDecoration(
                        labelText: 'Distance (km)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    // Start Time
                    ListTile(
                      title: Text('Start Time: ${_startTime.toLocal().toString().split(' ')[0]}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickStartTime,
                    ),
                    const SizedBox(height: 16),
                    // End Time
                    ListTile(
                      title: Text(
                        'End Time: ${_endTime != null ? _endTime!.toLocal().toString().split(' ')[0] : 'Not set'}',
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickEndTime,
                    ),
                    const SizedBox(height: 16),
                    // Status
                    DropdownButtonFormField<TripStatus>(
                      value: _status,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: TripStatus.values
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _status = val);
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveTrip,
                      child: const Text('Save Trip'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
