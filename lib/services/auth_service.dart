import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';


enum UserRole { admin, driver }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] == 'admin' ? UserRole.admin : UserRole.driver,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'role': role == UserRole.admin ? 'admin' : 'driver',
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    };
  }
}

class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user from Firebase Auth
  fb.User? get currentUser => _auth.currentUser;

  // Get current AppUser from Firestore
  Future<AppUser?> getAppUser() async {
    final fbUser = currentUser;
    if (fbUser == null) return null;
    final doc = await _firestore.collection('users').doc(fbUser.uid).get();
    if (!doc.exists) return null;
    return AppUser.fromFirestore(doc);
  }

  // Sign in
  Future<String?> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      // Optional: check Firestore user exists
      final userDoc =
          await _firestore.collection('users').doc(cred.user!.uid).get();
      if (!userDoc.exists) {
        return 'No user record found. Contact admin.';
      }
      return null; // success
    } on fb.FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Try again.';
    }
  }

  // Register
  Future<String?> register(
      {required String email,
      required String password,
      required String name,
      required UserRole role}) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);

      // Save user in Firestore
      final user = AppUser(
        id: cred.user!.uid,
        name: name,
        email: email,
        role: role,
      );
      await _firestore.collection('users').doc(user.id).set(user.toFirestore());

      return null; // success
    } on fb.FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'Something went wrong. Try again.';
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

    Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("No user logged in");

    // Re-authenticate
    final cred = fb.EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(cred);

    // Update password
    await user.updatePassword(newPassword);
  }

  // Update name in Firestore
  Future<void> updateName(String newName) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("No user logged in");

    await _firestore.collection('users').doc(user.uid).update({
      'name': newName,
    });
  }

// Send password reset email
Future<String?> sendPasswordReset(String email) async {
  try {
    await _auth.sendPasswordResetEmail(email: email.trim());
    return null; // success
  } on fb.FirebaseAuthException catch (e) {
    return e.message;
  } catch (e) {
    return 'Something went wrong. Try again.';
  }
}


  /// ✅ Google Sign-In
  Future<String?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return 'Google Sign-In canceled';

      final googleAuth = await googleUser.authentication;

      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);

      // Check Firestore for existing user
      final userDoc =
          await _firestore.collection('users').doc(userCred.user!.uid).get();

      if (!userDoc.exists) {
        // Optional: create new user in Firestore
        final newUser = AppUser(
          id: userCred.user!.uid,
          name: userCred.user!.displayName ?? '',
          email: userCred.user!.email ?? '',
          role: UserRole.admin, // default role
        );
        await _firestore.collection('users').doc(newUser.id).set(newUser.toFirestore());
      }

      return null; // success
    } on fb.FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

}
