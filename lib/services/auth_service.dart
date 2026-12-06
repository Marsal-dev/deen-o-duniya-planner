import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Auth service for PIN and Biometric lock
class AuthService {
  static const String _pinKey = 'auth_pin_hash';
  static const String _pinEnabledKey = 'auth_pin_enabled';
  static const String _biometricEnabledKey = 'auth_biometric_enabled';
  static const String _lockTimeoutKey = 'auth_lock_timeout';
  static const String _lastUnlockKey = 'auth_last_unlock';

  static final LocalAuthentication _localAuth = LocalAuthentication();

  static String? _cachedPinHash;
  static bool _pinEnabled = false;
  static bool _biometricEnabled = false;
  static int _lockTimeoutMinutes = 5; // Default 5 minutes

  /// Initialize auth service
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _pinEnabled = prefs.getBool(_pinEnabledKey) ?? false;
    _biometricEnabled = prefs.getBool(_biometricEnabledKey) ?? false;
    _lockTimeoutMinutes = prefs.getInt(_lockTimeoutKey) ?? 5;
    _cachedPinHash = prefs.getString(_pinKey);
  }

  /// Getters
  static bool get pinEnabled => _pinEnabled;
  static bool get biometricEnabled => _biometricEnabled;
  static int get lockTimeoutMinutes => _lockTimeoutMinutes;
  static bool get isLockEnabled => _pinEnabled || _biometricEnabled;

  /// Check if app should be locked (based on timeout)
  static Future<bool> shouldLock() async {
    if (!isLockEnabled) return false;

    final prefs = await SharedPreferences.getInstance();
    final lastUnlockStr = prefs.getString(_lastUnlockKey);

    if (lastUnlockStr == null) return true;

    final lastUnlock = DateTime.parse(lastUnlockStr);
    final now = DateTime.now();
    final diff = now.difference(lastUnlock).inMinutes;

    return diff >= _lockTimeoutMinutes;
  }

  /// Update last unlock time
  static Future<void> updateLastUnlock() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastUnlockKey, DateTime.now().toIso8601String());
  }

  /// Set PIN
  static Future<bool> setPin(String pin) async {
    if (pin.length < 4 || pin.length > 6) return false;

    final hash = _hashPin(pin);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, hash);
    await prefs.setBool(_pinEnabledKey, true);

    _cachedPinHash = hash;
    _pinEnabled = true;
    return true;
  }

  /// Verify PIN
  static bool verifyPin(String pin) {
    if (_cachedPinHash == null) return false;
    final hash = _hashPin(pin);
    return hash == _cachedPinHash;
  }

  /// Remove PIN
  static Future<void> removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.setBool(_pinEnabledKey, false);

    _cachedPinHash = null;
    _pinEnabled = false;
  }

  /// Enable/disable biometric
  static Future<void> setBiometricEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricEnabledKey, enabled);
    _biometricEnabled = enabled;
  }

  /// Set lock timeout
  static Future<void> setLockTimeout(int minutes) async {
    if (minutes < 1) minutes = 1;
    if (minutes > 60) minutes = 60;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lockTimeoutKey, minutes);
    _lockTimeoutMinutes = minutes;
  }

  /// Authenticate with biometric
  static Future<bool> authenticateWithBiometric({String? reason}) async {
    if (!_biometricEnabled) return false;

    try {
      final available = await _localAuth.canCheckBiometrics;
      if (!available) return false;

      final authenticated = await _localAuth.authenticate(
        localizedReason: reason ?? 'Unlock Deen o Duniya Planner',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      return authenticated;
    } catch (e) {
      return false;
    }
  }

  /// Check if biometric is available
  static Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Hash PIN with salt
  static String _hashPin(String pin) {
    // Simple salt based on app identifier
    const salt = 'deen_o_duniya_planner_salt_2024';
    final bytes = utf8.encode(pin + salt);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Get lock screen config
  static Map<String, dynamic> getLockConfig() {
    return {
      'pinEnabled': _pinEnabled,
      'biometricEnabled': _biometricEnabled,
      'lockTimeoutMinutes': _lockTimeoutMinutes,
      'isLockEnabled': isLockEnabled,
    };
  }
}