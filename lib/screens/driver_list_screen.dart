import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'driver_form_screen.dart';

class DriverListScreen extends StatefulWidget {
  const DriverListScreen({super.key});

  @override
  State<DriverListScreen> createState() => _DriverListScreenState();
}

class _DriverListScreenState extends State<DriverListScreen> {
  String _searchQuery = '';
  bool? _isActiveFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drivers'),
        actions: [
          if (_isActiveFilter != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _isActiveFilter = null),
            ),
          PopupMenuButton<bool>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) => setState(() => _isActiveFilter = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: true, child: Text('Active')),
              const PopupMenuItem(value: false, child: Text('Inactive')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<User>>(
              stream: FirestoreService.instance.getDriversStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                var drivers = snapshot.data!;
                // Filter by search
                if (_searchQuery.isNotEmpty) {
                  drivers = drivers.where((d) =>
                    d.name.toLowerCase().contains(_searchQuery) ||
                    d.email.toLowerCase().contains(_searchQuery)
                  ).toList();
                }
                // Filter by active/inactive
                if (_isActiveFilter != null) {
                  drivers = drivers.where((d) => d.isActive == _isActiveFilter).toList();
                }

                if (drivers.isEmpty) {
                  return const Center(child: Text('No drivers found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: drivers.length,
                  itemBuilder: (_, i) => ListTile(
                    title: Text(drivers[i].name),
                    subtitle: Text(drivers[i].email),
                    trailing: Text(drivers[i].isActive ? 'ACTIVE' : 'INACTIVE'),
                    onTap: () => _openForm(drivers[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () => _openForm(null),
      //   child: const Icon(Icons.add),
      // ),
    );
  }

  void _openForm(User? driver) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DriverFormScreen(driver: driver),
      ),
    );
    if (result == true) setState(() {}); // refresh list
  }
}
