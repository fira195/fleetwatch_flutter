import 'package:flutter/material.dart';
import '../models/fuel_entry_model.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';

class FuelEntryFormScreen extends StatefulWidget {
  final FuelEntry? fuelEntry;
  final User currentUser;

  const FuelEntryFormScreen({super.key, this.fuelEntry, required this.currentUser});

  @override
  State<FuelEntryFormScreen> createState() => _FuelEntryFormScreenState();
}

class _FuelEntryFormScreenState extends State<FuelEntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirestoreService.instance;

  late TextEditingController _costController;
  late TextEditingController _litersController;
  late TextEditingController _notesController;

  String? _vehicleId;
  DateTime _date = DateTime.now();
  List<Vehicle> _vehicles = [];

  @override
  void initState() {
    super.initState();
    _costController = TextEditingController(text: widget.fuelEntry?.cost.toString() ?? '');
    _litersController = TextEditingController(text: widget.fuelEntry?.liters.toString() ?? '');
    _notesController = TextEditingController(text: widget.fuelEntry?.notes ?? '');
    _vehicleId = widget.fuelEntry?.vehicleId;

    _loadVehicles();
  }

  void _loadVehicles() async {
    final vehicles = await _firestore.getVehiclesStream().first;
    setState(() {
      _vehicles = vehicles.where((v) => v.status == VehicleStatus.active).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.fuelEntry != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Fuel Entry' : 'Add Fuel Entry')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _vehicleId,
                decoration: const InputDecoration(labelText: 'Vehicle'),
                items: _vehicles
                    .map((v) => DropdownMenuItem(value: v.id, child: Text(v.plateNumber)))
                    .toList(),
                onChanged: (val) => setState(() => _vehicleId = val),
                validator: (val) => val == null ? 'Select vehicle' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _costController,
                decoration: const InputDecoration(labelText: 'Cost'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Enter cost' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _litersController,
                decoration: const InputDecoration(labelText: 'Liters'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.isEmpty ? 'Enter liters' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveFuel,
                child: Text(isEdit ? 'Update' : 'Add'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveFuel() async {
    if (!_formKey.currentState!.validate() || _vehicleId == null) return;

    final entry = FuelEntry(
      id: widget.fuelEntry?.id ?? '',
      vehicleId: _vehicleId!,
      driverId: widget.currentUser.id,
      liters: double.parse(_litersController.text),
      cost: double.parse(_costController.text),
      date: _date,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    if (widget.fuelEntry == null) {
      await _firestore.addFuelEntry(entry);
    } else {
      await _firestore.updateFuelEntry(entry.id, entry);
    }

    Navigator.pop(context, true);
  }
}
