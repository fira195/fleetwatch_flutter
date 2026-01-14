import 'package:flutter/material.dart';
import './widgets.dart';
import '../models/user_model.dart';
import '../screens/fuel_expense_list_screen.dart';
import '../screens/maintenance_list_screen.dart';
import '../screens/trip_list_screen.dart';

class AdminDashboard extends StatelessWidget {
  final User user;

  final Map<String, dynamic> statistics;

  const AdminDashboard({
    super.key,
    required this.user,
    required this.statistics,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveDashboardLayout(
      greeting: _buildGreeting(context),
      statCards: _buildStatCards(),
      navigationTiles: _buildNavigationTiles(context),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, ${user.name}!',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Fleet Administrator Dashboard',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  List<Widget> _buildStatCards() {
    return [
      StatCard(
        icon: Icons.directions_car,
        number: '${statistics['totalVehicles'] ?? 0}',
        label: 'Total Vehicles',
        iconColor: const Color(0xFF1976D2),
      ),
      StatCard(
        icon: Icons.trip_origin,
        number: '${statistics['totalTrips'] ?? 0}',
        label: 'Trips This Week',
        iconColor: const Color(0xFF4CAF50),
      ),
      StatCard(
        icon: Icons.attach_money,
        number: '\$${statistics['totalFuelCost'] ?? 0}',
        label: 'Total Fuel Cost',
        iconColor: const Color(0xFFF57C00),
      ),
      StatCard(
        icon: Icons.build,
        number: '${statistics['upcomingMaintenance'] ?? 0}',
        label: 'Maintenance',
        iconColor: const Color(0xFFF44336),
      ),
    ];
  }

  List<Widget> _buildNavigationTiles(BuildContext context) {
    return [
      NavigationTile(
        icon: Icons.directions_car,
        title: 'Vehicles',
        subtitle: 'Manage fleet vehicles and assignments',
        iconColor: const Color(0xFF1976D2),
        onTap: () {
          Navigator.of(context).pushNamed('/vehicles');
        },
      ),
      NavigationTile(
        icon: Icons.trip_origin,
        title: 'Trips',
        subtitle: 'View and manage all trips',
        iconColor: const Color(0xFF4CAF50),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TripsListScreen(currentUser: user),
            ),
          );
        },
      ),
      NavigationTile(
        icon: Icons.local_gas_station,
        title: 'Fuel & Expenses',
        subtitle: 'Track fuel costs and expenses',
        iconColor: const Color(0xFFF57C00),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FuelEntriesListScreen(currentUser: user),
            ),
          );
        },
      ),

      NavigationTile(
        icon: Icons.build,
        title: 'Maintenance',
        subtitle: 'Schedule and track maintenance',
        iconColor: const Color(0xFFF44336),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MaintenanceListScreen(
                currentUser: user, // pass the current user here
              ),
            ),
          );
        },
      ),
      NavigationTile(
        icon: Icons.people,
        title: 'Drivers',
        subtitle: 'Manage driver accounts',
        iconColor: const Color(0xFF9C27B0),
        onTap: () {
          Navigator.of(context).pushNamed('/drivers');
        },
      ),
      // NavigationTile(
      //   icon: Icons.supervised_user_circle,
      //   title: 'Profile',
      //   subtitle: 'View and manage your profile',
      //   iconColor: const Color(0xFF607D8B),
      //   onTap: () {
      //     Navigator.of(context).pushNamed('/profile');
      //   },
      // ),
    ];
  }
}
