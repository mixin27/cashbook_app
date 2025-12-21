import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../mappers/user_mapper.dart';
import '../models/user_model.dart';

class GoogleAuthService {
  GoogleAuthService({
    this.clientId,
    this.serverClientId,
    this.scopes = const <String>[],
    FirebaseAuth? firebaseAuth,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final String? clientId;
  final String? serverClientId;
  final List<String> scopes;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  GoogleSignInAccount? _googleUser;
  bool _isAuthorized = false;

  GoogleSignInAccount? get googleUser => _googleUser;
  bool get isAuthorized => _isAuthorized;

  /// Firebase auth stream (SOURCE OF TRUTH)
  Stream<User?> get firebaseUserStream => _firebaseAuth.authStateChanges();

  /// User model stream
  Stream<UserModel?> get userStream =>
      _firebaseAuth.authStateChanges().map((user) => user?.toUserModel());

  UserModel? get currentUser => _firebaseAuth.currentUser?.toUserModel();

  /// Must be called once at startup
  Future<void> initialize() async {
    await _googleSignIn.initialize(
      clientId: clientId,
      serverClientId: serverClientId,
    );

    _googleSignIn.authenticationEvents.listen(
      _handleGoogleAuthEvent,
      onError: _handleError,
    );

    /// Restore Google account (optional but useful)
    // _googleSignIn.attemptLightweightAuthentication();
  }

  /// Full sign-in: Google → Firebase
  Future<UserModel?> signIn() async {
    // Trigger Google Sign-In UI
    await _googleSignIn.authenticate(
      scopeHint: [
        'email',
        'profile',
        'https://www.googleapis.com/auth/drive.file',
      ],
    );

    final googleUser = _googleUser;
    if (googleUser == null) {
      throw Exception('Google sign-in failed');
    }

    final auth = googleUser.authentication;
    // Get authorization for Firebase scopes if needed
    final authClient = _googleSignIn.authorizationClient;
    final authorization = await authClient.authorizationForScopes(['email']);

    // Create Firebase credential
    final credential = GoogleAuthProvider.credential(
      accessToken: authorization?.accessToken,
      idToken: auth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);

    final firebaseUser = userCredential.user!;
    return firebaseUser.toUserModel();
  }

  /// Request additional OAuth scopes
  Future<void> authorizeScopes() async {
    final user = _googleUser;
    if (user == null || scopes.isEmpty) return;

    await user.authorizationClient.authorizeScopes(scopes);
    _isAuthorized = true;
  }

  /// Firebase login state (USE THIS)
  bool isLoggedIn() => _firebaseAuth.currentUser != null;

  /// Sign out from both Google & Firebase
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.disconnect();

    _googleUser = null;
    _isAuthorized = false;
  }

  // -----------------------
  // Internal
  // -----------------------

  Future<void> _handleGoogleAuthEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    final GoogleSignInAccount? user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    _googleUser = user;

    if (user == null || scopes.isEmpty) {
      _isAuthorized = false;
      return;
    }

    // Check persisted scope authorization
    final authorization = await user.authorizationClient.authorizationForScopes(
      scopes,
    );

    _isAuthorized = authorization != null;
  }

  void _handleError(Object error) {
    _googleUser = null;
    _isAuthorized = false;
  }
}
