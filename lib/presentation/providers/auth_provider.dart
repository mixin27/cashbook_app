import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _authRepository.isSignedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider({required AuthRepository authRepository})
    : _authRepository = authRepository {
    _initializeAuth();
  }

  void _initializeAuth() {
    // Listen to Firebase auth state changes
    _authRepository.authStateChanges.listen((User? firebaseUser) {
      if (firebaseUser != null) {
        _loadCurrentUser();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });

    // Load initial user if signed in
    if (_authRepository.isSignedIn) {
      _loadCurrentUser();
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      _currentUser = await _authRepository.getCurrentUser();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading current user: $e');
    }
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.signInWithGoogle();
      final success = _currentUser != null;

      if (!success) {
        _errorMessage = 'Sign in was cancelled';
      }

      return success;
    } catch (e) {
      debugPrint('Error signing in: $e');
      _errorMessage = _getErrorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.signOut();
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      debugPrint('Error signing out: $e');
      _errorMessage = 'Failed to sign out';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authRepository.deleteAccount();
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      debugPrint('Error deleting account: $e');
      _errorMessage = 'Failed to delete account';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'account-exists-with-different-credential':
          return 'An account already exists with a different sign-in method';
        case 'invalid-credential':
          return 'Invalid credentials. Please try again';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'user-not-found':
          return 'No account found with this email';
        case 'wrong-password':
          return 'Incorrect password';
        case 'network-request-failed':
          return 'Network error. Please check your connection';
        default:
          return 'Authentication failed: ${error.message}';
      }
    }
    return 'An unexpected error occurred';
  }
}
