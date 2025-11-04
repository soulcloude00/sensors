import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../services/face_detection_service.dart';
import '../services/biometric_service.dart';
import '../services/user_service.dart';

class UserEnrollmentPage extends StatefulWidget {
  final AuthType authType;

  const UserEnrollmentPage({super.key, required this.authType});

  @override
  State<UserEnrollmentPage> createState() => _UserEnrollmentPageState();
}

class _UserEnrollmentPageState extends State<UserEnrollmentPage> {
  final TextEditingController _nameController = TextEditingController();
  late CameraController _cameraController;
  late FaceDetectionService _faceDetectionService;
  late BiometricService _biometricService;
  late UserService _userService;
  bool _isCameraInitialized = false;
  bool _isEnrolling = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    _faceDetectionService = FaceDetectionService();
    _biometricService = BiometricService();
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

  Future<void> _enrollUser() async {
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter a name');
      return;
    }

    setState(() {
      _isEnrolling = true;
    });

    try {
      final userId = const Uuid().v4();
      User? newUser;

      if (widget.authType == AuthType.face) {
        if (!_isCameraInitialized) {
          _showError('Camera not initialized');
          return;
        }

        // Take picture for face enrollment
        final XFile image = await _cameraController.takePicture();

        // Extract face embedding
        final embedding = await _faceDetectionService.extractFaceEmbedding(image.path);
        if (embedding == null) {
          _showError('No face detected. Please try again.');
          return;
        }

        newUser = User(
          id: userId,
          name: _nameController.text.trim(),
          authType: AuthType.face,
          faceEmbedding: embedding,
        );
      } else if (widget.authType == AuthType.fingerprint) {
        // For fingerprint, we just authenticate to verify the user has access
        // We don't store fingerprint data - the device handles that
        final biometricResult = await _biometricService.authenticate();
        if (!biometricResult.success) {
          _showError(biometricResult.errorMessage ?? 'Fingerprint authentication failed');
          return;
        }

        newUser = User(
          id: userId,
          name: _nameController.text.trim(),
          authType: AuthType.fingerprint,
        );
      }

      if (newUser != null) {
        await _userService.saveUser(newUser);
        if (mounted) {
          _showSuccess('User enrolled successfully');
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      _showError('Enrollment failed: $e');
    } finally {
      setState(() {
        _isEnrolling = false;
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
    _nameController.dispose();
    if (_isCameraInitialized) {
      _cameraController.dispose();
    }
    _faceDetectionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.authType == AuthType.fingerprint
        ? 'Enroll Fingerprint'
        : 'Enroll Face';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'User Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            if (widget.authType == AuthType.face && _isCameraInitialized)
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CameraPreview(_cameraController),
                  ),
                ),
              ),
            if (widget.authType == AuthType.face && !_isCameraInitialized)
              const Expanded(
                child: Center(
                  child: Text('Initializing camera...'),
                ),
              ),
            if (widget.authType == AuthType.fingerprint)
              const Expanded(
                child: Center(
                  child: Icon(
                    Icons.fingerprint,
                    size: 100,
                    color: Colors.blue,
                  ),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              widget.authType == AuthType.fingerprint
                  ? 'Place your finger on the sensor to enroll'
                  : 'Position your face in the camera view',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isEnrolling ? null : _enrollUser,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isEnrolling
                  ? const CircularProgressIndicator()
                  : Text(
                      widget.authType == AuthType.fingerprint
                          ? 'Enroll Fingerprint'
                          : 'Capture Face & Enroll',
                      style: const TextStyle(fontSize: 18),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
