import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import './dashboard_screen.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import './forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // 1️⃣ Sign in
    final error = await _authService.signIn(
      _emailController.text,
      _passwordController.text,
    );

    if (error != null) {
      setState(() {
        _errorMessage = error;
        _isLoading = false;
      });
      return;
    }

    // 2️⃣ Fetch user document from Firestore
    final userDoc = await FirestoreService.instance.getDocument(
      collection: 'users',
      docId: _authService.currentUser!.uid,
    );

    if (!userDoc.exists) {
      setState(() {
        _errorMessage = 'User not found in database';
        _isLoading = false;
      });
      return;
    }

    final user = User.fromFirestore(userDoc);

    setState(() {
      _isLoading = false;
    });

    // 3️⃣ Navigate to Dashboard
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => DashboardScreen(user: user)),
    );
  }

  void _navigateToRegister() {
    Navigator.of(context).pushNamed('/register');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Icon(
                    Icons.local_shipping,
                    size: 80,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'FleetWatch',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 48),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(labelText: 'Email'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Enter email'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Enter password'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        if (_errorMessage != null)
                          Text(
                            _errorMessage!,
                            style: const TextStyle(color: Colors.red),
                          ),

                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: const Text('Forgot Password?'),
                        ),

                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text('Login'),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            icon: Image.asset(
                              'assets/google.png', // small Google logo in assets
                              height: 24,
                              width: 24,
                            ),
                            label: const Text(
                              "Continue with Google",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.grey),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _isLoading
                                ? null
                                : () async {
                                    setState(() => _isLoading = true);
                                    final error = await _authService
                                        .signInWithGoogle();
                                    if (error != null) {
                                      setState(() {
                                        _errorMessage = error;
                                        _isLoading = false;
                                      });
                                      return;
                                    }

                                    // Fetch user doc after Google Sign-In
                                    final userDoc = await FirestoreService
                                        .instance
                                        .getDocument(
                                          collection: 'users',
                                          docId: _authService.currentUser!.uid,
                                        );

                                    if (!userDoc.exists) {
                                      setState(() {
                                        _errorMessage =
                                            'User not found in database';
                                        _isLoading = false;
                                      });
                                      return;
                                    }

                                    final user = User.fromFirestore(userDoc);

                                    setState(() => _isLoading = false);

                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DashboardScreen(user: user),
                                      ),
                                    );
                                  },
                          ),
                        ),

                        TextButton(
                          onPressed: _navigateToRegister,
                          child: const Text('Don\'t have an account? Register'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
