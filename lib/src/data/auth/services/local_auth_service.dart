import 'dart:convert';

import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class LocalAuthService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _pinKey = 'user_pin';
  static const String _useBiometricKey = 'use_biometric';

  // Check if biometric is available
  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  // Authenticate with biometric
  Future<bool> authenticateWithBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access CashBook',
        persistAcrossBackgrounding: true, // stickyAuth
        biometricOnly: true,
      );
    } catch (e) {
      return false;
    }
  }

  // Set PIN
  Future<void> setPin(String pin) async {
    final hashedPin = _hashPin(pin);
    await _secureStorage.write(key: _pinKey, value: hashedPin);
  }

  // Verify PIN
  Future<bool> verifyPin(String pin) async {
    final storedPin = await _secureStorage.read(key: _pinKey);
    if (storedPin == null) return false;

    final hashedPin = _hashPin(pin);
    return storedPin == hashedPin;
  }

  // Check if PIN is set
  Future<bool> isPinSet() async {
    final pin = await _secureStorage.read(key: _pinKey);
    return pin != null;
  }

  // Hash PIN
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Set biometric preference
  Future<void> setBiometricEnabled(bool enabled) async {
    await _secureStorage.write(
      key: _useBiometricKey,
      value: enabled.toString(),
    );
  }

  // Get biometric preference
  Future<bool> isBiometricEnabled() async {
    final value = await _secureStorage.read(key: _useBiometricKey);
    return value == 'true';
  }

  // Clear all auth data
  Future<void> clearAuthData() async {
    await _secureStorage.delete(key: _pinKey);
    await _secureStorage.delete(key: _useBiometricKey);
  }
}
