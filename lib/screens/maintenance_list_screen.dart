import 'package:flutter/material.dart';
import '../models/maintenance_reminder_model.dart';
import '../services/firestore_service.dart';
import 'maintenance_form_screen.dart';
import '../models/user_model.dart';

class MaintenanceListScreen extends StatefulWidget {
  final User currentUser;

  const MaintenanceListScreen({super.key, required this.currentUser});

  @override
  State<MaintenanceListScreen> createState() => _MaintenanceListScreenState();
}

class _MaintenanceListScreenState extends State<MaintenanceListScreen> {
  MaintenanceStatus? _selectedStatus;
  String _searchQuery = '';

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
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          // List of reminders
          Expanded(
            child: StreamBuilder<List<MaintenanceReminder>>(
              stream: FirestoreService.instance.getMaintenanceRemindersStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var reminders = snapshot.data!;

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  reminders = reminders.where((r) {
                    return r.description.toLowerCase().contains(_searchQuery) ||
                        r.vehicleId.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Apply filter
                if (_selectedStatus != null) {
                  reminders =
                      reminders.where((r) => r.status == _selectedStatus).toList();
                }

                if (reminders.isEmpty) {
                  return const Center(child: Text('No maintenance reminders found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: reminders.length,
                  itemBuilder: (_, i) {
                    final reminder = reminders[i];
                    return ListTile(
                      title: Text(reminder.description),
                      subtitle: Text(
                        'Vehicle: ${reminder.vehicleId}\n'
                        'Date: ${reminder.scheduledDate.toLocal().toString().split(' ')[0]}\n'
                        'Status: ${reminder.status.name.toUpperCase()}',
                      ),
                      onTap: () => _openForm(reminder),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await FirestoreService.instance
                              .deleteMaintenanceReminder(reminder.id);
                        },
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
