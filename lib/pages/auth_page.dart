import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/face_detection_service.dart';
import '../services/biometric_service.dart';
import '../services/bluetooth_service.dart';
import '../services/user_service.dart';
import '../models/user.dart';

class AuthPage extends StatefulWidget {
  final AuthType authType;

  const AuthPage({super.key, required this.authType});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late CameraController _cameraController;
  late FaceDetectionService _faceDetectionService;
  late BiometricService _biometricService;
  late BluetoothService _bluetoothService;
  late UserService _userService;
  bool _isCameraInitialized = false;
  bool _isDoorLocked = true;
  bool _isAuthenticating = false;
  String? _authenticatedUserName;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    _faceDetectionService = FaceDetectionService();
    _biometricService = BiometricService();
    _bluetoothService = BluetoothService();
    _userService = UserService();

    await _requestPermissions();

    if (widget.authType == AuthType.face) {
      await _initializeCamera();
    }
  }

  Future<void> _requestPermissions() async {
    if (widget.authType == AuthType.face) {
      await Permission.camera.request();
    }
    await Permission.bluetooth.request();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController.initialize();
    setState(() {
      _isCameraInitialized = true;
    });
  }

  Future<void> _authenticateAndUnlock() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _authenticatedUserName = null;
    });

    try {
      User? authenticatedUser;

      if (widget.authType == AuthType.face) {
        if (!_isCameraInitialized) {
          _showError('Camera not initialized');
          return;
        }

        // Check if there are any enrolled face users
        final hasFaceUsers = await _userService.hasUsersForAuthType(AuthType.face);
        if (!hasFaceUsers) {
          _showError('No authorized face users enrolled. Please enroll first.');
          return;
        }

        // Take picture and extract face embedding
        final XFile image = await _cameraController.takePicture();
        final embedding = await _faceDetectionService.extractFaceEmbedding(image.path);

        if (embedding == null) {
          _showError('No face detected. Please try again.');
          return;
        }

        // Find matching user
        authenticatedUser = await _userService.findUserByFaceEmbedding(embedding, 1000.0); // Threshold for matching
        if (authenticatedUser == null) {
          _showError('Face not recognized. Access denied.');
          return;
        }
      } else if (widget.authType == AuthType.fingerprint) {
        // Check if there are any enrolled fingerprint users
        final hasFingerprintUsers = await _userService.hasUsersForAuthType(AuthType.fingerprint);
        if (!hasFingerprintUsers) {
          _showError('No authorized fingerprint users enrolled. Please enroll first.');
          return;
        }

        // Device biometric authentication
        final biometricResult = await _biometricService.authenticate();
        if (!biometricResult.success) {
          _showError(biometricResult.errorMessage ?? 'Fingerprint authentication failed');
          return;
        }

        // Since we can't match specific fingerprints, we assume any enrolled fingerprint user
        // In a real app, you'd want more sophisticated user selection
        final fingerprintUsers = await _userService.getUsersByAuthType(AuthType.fingerprint);
        authenticatedUser = fingerprintUsers.first; // For simplicity, use first enrolled user
      }

      if (authenticatedUser != null) {
        final user = authenticatedUser;
        setState(() {
          _authenticatedUserName = user.name;
        });

        // Send unlock command to ESP32
        final bool commandSent = await _bluetoothService.sendCommand('UNLOCK');
        if (commandSent) {
          setState(() {
            _isDoorLocked = false;
          });
          _showSuccess('Door unlocked successfully by ${user.name}');
        } else {
          _showError('Failed to communicate with door lock');
        }
      }
    } catch (e) {
      _showError('An error occurred: $e');
    } finally {
      setState(() {
        _isAuthenticating = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    if (_isCameraInitialized) {
      _cameraController.dispose();
    }
    _faceDetectionService.dispose();
    _bluetoothService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.authType == AuthType.fingerprint
        ? 'Fingerprint Authentication'
        : 'Face Recognition';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Column(
        children: [
          if (widget.authType == AuthType.face && _isCameraInitialized)
            Expanded(
              child: CameraPreview(_cameraController),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  _isDoorLocked ? 'Door is Locked' : 'Door is Unlocked',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _isDoorLocked ? Colors.red : Colors.green,
                  ),
                ),
                if (_authenticatedUserName != null && !_isDoorLocked)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Authenticated: $_authenticatedUserName',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                if (widget.authType == AuthType.fingerprint)
                  const Icon(
                    Icons.fingerprint,
                    size: 80,
                    color: Colors.blue,
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isAuthenticating ? null : _authenticateAndUnlock,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: _isAuthenticating
                      ? const CircularProgressIndicator()
                      : Text(
                          _isDoorLocked ? 'Unlock Door' : 'Lock Door',
                          style: const TextStyle(fontSize: 18),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
