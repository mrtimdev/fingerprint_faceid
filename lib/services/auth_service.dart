import 'package:local_auth/local_auth.dart';

class AuthService {
  static final LocalAuthentication auth = LocalAuthentication();

  // Check biometric availability
  static Future<Map<String, dynamic>> checkBiometricAvailability() async {
    final result = <String, dynamic>{
      'available': false,
      'biometricType': 'None',
      'error': null,
      'details': {},
    };

    try {
      print('Checking device support...');
      final isSupported = await auth.isDeviceSupported();
      print('Device supported: $isSupported');

      final canCheckBiometrics = await auth.canCheckBiometrics;
      print('Can check biometrics: $canCheckBiometrics');

      final availableBiometrics = await auth.getAvailableBiometrics();
      print('Available biometrics: $availableBiometrics');

      result['details'] = {
        'deviceSupported': isSupported,
        'canCheckBiometrics': canCheckBiometrics,
        'availableBiometrics': availableBiometrics,
      };

      result['available'] = isSupported && canCheckBiometrics && availableBiometrics.isNotEmpty;

      if (availableBiometrics.contains(BiometricType.face)) {
        result['biometricType'] = 'Face ID';
      } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
        result['biometricType'] = 'Fingerprint';
      } else if (availableBiometrics.isNotEmpty) {
        result['biometricType'] = 'Biometric';
      }

      return result;
    } catch (e) {
      result['error'] = e.toString();
      print('Error checking biometrics: $e');
      return result;
    }
  }

  // Simple biometric authentication
  static Future<Map<String, dynamic>> authenticate() async {
    final result = <String, dynamic>{
      'success': false,
      'error': null,
    };

    try {
      print('Starting biometric authentication...');
      
      final authResult = await auth.authenticate(
        localizedReason: 'Authenticate to access the app',
        options: const AuthenticationOptions(
          biometricOnly: true, // Allow device credentials as fallback
          useErrorDialogs: true,
          stickyAuth: true,
        ),
      );

      result['success'] = authResult;
      print('Authentication result: $authResult');

      if (!authResult) {
        result['error'] = 'Authentication failed or canceled';
      }

      return result;
    } catch (e) {
      result['error'] = 'Authentication error: $e';
      print('Authentication error: $e');
      return result;
    }
  }
}