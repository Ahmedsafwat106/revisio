import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';
import 'secure_storage_service.dart';
import '../dependency_injection/injection.dart';

@lazySingleton
class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  final SecureStorageService _secureStorage = getIt<SecureStorageService>();

  Future<bool> isBiometricAvailable() async {
    try {
      final canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      debugPrint('Biometric check -> canCheckBiometrics: $canAuthenticateWithBiometrics, isDeviceSupported: $isDeviceSupported');
      return canAuthenticateWithBiometrics && isDeviceSupported;
    } on PlatformException catch (e) {
      debugPrint('PlatformException in isBiometricAvailable: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error in isBiometricAvailable: $e');
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to sign in to Revisio',
        options: const AuthenticationOptions(stickyAuth: true, biometricOnly: true, useErrorDialogs: true),
      );
    } on PlatformException catch (e) {
      debugPrint('PlatformException in authenticate: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error in authenticate: $e');
      return false;
    }
  }

  Future<void> saveCredentials() async => _secureStorage.saveBiometricCredentials('true');
  Future<bool> hasCredentials() async {
    final creds = await _secureStorage.getBiometricCredentials();
    debugPrint('hasCredentials() -> stored value: $creds');
    return creds == 'true';
  }
  Future<void> clearCredentials() async => _secureStorage.deleteBiometricCredentials();
}
