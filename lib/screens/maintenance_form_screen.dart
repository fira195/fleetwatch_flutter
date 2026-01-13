import 'package:flutter/material.dart';
import '../models/maintenance_reminder_model.dart';
import '../models/vehicle_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class MaintenanceFormScreen extends StatefulWidget {
  final MaintenanceReminder? maintenanceReminder; // null = new
  final User currentUser;

  const MaintenanceFormScreen({
    super.key,
    this.maintenanceReminder,
    required this.currentUser,
  });

  @override
  State<MaintenanceFormScreen> createState() => _MaintenanceFormScreenState();
}

class _MaintenanceFormScreenState extends State<MaintenanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService.instance;

  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _selectedVehicleId;
  DateTime _selectedDate = DateTime.now();
  MaintenanceStatus _selectedStatus = MaintenanceStatus.upcoming;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // If editing, populate the fields
    if (widget.maintenanceReminder != null) {
      final reminder = widget.maintenanceReminder!;
      _selectedVehicleId = reminder.vehicleId;
      _descriptionController.text = reminder.description;
      _notesController.text = reminder.notes ?? '';
      _selectedDate = reminder.scheduledDate;
      _selectedStatus = reminder.status;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveMaintenanceReminder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final reminder = MaintenanceReminder(
      id: widget.maintenanceReminder?.id ?? '',
      vehicleId: _selectedVehicleId!,
      description: _descriptionController.text.trim(),
      scheduledDate: _selectedDate,
      status: _selectedStatus,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      if (widget.maintenanceReminder == null) {
        await _firestoreService.addMaintenanceReminder(reminder);
      } else {
        await _firestoreService.updateMaintenanceReminder(reminder.id, reminder);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMaintenanceReminder() async {
    if (widget.maintenanceReminder == null) return;

    setState(() => _isLoading = true);
    try {
      await _firestoreService.deleteMaintenanceReminder(widget.maintenanceReminder!.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.maintenanceReminder == null
            ? 'Add Maintenance'
            : 'Edit Maintenance'),
        actions: [
          if (widget.maintenanceReminder != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteMaintenanceReminder,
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
                    // Vehicle dropdown
                    StreamBuilder<List<Vehicle>>(
                      stream: _firestoreService.getVehiclesStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final vehicles = snapshot.data!;
                        final vehicleIds = vehicles.map((v) => v.id).toList();

                        // Ensure selected vehicle exists
                        final dropdownValue = vehicleIds.contains(_selectedVehicleId)
                            ? _selectedVehicleId
                            : (vehicles.isNotEmpty ? vehicles.first.id : null);

                        if (_selectedVehicleId == null && dropdownValue != null) {
                          _selectedVehicleId = dropdownValue;
                        }

                        return DropdownButtonFormField<String>(
                          value: dropdownValue,
                          decoration: const InputDecoration(
                            labelText: 'Vehicle',
                            border: OutlineInputBorder(),
                          ),
                          items: vehicles
                              .map((v) => DropdownMenuItem(
                                    value: v.id,
                                    child: Text('${v.plateNumber} (${v.model})'),
                                  ))
                              .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedVehicleId = val),
                          validator: (val) =>
                              val == null ? 'Please select a vehicle' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val == null || val.isEmpty ? 'Enter description' : null,
                    ),
                    const SizedBox(height: 16),
                    // Notes
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    // Scheduled Date
                    ListTile(
                      title: Text(
                          'Scheduled Date: ${_selectedDate.toLocal().toString().split(' ')[0]}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: 16),
                    // Status
                    DropdownButtonFormField<MaintenanceStatus>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: MaintenanceStatus.values
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.name),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _saveMaintenanceReminder,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
