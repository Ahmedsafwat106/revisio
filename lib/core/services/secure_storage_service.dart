import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SecureStorageService {
  final FlutterSecureStorage _storage;

  static const String keyAccessToken = 'ACCESS_TOKEN';
  static const String keyRefreshToken = 'REFRESH_TOKEN';
  static const String keyUserRole = 'USER_ROLE';
  static const String keyUserId = 'USER_ID';
  static const String keyUserEmail = 'USER_EMAIL';
  static const String keyBiometricCredentials = 'BIOMETRIC_CREDENTIALS';

  SecureStorageService() : _storage = const FlutterSecureStorage();

  Future<void> saveAccessToken(String token) async => _storage.write(key: keyAccessToken, value: token);
  Future<String?> getAccessToken() async => _storage.read(key: keyAccessToken);
  Future<void> saveRefreshToken(String token) async => _storage.write(key: keyRefreshToken, value: token);
  Future<String?> getRefreshToken() async => _storage.read(key: keyRefreshToken);
  Future<void> saveUserRole(String role) async => _storage.write(key: keyUserRole, value: role);
  Future<String?> getUserRole() async => _storage.read(key: keyUserRole);
  Future<void> saveUserId(String id) async => _storage.write(key: keyUserId, value: id);
  Future<String?> getUserId() async => _storage.read(key: keyUserId);
  Future<void> saveEmail(String email) async => _storage.write(key: keyUserEmail, value: email);
  Future<String?> getEmail() async => _storage.read(key: keyUserEmail);
  Future<void> saveBiometricCredentials(String creds) async => _storage.write(key: keyBiometricCredentials, value: creds);
  Future<String?> getBiometricCredentials() async => _storage.read(key: keyBiometricCredentials);
  Future<void> deleteBiometricCredentials() async => _storage.delete(key: keyBiometricCredentials);
  Future<void> clearAll({bool keepBiometricSession = false}) async {
    if (keepBiometricSession) {
      final creds = await getBiometricCredentials();
      final refreshToken = await getRefreshToken();
      await _storage.deleteAll();
      if (creds != null) await saveBiometricCredentials(creds);
      if (refreshToken != null) await saveRefreshToken(refreshToken);
    } else {
      await _storage.deleteAll();
    }
  }

  Future<void> deleteTokens({bool keepRefreshToken = false}) async {
    await _storage.delete(key: keyAccessToken);
    if (!keepRefreshToken) {
      await _storage.delete(key: keyRefreshToken);
    }
    await _storage.delete(key: keyUserRole);
    await _storage.delete(key: keyUserId);
    await _storage.delete(key: keyUserEmail);
  }
}
