import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for handling secure storage of sensitive data
/// Uses Flutter Secure Storage for storing passwords, tokens, and other sensitive information
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Keys for secure storage
  static const String _userPasswordKey = 'user_password_';
  static const String _userTokenKey = 'user_token_';
  static const String _rememberMeKey = 'remember_me';
  static const String _biometricEnabledKey = 'biometric_enabled';

  /// Store user password securely
  Future<void> storeUserPassword(String userId, String password) async {
    try {
      await _storage.write(
        key: '$_userPasswordKey$userId',
        value: password,
      );
    } catch (e) {
      throw Exception('Failed to store password: $e');
    }
  }

  /// Retrieve user password
  Future<String?> getUserPassword(String userId) async {
    try {
      return await _storage.read(key: '$_userPasswordKey$userId');
    } catch (e) {
      throw Exception('Failed to retrieve password: $e');
    }
  }

  /// Store user authentication token
  Future<void> storeUserToken(String userId, String token) async {
    try {
      await _storage.write(
        key: '$_userTokenKey$userId',
        value: token,
      );
    } catch (e) {
      throw Exception('Failed to store token: $e');
    }
  }

  /// Retrieve user authentication token
  Future<String?> getUserToken(String userId) async {
    try {
      return await _storage.read(key: '$_userTokenKey$userId');
    } catch (e) {
      throw Exception('Failed to retrieve token: $e');
    }
  }

  /// Store remember me preference
  Future<void> setRememberMe(bool remember) async {
    try {
      await _storage.write(
        key: _rememberMeKey,
        value: remember.toString(),
      );
    } catch (e) {
      throw Exception('Failed to store remember me preference: $e');
    }
  }

  /// Get remember me preference
  Future<bool> getRememberMe() async {
    try {
      final value = await _storage.read(key: _rememberMeKey);
      return value == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Store biometric authentication preference
  Future<void> setBiometricEnabled(bool enabled) async {
    try {
      await _storage.write(
        key: _biometricEnabledKey,
        value: enabled.toString(),
      );
    } catch (e) {
      throw Exception('Failed to store biometric preference: $e');
    }
  }

  /// Get biometric authentication preference
  Future<bool> getBiometricEnabled() async {
    try {
      final value = await _storage.read(key: _biometricEnabledKey);
      return value == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Store user credentials for auto-login
  Future<void> storeUserCredentials(String userId, String email, String password) async {
    try {
      await _storage.write(
        key: 'user_credentials_$userId',
        value: '$email:$password',
      );
    } catch (e) {
      throw Exception('Failed to store user credentials: $e');
    }
  }

  /// Retrieve user credentials for auto-login
  Future<Map<String, String>?> getUserCredentials(String userId) async {
    try {
      final credentials = await _storage.read(key: 'user_credentials_$userId');
      if (credentials != null) {
        final parts = credentials.split(':');
        if (parts.length == 2) {
          return {
            'email': parts[0],
            'password': parts[1],
          };
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to retrieve user credentials: $e');
    }
  }

  /// Clear all user-specific secure data
  Future<void> clearUserData(String userId) async {
    try {
      await _storage.delete(key: '$_userPasswordKey$userId');
      await _storage.delete(key: '$_userTokenKey$userId');
      await _storage.delete(key: 'user_credentials_$userId');
    } catch (e) {
      throw Exception('Failed to clear user data: $e');
    }
  }

  /// Clear all secure storage data
  Future<void> clearAllSecureData() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw Exception('Failed to clear all secure data: $e');
    }
  }

  /// Check if secure storage is available
  Future<bool> isSecureStorageAvailable() async {
    try {
      await _storage.containsKey(key: 'test_key');
      return true;
    } catch (e) {
      return false;
    }
  }
}
