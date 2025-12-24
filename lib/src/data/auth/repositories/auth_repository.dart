import 'package:drift/drift.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

import '../../../utils/result.dart';
import '../../database/app_database.dart' hide User;
import '../services/firebase_auth_service.dart';
import '../services/local_auth_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuthService _firebaseAuthService;
  final LocalAuthService _localAuthService;
  final AppDatabase _database;

  AuthRepository({
    required FirebaseAuthService firebaseAuthService,
    required LocalAuthService localAuthService,
    required AppDatabase database,
  }) : _firebaseAuthService = firebaseAuthService,
       _localAuthService = localAuthService,
       _database = database;

  final _log = Logger('AuthRepositoryRemote');

  // Get current Firebase user
  User? get currentFirebaseUser => _firebaseAuthService.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _firebaseAuthService.authStateChanges;

  // Check if signed in
  bool get isSignedIn => _firebaseAuthService.isSignedIn;

  // Sign in with Google
  Future<Result<void>> signInWithGoogle() async {
    try {
      final result = await _firebaseAuthService.signInWithGoogle();
      switch (result) {
        case Ok<UserCredential>():
          _log.info('User logged int');
          final firebaseUser = result.value.user;
          if (firebaseUser == null) {
            return Result.error(Exception("User data not found"));
          }

          // Create or update user in local database
          final user = UserModel(
            id: firebaseUser.uid, // Use Firebase UID as our user ID
            googleId: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            displayName:
                firebaseUser.displayName ?? firebaseUser.email ?? 'User',
            photoUrl: firebaseUser.photoURL,
            createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
            updatedAt: DateTime.now(),
          );

          // Save to local database
          await _database
              .into(_database.users)
              .insert(
                UsersCompanion.insert(
                  id: user.id,
                  googleId: user.googleId,
                  email: user.email,
                  displayName: user.displayName,
                  photoUrl: Value(user.photoUrl),
                  createdAt: user.createdAt,
                  updatedAt: user.updatedAt,
                  lastSyncAt: Value(null),
                ),
                mode: InsertMode.insertOrReplace,
              );

          return Result.ok(null);
        case Error<UserCredential>():
          _log.warning('User login failed! ${result.error}');
          return Result.error(result.error);
      }
    } catch (e) {
      debugPrint('Error in signInWithGoogle repository: $e');
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuthService.signOut();
      await _localAuthService.clearAuthData();
    } catch (e) {
      debugPrint('Error signing out: $e');
      rethrow;
    }
  }

  // Get current user from local database
  Future<UserModel?> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuthService.currentUser;
      if (firebaseUser == null) return null;

      final query = _database.select(_database.users)
        ..where((u) => u.id.equals(firebaseUser.uid));

      final user = await query.getSingleOrNull();
      if (user == null) return null;

      return UserModel(
        id: user.id,
        googleId: user.googleId,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoUrl,
        createdAt: user.createdAt,
        updatedAt: user.updatedAt,
        lastSyncAt: user.lastSyncAt,
      );
    } catch (e) {
      debugPrint('Error getting current user: $e');
      return null;
    }
  }

  // Get Google access token for API calls
  Future<String?> getGoogleAccessToken() async {
    return await _firebaseAuthService.getAccessTokenForScopes([
      'email',
      'profile',
      'https://www.googleapis.com/auth/drive.file', // For Google Drive backup
    ]);
  }

  // Get Firebase ID token for backend
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    return await _firebaseAuthService.getIdToken(forceRefresh: forceRefresh);
  }

  // Request additional Google scopes
  Future<String?> getAccessTokenForScopes(List<String> scopes) async {
    return await _firebaseAuthService.getAccessTokenForScopes(scopes);
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final userId = _firebaseAuthService.currentUser?.uid;
      if (userId != null) {
        // Delete user data from local database
        await (_database.delete(
          _database.users,
        )..where((u) => u.id.equals(userId))).go();
      }

      // Delete Firebase account
      await _firebaseAuthService.deleteAccount();
      await _localAuthService.clearAuthData();
    } catch (e) {
      debugPrint('Error deleting account: $e');
      rethrow;
    }
  }

  // Local Auth methods
  Future<bool> isBiometricAvailable() =>
      _localAuthService.isBiometricAvailable();
  Future<bool> authenticateWithBiometric() =>
      _localAuthService.authenticateWithBiometric();
  Future<void> setPin(String pin) => _localAuthService.setPin(pin);
  Future<bool> verifyPin(String pin) => _localAuthService.verifyPin(pin);
  Future<bool> isPinSet() => _localAuthService.isPinSet();
  Future<void> setBiometricEnabled(bool enabled) =>
      _localAuthService.setBiometricEnabled(enabled);
  Future<bool> isBiometricEnabled() => _localAuthService.isBiometricEnabled();
}
