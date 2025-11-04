import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:logger/logger.dart';

class BiometricResult {
  final bool success;
  final String? errorMessage;
  final String? errorCode;

  BiometricResult({
    required this.success,
    this.errorMessage,
    this.errorCode,
  });
}

class BiometricService {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final Logger _logger = Logger();

  Future<BiometricResult> authenticate() async {
    try {
      // Check if device supports biometric authentication
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();

      _logger.i('Biometric support - canCheckBiometrics: $canAuthenticateWithBiometrics, isDeviceSupported: $isDeviceSupported');

      if (!canAuthenticateWithBiometrics && !isDeviceSupported) {
        return BiometricResult(
          success: false,
          errorMessage: 'Biometric authentication is not supported on this device',
          errorCode: 'NOT_SUPPORTED',
        );
      }

      // Get available biometrics
      final List<BiometricType> availableBiometrics = await _localAuth.getAvailableBiometrics();
      _logger.i('Available biometrics: $availableBiometrics');

      if (availableBiometrics.isEmpty) {
        return BiometricResult(
          success: false,
          errorMessage: 'No biometric sensors available. Please enroll fingerprints in device settings.',
          errorCode: 'NO_BIOMETRICS_ENROLLED',
        );
      }

      final bool authenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to unlock the door',
        biometricOnly: true,
        sensitiveTransaction: true,
      );

      if (authenticated) {
        return BiometricResult(success: true);
      } else {
        return BiometricResult(
          success: false,
          errorMessage: 'Authentication cancelled or failed',
          errorCode: 'AUTH_CANCELLED',
        );
      }
    } on PlatformException catch (e) {
      _logger.e('Authentication error: ${e.code} - ${e.message}');

      String errorMessage = 'Biometric authentication failed';
      String errorCode = e.code;

      switch (e.code) {
        case 'NotAvailable':
          errorMessage = 'Biometric authentication is not available';
          break;
        case 'NotEnrolled':
          errorMessage = 'No biometrics enrolled. Please set up biometric authentication in your device settings.';
          break;
        case 'LockedOut':
          errorMessage = 'Too many failed attempts. Please try again later.';
          break;
        case 'PermanentlyLockedOut':
          errorMessage = 'Biometric authentication is permanently locked. Please use device passcode.';
          break;
        case 'NotSupported':
          errorMessage = 'Biometric authentication is not supported on this device';
          break;
        default:
          errorMessage = e.message ?? 'Unknown biometric error occurred';
      }

      return BiometricResult(
        success: false,
        errorMessage: errorMessage,
        errorCode: errorCode,
      );
    } catch (e) {
      _logger.e('Unexpected error during biometric authentication: $e');
      return BiometricResult(
        success: false,
        errorMessage: 'An unexpected error occurred during biometric authentication',
        errorCode: 'UNKNOWN_ERROR',
      );
    }
  }

  // Legacy method for backward compatibility
  Future<bool> authenticateLegacy() async {
    final result = await authenticate();
    return result.success;
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      _logger.e('Error getting available biometrics: $e');
      return [];
    }
  }

  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      _logger.e('Error checking biometric capability: $e');
      return false;
    }
  }

  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } catch (e) {
      _logger.e('Error checking device support: $e');
      return false;
    }
  }
}
