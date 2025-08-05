// ================================
// lib/core/services/auth_service.dart
// ================================
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_database/firebase_database.dart';
import 'storage_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseDatabase _database = FirebaseDatabase.instance;
  final StorageService _storageService = StorageService();

  // Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Email/Password Login
  Future<Map<String, dynamic>> loginWithEmailPassword(String email, String password) async {
    try {
      print('🔵 Starting Firebase Auth login...');

      // Login with Firebase
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        print('🟢 Firebase Auth successful');

        // Get ID token
        final String? idToken = await user.getIdToken();
        if (idToken == null || idToken.isEmpty) {
          throw 'Gagal mendapatkan token autentikasi';
        }

        print('🟡 Getting user data from Realtime Database...');

        // Get user data from Realtime Database
        final userSnapshot = await _database.ref('users/${user.uid}').get();
        Map<String, dynamic> userData;

        if (userSnapshot.exists) {
          print('🟢 User exists in database');
          userData = Map<String, dynamic>.from(userSnapshot.value as Map);
          userData['id'] = user.uid;

          // Convert ServerValue.timestamp to actual timestamp if needed
          userData = _processTimestamps(userData);
        } else {
          print('🟡 User not found, creating new user...');

          // Create user document if doesn't exist
          final newUserData = {
            'id': user.uid,
            'name': user.displayName ?? 'User',
            'email': user.email ?? email,
            'phone': '',
            'provider': 'email',
            'is_active': true,
            'created_at': ServerValue.timestamp,
            'updated_at': ServerValue.timestamp,
          };

          await _database.ref('users/${user.uid}').set(newUserData);

          // Wait a moment for Firebase to process the timestamp
          await Future.delayed(Duration(milliseconds: 500));

          // Get the user data back with resolved timestamps
          final newUserSnapshot = await _database.ref('users/${user.uid}').get();
          if (newUserSnapshot.exists) {
            userData = Map<String, dynamic>.from(newUserSnapshot.value as Map);
            userData['id'] = user.uid;
            userData = _processTimestamps(userData);
          } else {
            // Fallback if still not found
            userData = {
              'id': user.uid,
              'name': user.displayName ?? 'User',
              'email': user.email ?? email,
              'phone': '',
              'provider': 'email',
              'is_active': true,
              'created_at': DateTime.now().millisecondsSinceEpoch,
              'updated_at': DateTime.now().millisecondsSinceEpoch,
            };
          }
        }

        print('🟡 Saving to local storage...');

        // Save token and user data locally
        await _storageService.saveToken(idToken);
        await _storageService.saveUserData(userData);

        print('🟢 Login completed successfully');

        return {
          'success': true,
          'user': userData,
          'message': 'Login berhasil'
        };
      }

      throw 'Login gagal';
    } on FirebaseAuthException catch (e) {
      print('🔴 Firebase Auth Error: ${e.code}');
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      print('🔴 General Error: $e');
      throw e.toString();
    }
  }

  // Email/Password Registration
  Future<Map<String, dynamic>> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      print('🔵 Starting registration...');

      // Register with Firebase
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        print('🟢 Firebase registration successful');

        // Update display name
        await user.updateDisplayName(name);

        // Get ID token
        final String? idToken = await user.getIdToken();
        if (idToken == null || idToken.isEmpty) {
          throw 'Gagal mendapatkan token autentikasi';
        }

        print('🟡 Creating user profile in database...');

        // Create user document in Realtime Database
        final newUserData = {
          'id': user.uid,
          'name': name,
          'email': email,
          'phone': phone,
          'provider': 'email',
          'is_active': true,
          'created_at': ServerValue.timestamp,
          'updated_at': ServerValue.timestamp,
        };

        await _database.ref('users/${user.uid}').set(newUserData);

        // Wait for Firebase to process timestamp
        await Future.delayed(Duration(milliseconds: 500));

        // Get the created user data with resolved timestamps
        final userSnapshot = await _database.ref('users/${user.uid}').get();
        Map<String, dynamic> userData;

        if (userSnapshot.exists) {
          userData = Map<String, dynamic>.from(userSnapshot.value as Map);
          userData['id'] = user.uid;
          userData = _processTimestamps(userData);
        } else {
          // Fallback data
          userData = {
            'id': user.uid,
            'name': name,
            'email': email,
            'phone': phone,
            'provider': 'email',
            'is_active': true,
            'created_at': DateTime.now().millisecondsSinceEpoch,
            'updated_at': DateTime.now().millisecondsSinceEpoch,
          };
        }

        // Save token and user data locally
        await _storageService.saveToken(idToken);
        await _storageService.saveUserData(userData);

        print('🟢 Registration completed successfully');

        return {
          'success': true,
          'user': userData,
          'message': 'Registrasi berhasil'
        };
      }

      throw 'Registrasi gagal';
    } on FirebaseAuthException catch (e) {
      print('🔴 Firebase Registration Error: ${e.code}');
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      print('🔴 Registration Error: $e');
      throw e.toString();
    }
  }

  // Google Sign In
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      print('🔵 Starting Google Sign In...');

      // Clear previous sign in
      await _googleSignIn.signOut();

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw 'Login Google dibatalkan';
      }

      print('🟡 Google user signed in: ${googleUser.email}');

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Validate tokens
      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        throw 'Gagal mendapatkan token dari Google';
      }

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🟡 Signing in with Firebase credential...');

      // Sign in with Firebase
      final userCredential = await _firebaseAuth.signInWithCredential(credential);

      final user = userCredential.user;
      if (user != null) {
        final userEmail = user.email;
        if (userEmail == null || userEmail.isEmpty) {
          throw 'Email tidak tersedia dari akun Google';
        }

        // Get ID token
        final String? idToken = await user.getIdToken(true);
        if (idToken == null || idToken.isEmpty) {
          throw 'Gagal mendapatkan token autentikasi dari Google';
        }

        print('🟡 Checking user in database...');

        // Check if user exists in Realtime Database
        final userSnapshot = await _database.ref('users/${user.uid}').get();
        Map<String, dynamic> userData;

        if (userSnapshot.exists) {
          print('🟢 Existing Google user found');

          // Update existing user
          userData = Map<String, dynamic>.from(userSnapshot.value as Map);
          userData['id'] = user.uid;
          userData = _processTimestamps(userData);

          // Update last login
          await _database.ref('users/${user.uid}').update({
            'updated_at': ServerValue.timestamp
          });
        } else {
          print('🟡 Creating new Google user...');

          // Create new user
          final newUserData = {
            'id': user.uid,
            'name': user.displayName ?? 'Google User',
            'email': userEmail,
            'phone': '',
            'provider': 'google',
            'is_active': true,
            'created_at': ServerValue.timestamp,
            'updated_at': ServerValue.timestamp,
          };

          await _database.ref('users/${user.uid}').set(newUserData);

          // Wait for Firebase to process timestamp
          await Future.delayed(Duration(milliseconds: 500));

          // Get the created user data
          final newUserSnapshot = await _database.ref('users/${user.uid}').get();
          if (newUserSnapshot.exists) {
            userData = Map<String, dynamic>.from(newUserSnapshot.value as Map);
            userData['id'] = user.uid;
            userData = _processTimestamps(userData);
          } else {
            // Fallback data
            userData = {
              'id': user.uid,
              'name': user.displayName ?? 'Google User',
              'email': userEmail,
              'phone': '',
              'provider': 'google',
              'is_active': true,
              'created_at': DateTime.now().millisecondsSinceEpoch,
              'updated_at': DateTime.now().millisecondsSinceEpoch,
            };
          }
        }

        // Save token and user data locally
        await _storageService.saveToken(idToken);
        await _storageService.saveUserData(userData);

        print('🟢 Google Sign In completed successfully');

        return {
          'success': true,
          'user': userData,
          'message': 'Login Google berhasil'
        };
      }

      throw 'Login Google gagal';
    } on FirebaseAuthException catch (e) {
      await _googleSignIn.signOut();
      print('🔴 Google Sign In Firebase Error: ${e.code}');
      throw _handleFirebaseAuthError(e);
    } catch (e) {
      await _googleSignIn.signOut();
      print('🔴 Google Sign In Error: $e');
      throw e.toString();
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      print('🔵 Starting logout...');

      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);

      // Clear local data
      await _storageService.clearAllData();

      print('🟢 Logout completed successfully');
    } catch (e) {
      print('🔴 Logout error: $e');

      // Continue with local cleanup even if logout fails
      await _storageService.clearAllData();
      throw 'Logout error: ${e.toString()}';
    }
  }

  // Reset Password
  Future<void> resetPassword(String email) async {
    try {
      print('🔵 Sending password reset email to: $email');
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      print('🟢 Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      print('🔴 Password reset error: ${e.code}');
      throw _handleFirebaseAuthError(e);
    }
  }

  // Update Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      print('🔵 Updating profile...');

      final user = _firebaseAuth.currentUser;
      if (user == null) throw 'User tidak terautentikasi';

      // Update display name if provided
      if (profileData['name'] != null) {
        await user.updateDisplayName(profileData['name']);
        print('🟡 Display name updated');
      }

      // Update Realtime Database
      final updateData = {
        ...profileData,
        'updated_at': ServerValue.timestamp,
      };

      await _database.ref('users/${user.uid}').update(updateData);
      print('🟡 Database updated');

      // Wait for Firebase to process timestamp
      await Future.delayed(Duration(milliseconds: 300));

      // Get updated data
      final userSnapshot = await _database.ref('users/${user.uid}').get();
      Map<String, dynamic> userData;

      if (userSnapshot.exists) {
        userData = Map<String, dynamic>.from(userSnapshot.value as Map);
        userData['id'] = user.uid;
        userData = _processTimestamps(userData);
      } else {
        throw 'Failed to get updated user data';
      }

      // Update local storage
      await _storageService.saveUserData(userData);

      print('🟢 Profile updated successfully');

      return {
        'success': true,
        'user': userData,
        'message': 'Profil berhasil diperbarui'
      };
    } catch (e) {
      print('🔴 Profile update error: $e');
      throw e.toString();
    }
  }

  // Helper method to process timestamps from Firebase
  Map<String, dynamic> _processTimestamps(Map<String, dynamic> data) {
    final processedData = Map<String, dynamic>.from(data);

    // Process created_at
    if (processedData['created_at'] is Map) {
      final timestamp = processedData['created_at'] as Map;
      if (timestamp['.sv'] == 'timestamp') {
        processedData['created_at'] = DateTime.now().millisecondsSinceEpoch;
      }
    }

    // Process updated_at
    if (processedData['updated_at'] is Map) {
      final timestamp = processedData['updated_at'] as Map;
      if (timestamp['.sv'] == 'timestamp') {
        processedData['updated_at'] = DateTime.now().millisecondsSinceEpoch;
      }
    }

    return processedData;
  }

  // Handle Firebase Auth Errors
  String _handleFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
        return 'Password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan.';
      case 'user-disabled':
        return 'Akun telah dinonaktifkan.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'requires-recent-login':
        return 'Silakan login ulang untuk melakukan operasi ini.';
      default:
        return 'Terjadi kesalahan: ${e.message ?? 'Coba lagi.'}';
    }
  }
}