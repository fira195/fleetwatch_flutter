import 'package:flutter/material.dart';
import '../models/maintenance_reminder_model.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../services/firestore_service.dart';
import 'maintenance_form_screen.dart';

class MaintenanceListScreen extends StatefulWidget {
  final User currentUser;

  const MaintenanceListScreen({super.key, required this.currentUser});

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen> {
  MaintenanceStatus? _selectedStatus;
  String _searchQuery = '';

  Color _statusColor(MaintenanceStatus status) {
    switch (status) {
      case MaintenanceStatus.upcoming:
        return Colors.orange;
      case MaintenanceStatus.completed:
        return Colors.green;
      case MaintenanceStatus.overdue:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Reminders'),
        actions: [
          if (_selectedStatus != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _selectedStatus = null),
            ),
          PopupMenuButton<MaintenanceStatus>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) => setState(() => _selectedStatus = status),
            itemBuilder: (_) => [
              const PopupMenuItem<MaintenanceStatus>(
                value: null,
                child: Text('All'),
              ),
              ...MaintenanceStatus.values.map(
                (status) => PopupMenuItem(
                  value: status,
                  child: Text(status.name.toUpperCase()),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by description or vehicle',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          // List of reminders
          Expanded(
            child: StreamBuilder<List<MaintenanceWithDetails>>(
              stream: FirestoreService.instance.getMaintenanceWithDetails(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var reminders = snapshot.data!;

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  reminders = reminders.where((r) {
                    final vehiclePlate = r.vehicle?.plateNumber ?? '';
                    return r.reminder.description.toLowerCase().contains(_searchQuery) ||
                        vehiclePlate.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Apply status filter
                if (_selectedStatus != null) {
                  reminders = reminders
                      .where((r) => r.reminder.status == _selectedStatus)
                      .toList();
                }

                if (reminders.isEmpty) {
                  return const Center(child: Text('No maintenance reminders found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: reminders.length,
                  itemBuilder: (_, i) {
                    final r = reminders[i];
                    final reminder = r.reminder;
                    final vehicle = r.vehicle;

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Description + Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    reminder.description,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _statusColor(reminder.status),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    reminder.status.name.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Vehicle Info
                            Text(
                              'Vehicle: ${vehicle?.plateNumber ?? reminder.vehicleId} '
                              ' ${vehicle?.model ?? ''}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            // Scheduled Date
                            Text(
                              'Scheduled Date: ${reminder.scheduledDate.toLocal().toString().split(' ')[0]}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 8),
                            // Edit/Delete Buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _openForm(reminder),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Delete Reminder'),
                                        content: const Text(
                                            'Are you sure you want to delete this reminder?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text(
                                              'Delete',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      await FirestoreService.instance
                                          .deleteMaintenanceReminder(reminder.id);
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(null),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openForm(MaintenanceReminder? reminder) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MaintenanceFormScreen(
          currentUser: widget.currentUser,
          maintenanceReminder: reminder,
        ),
      ),
    );
    if (result == true) setState(() {}); // Refresh list after add/edit
  }
}
