import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/face_detection_service.dart';
import '../services/biometric_service.dart';
import '../services/bluetooth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late CameraController _cameraController;
  late FaceDetectionService _faceDetectionService;
  late BiometricService _biometricService;
  late BluetoothService _bluetoothService;
  bool _isCameraInitialized = false;
  bool _isDoorLocked = true;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    _faceDetectionService = FaceDetectionService();
    _biometricService = BiometricService();
    _bluetoothService = BluetoothService();

    await _requestPermissions();
    await _initializeCamera();
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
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
    if (!_isCameraInitialized) return;

    try {
      // Step 1: Face Detection
      final CameraImage image = await _cameraController.takePicture() as CameraImage;
      final bool faceDetected = await _faceDetectionService.detectFace(image);

      if (!faceDetected) {
        _showError('No face detected');
        return;
      }

      // Step 2: Fingerprint Authentication
      final biometricResult = await _biometricService.authenticate();
      if (!biometricResult.success) {
        _showError(biometricResult.errorMessage ?? 'Authentication failed');
        return;
      }

      // Step 3: Send unlock command to ESP32
      final bool commandSent = await _bluetoothService.sendCommand('UNLOCK');
      if (commandSent) {
        setState(() {
          _isDoorLocked = false;
        });
        _showSuccess('Door unlocked successfully');
      } else {
        _showError('Failed to communicate with door lock');
      }
    } catch (e) {
      _showError('An error occurred: $e');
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
    _cameraController.dispose();
    _faceDetectionService.dispose();
    _bluetoothService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Smart Door Lock'),
      ),
      body: Column(
        children: [
          if (_isCameraInitialized)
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
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _authenticateAndUnlock,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: Text(
                    _isDoorLocked ? 'Unlock Door' : 'Lock Door',
                    style: TextStyle(fontSize: 18),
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
