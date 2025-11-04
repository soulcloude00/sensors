import 'package:flutter/material.dart';
import '../services/biometric_service.dart';

class BiometricDiagnosticPage extends StatefulWidget {
  const BiometricDiagnosticPage({super.key});

  @override
  State<BiometricDiagnosticPage> createState() => _BiometricDiagnosticPageState();
}

class _BiometricDiagnosticPageState extends State<BiometricDiagnosticPage> {
  late BiometricService _biometricService;
  Map<String, dynamic> _diagnosticResults = {};
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _biometricService = BiometricService();
    _runDiagnostics();
  }

  Future<void> _runDiagnostics() async {
    setState(() {
      _isTesting = true;
      _diagnosticResults = {};
    });

    try {
      // Test basic device support
      final canCheckBiometrics = await _biometricService.canCheckBiometrics();
      final isDeviceSupported = await _biometricService.isDeviceSupported();
      final availableBiometrics = await _biometricService.getAvailableBiometrics();

      setState(() {
        _diagnosticResults['canCheckBiometrics'] = canCheckBiometrics;
        _diagnosticResults['isDeviceSupported'] = isDeviceSupported;
        _diagnosticResults['availableBiometrics'] = availableBiometrics;
        _diagnosticResults['biometricCount'] = availableBiometrics.length;
      });

      // Test authentication
      final authResult = await _biometricService.authenticate();
      setState(() {
        _diagnosticResults['authSuccess'] = authResult.success;
        _diagnosticResults['authError'] = authResult.errorMessage;
        _diagnosticResults['authCode'] = authResult.errorCode;
      });

    } catch (e) {
      setState(() {
        _diagnosticResults['error'] = e.toString();
      });
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biometric Diagnostics'),
      ),
      body: _isTesting
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Biometric System Diagnostics',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildDiagnosticCard(
                    'Device Support',
                    [
                      _buildResultRow('Can check biometrics', _diagnosticResults['canCheckBiometrics']),
                      _buildResultRow('Device supported', _diagnosticResults['isDeviceSupported']),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDiagnosticCard(
                    'Available Biometrics',
                    [
                      _buildResultRow('Biometric types', _diagnosticResults['availableBiometrics']?.toString() ?? 'None'),
                      _buildResultRow('Count', _diagnosticResults['biometricCount']?.toString() ?? '0'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDiagnosticCard(
                    'Authentication Test',
                    [
                      _buildResultRow('Success', _diagnosticResults['authSuccess']?.toString() ?? 'Not tested'),
                      if (_diagnosticResults['authError'] != null)
                        _buildResultRow('Error', _diagnosticResults['authError'], isError: true),
                      if (_diagnosticResults['authCode'] != null)
                        _buildResultRow('Error Code', _diagnosticResults['authCode']),
                    ],
                  ),
                  if (_diagnosticResults['error'] != null) ...[
                    const SizedBox(height: 16),
                    _buildDiagnosticCard(
                      'System Error',
                      [
                        _buildResultRow('Error', _diagnosticResults['error'], isError: true),
                      ],
                    ),
                  ],
                  const SizedBox(height: 32),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _runDiagnostics,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Run Diagnostics Again'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Troubleshooting Tips:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text('• Make sure your device has biometric sensors (fingerprint/face)'),
                          Text('• Enroll biometrics in your device settings'),
                          Text('• Grant biometric permissions to the app'),
                          Text('• Try restarting your device'),
                          Text('• Check if biometrics are locked out due to too many failed attempts'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildDiagnosticCard(String title, List<Widget> children) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String? value, {bool isError = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value ?? 'Unknown',
            style: TextStyle(
              color: isError ? Colors.red : Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
