import 'package:flutter/material.dart';
import './widgets.dart';
import '../models/user_model.dart';

class DriverDashboard extends StatelessWidget {
  final User user;
  final Map<String, dynamic> statistics;

  const DriverDashboard({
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
          'Driver Dashboard',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStatCards() {
    return [
      StatCard(
        icon: Icons.trip_origin,
        number: '${statistics['myTrips'] ?? 0}',
        label: 'Completed Trips',
        iconColor: const Color(0xFF4CAF50),
      ),
      StatCard(
        icon: Icons.directions_car,
        number: '${statistics['myVehicles'] ?? 0}',
        label: 'My Vehicles',
        iconColor: const Color(0xFF1976D2),
      ),
      StatCard(
        icon: Icons.attach_money,
        number: '\$${statistics['myFuelCost'] ?? 0}',
        label: 'My Fuel Cost',
        iconColor: const Color(0xFFF57C00),
      ),
      StatCard(
        icon: Icons.build,
        number: '${statistics['myUpcomingMaintenance'] ?? 0}',
        label: 'My Maintenance',
        iconColor: const Color(0xFFF44336),
      ),
    ];
  }

  List<Widget> _buildNavigationTiles(BuildContext context) {
    return [
      NavigationTile(
        icon: Icons.trip_origin,
        title: 'My Trips',
        subtitle: 'View and manage your trips',
        iconColor: const Color(0xFF4CAF50),
        onTap: () {
          Navigator.of(context).pushNamed('/my-trips');
        },
      ),
      NavigationTile(
        icon: Icons.directions_car,
        title: 'Assigned Vehicles',
        subtitle: 'View your assigned vehicles',
        iconColor: const Color(0xFF1976D2),
        onTap: () {
          Navigator.of(context).pushNamed('/assigned-vehicles');
        },
      ),
      NavigationTile(
        icon: Icons.local_gas_station,
        title: 'Fuel/Expenses',
        subtitle: 'Log fuel purchases and expenses',
        iconColor: const Color(0xFFF57C00),
        onTap: () {
          Navigator.of(context).pushNamed('/my-fuel-expenses');
        },
      ),
      NavigationTile(
        icon: Icons.build,
        title: 'Maintenance',
        subtitle: 'View maintenance schedules',
        iconColor: const Color(0xFFF44336),
        onTap: () {
          Navigator.of(context).pushNamed('/my-maintenance');
        },
      ),
      NavigationTile(
        icon: Icons.person,
        title: 'Profile',
        subtitle: 'Update your profile information',
        iconColor: const Color(0xFF9C27B0),
        onTap: () {
          Navigator.of(context).pushNamed('/profile');
        },
      ),
    ];
  }
}