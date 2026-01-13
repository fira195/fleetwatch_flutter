import 'package:flutter/material.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';
import 'vehicle_form_screen.dart';

class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({super.key});

  @override
  State<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends State<VehicleListScreen> {
  VehicleStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicles'),
        actions: [
          if (_selectedStatus != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _selectedStatus = null),
            ),
          PopupMenuButton<VehicleStatus>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) => setState(() => _selectedStatus = status),
            itemBuilder: (_) => VehicleStatus.values
                .map((status) => PopupMenuItem(
                      value: status,
                      child: Text(status.name.toUpperCase()),
                    ))
                .toList(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by plate or model',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Vehicle>>(
              stream: FirestoreService.instance.getVehiclesStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var vehicles = snapshot.data!;
                // Filter by search
                if (_searchQuery.isNotEmpty) {
                  vehicles = vehicles
                      .where((v) =>
                          v.plateNumber.toLowerCase().contains(_searchQuery) ||
                          v.model.toLowerCase().contains(_searchQuery))
                      .toList();
                }
                // Filter by status
                if (_selectedStatus != null) {
                  vehicles = vehicles.where((v) => v.status == _selectedStatus).toList();
                }

                if (vehicles.isEmpty) {
                  return const Center(child: Text('No vehicles found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: vehicles.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(vehicles[i].plateNumber),
                    subtitle: Text(vehicles[i].model),
                    trailing: Text(vehicles[i].status.name.toUpperCase()),
                    onTap: () => _openForm(vehicles[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openForm(Vehicle? vehicle) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VehicleFormScreen(vehicle: vehicle),
      ),
    );
    if (result == true) setState(() {}); // refresh list
  }
}
