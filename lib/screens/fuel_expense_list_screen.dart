import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/fuel_entry_model.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';
import 'fuel_entry_form_screen.dart';

class FuelEntriesListScreen extends StatefulWidget {
  final User currentUser;

  const FuelEntriesListScreen({super.key, required this.currentUser});

  @override
  State<FuelEntriesListScreen> createState() => _FuelEntriesListScreenState();
}

class _FuelEntriesListScreenState extends State<FuelEntriesListScreen> {
  final FirestoreService _firestore = FirestoreService.instance;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  String _searchText = '';
  DateTime? _startDate;
  DateTime? _endDate;

  final TextEditingController _searchController = TextEditingController();

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime.now().subtract(const Duration(days: 365 * 5)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  Color _costColor(double cost) => cost > 100 ? Colors.red : Colors.green;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fuel Entries'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () => showModalBottomSheet(
              context: context,
              builder: (_) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: Text('Start Date: ${_startDate != null ? _dateFormat.format(_startDate!) : 'Any'}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickStartDate,
                    ),
                    ListTile(
                      title: Text('End Date: ${_endDate != null ? _dateFormat.format(_endDate!) : 'Any'}'),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickEndDate,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Apply Filters'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by driver or vehicle...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: _searchText.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchText = '');
                        },
                      )
                    : null,
              ),
              onChanged: (val) => setState(() => _searchText = val.toLowerCase()),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<FuelEntryWithDetails>>(
        stream: _firestore.getFuelEntriesWithDetails(
          driverId: widget.currentUser.id,
          startDate: _startDate,
          endDate: _endDate,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No fuel entries yet'));
          }

          // Apply search filter
          final entries = snapshot.data!.where((e) {
            final driverName = e.driver?.name.toLowerCase() ?? '';
            final vehiclePlate = e.vehicle?.plateNumber.toLowerCase() ?? '';
            return driverName.contains(_searchText) || vehiclePlate.contains(_searchText);
          }).toList();

          if (entries.isEmpty) {
            return const Center(child: Text('No results match your search/filter'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final e = entries[index];
              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(
                    '${e.fuelEntry.liters} L - \$${e.fuelEntry.cost}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _costColor(e.fuelEntry.cost),
                    ),
                  ),
                  subtitle: Text(
                    'Vehicle: ${e.vehicle?.plateNumber ?? e.fuelEntry.vehicleId} (${e.vehicle?.model ?? ''})\n'
                    'Driver: ${e.driver?.name ?? e.fuelEntry.driverId}\n'
                    'Date: ${_dateFormat.format(e.fuelEntry.date)}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Delete Fuel Entry'),
                          content: const Text('Are you sure you want to delete this fuel entry?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel')),
                            TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete', style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await _firestore.deleteFuelEntry(e.fuelEntry.id);
                      }
                    },
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FuelEntryFormScreen(
                        fuelEntry: e.fuelEntry,
                        currentUser: widget.currentUser,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FuelEntryFormScreen(currentUser: widget.currentUser),
          ),
        ),
      ),
    );
  }
}
