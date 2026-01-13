import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'models/user_model.dart';
import 'screens/vehicle_list_screen.dart';
import 'screens/driver_list_screen.dart';
import 'screens/trip_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FleetWatch',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(), // start at login
      routes: {
        '/register': (context) => const RegisterScreen(),
        '/vehicles': (context) => const VehicleListScreen(),
        '/drivers': (context) => DriverListScreen(), // <<-- Add this
        // '/trips': (context) => const TripsListScreen(), // ✅ add this
        // We don't define dashboard as a named route, we'll pass the User object directly
      },
    );
  }
}
