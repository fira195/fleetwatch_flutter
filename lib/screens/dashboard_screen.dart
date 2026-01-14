import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/dashboard_service.dart';
import '../widgets/admin_dashboard.dart';
import '../widgets/driver_dashboard.dart';

class DashboardScreen extends StatefulWidget {
  final User user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? stats;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    print(widget.user);
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => isLoading = true);
    stats = await DashboardService().loadStats(widget.user);
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStats, // 🔁 manual reload
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(
                context,
              ).pushNamed('/profile'); // navigate to profiles
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: widget.user.role == UserRole.admin
                  ? AdminDashboard(user: widget.user, statistics: stats ?? {})
                  : DriverDashboard(user: widget.user, statistics: stats ?? {}),
            ),
    );
  }
}
