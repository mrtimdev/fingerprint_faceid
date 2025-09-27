import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biometric Auth - Android',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;
  String _authStatus = 'Not Authenticated';
  bool _canCheckBiometrics = false;
  List<BiometricType> _availableBiometrics = [];

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    try {
      final canCheck = await auth.canCheckBiometrics;
      List<BiometricType> availableBiometrics = [];
      
      if (canCheck) {
        availableBiometrics = await auth.getAvailableBiometrics();
      }

      setState(() {
        _canCheckBiometrics = canCheck;
        _availableBiometrics = availableBiometrics;
      });
    } catch (e) {
      print('Error checking biometrics: $e');
      setState(() {
        _canCheckBiometrics = false;
        _availableBiometrics = [];
      });
    }
  }

  Future<void> _authenticate() async {
    if (!_canCheckBiometrics || _availableBiometrics.isEmpty) {
      setState(() {
        _authStatus = 'Biometrics not available';
      });
      return;
    }

    setState(() {
      _isAuthenticating = true;
      _authStatus = 'Authenticating...';
    });

    try {
      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Scan your fingerprint or face to authenticate',
        options: const AuthenticationOptions(
          biometricOnly: true,
          useErrorDialogs: true,
          stickyAuth: true,
        ),
      );

      setState(() {
        _authStatus = didAuthenticate ? 'Authentication Successful!' : 'Authentication Failed';
        _isAuthenticating = false;
      });

      if (didAuthenticate) {
        // Show success message
        _showSuccessMessage();
      }
    } catch (e) {
      print('Authentication error: $e');
      setState(() {
        _authStatus = 'Error: ${e.toString()}';
        _isAuthenticating = false;
      });
      
      // Show error message
      _showErrorMessage(e.toString());
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Authentication successful! Welcome!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showErrorMessage(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Authentication failed: $error'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _getBiometricText() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (_availableBiometrics.contains(BiometricType.strong)) {
      return 'Strong Biometric';
    } else if (_availableBiometrics.contains(BiometricType.weak)) {
      return 'Weak Biometric';
    }
    return 'Biometric';
  }

  IconData _getBiometricIcon() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return Icons.face;
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return Icons.fingerprint;
    }
    return Icons.security;
  }

  Widget _buildBiometricButton() {
    if (!_canCheckBiometrics) {
      return const Card(
        color: Colors.orangeAccent,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Cannot check biometrics on this device',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    if (_availableBiometrics.isEmpty) {
      return const Card(
        color: Colors.orangeAccent,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No biometric sensors available',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isAuthenticating ? null : _authenticate,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: _isAuthenticating
            ? const CircularProgressIndicator(color: Colors.white)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_getBiometricIcon()),
                  const SizedBox(width: 10),
                  Text('Login with ${_getBiometricText()}'),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biometric Login - Android'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getBiometricIcon(),
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Secure Login',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              _availableBiometrics.isNotEmpty 
                  ? 'Use your ${_getBiometricText()} to login securely'
                  : 'Setup biometric authentication in device settings',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Authentication Status:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _authStatus,
                      style: TextStyle(
                        fontSize: 14,
                        color: _authStatus.contains('Successful') 
                            ? Colors.green 
                            : _authStatus.contains('Error') 
                                ? Colors.orange 
                                : Colors.red,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildBiometricButton(),
            const SizedBox(height: 20),
            if (_availableBiometrics.isNotEmpty)
              Text(
                'Available biometrics: ${_availableBiometrics.map((b) => b.toString().split('.').last).join(', ')}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}