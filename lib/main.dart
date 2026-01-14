import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/vehicle_list_screen.dart';
import 'screens/driver_list_screen.dart';
import 'screens/profile_screen.dart';
import './services/auth_service.dart';
import './models/user_model.dart' as user_model;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Conversion helper
  user_model.User convertAppUserToUser(AppUser appUser) {
    print("AppUser: ${appUser.role}");

    // Map AppUser role to user_model.UserRole
    user_model.UserRole role;
    if (appUser.role.toString().contains('admin')) {
      role = user_model.UserRole.admin;
    } else {
      role = user_model.UserRole.driver;
    }

    return user_model.User(
      id: appUser.id,
      name: appUser.name,
      email: appUser.email,
      role: role,
      createdAt: DateTime.now(), // Replace with actual timestamp if available
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FleetWatch',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,

      home: StreamBuilder<fb.User?>(
        stream: fb.FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            // User is logged in, fetch AppUser from Firestore
            return FutureBuilder<AppUser?>(
              future: AuthService().getAppUser(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                if (userSnapshot.hasData && userSnapshot.data != null) {
                  // Convert AppUser -> User before passing
                  final user = convertAppUserToUser(userSnapshot.data!);
                  return DashboardScreen(user: user);
                } else {
                  // No AppUser found in Firestore
                  return const LoginScreen();
                }
              },
            );
          } else {
            // User not logged in
            return const LoginScreen();
          }
        },
      ),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/vehicles': (context) => const VehicleListScreen(),
        '/drivers': (context) => const DriverListScreen(),
        '/profile': (context) => const ProfileScreen(),
        // '/trips': (context) => const TripsListScreen(),
      },
    );
  }
}
