import 'package:flutter/material.dart';
import 'auth_page.dart';
import 'user_enrollment_page.dart';
import 'user_management_page.dart';
import 'biometric_diagnostic_page.dart';
import '../models/user.dart';

class AuthSelectionPage extends StatelessWidget {
  const AuthSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Door Lock'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.build),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BiometricDiagnosticPage(),
                ),
              );
            },
            tooltip: 'Biometric Diagnostics',
          ),
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserManagementPage(),
                ),
              );
            },
            tooltip: 'Manage Users',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Choose your preferred authentication method',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            _buildAuthOption(
              context,
              icon: Icons.fingerprint,
              title: 'Fingerprint',
              subtitle: 'Use your fingerprint to unlock',
              authType: AuthType.fingerprint,
            ),
            const SizedBox(height: 20),
            _buildAuthOption(
              context,
              icon: Icons.face,
              title: 'Face Recognition',
              subtitle: 'Use face detection to unlock',
              authType: AuthType.face,
            ),
            const SizedBox(height: 40),
            const Text(
              'Or manage authorized users',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showEnrollmentDialog(context),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Enroll User'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                const SizedBox(width: 20),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserManagementPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.manage_accounts),
                  label: const Text('Manage Users'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEnrollmentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enroll New User'),
        content: const Text('Choose the authentication type for the new user:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserEnrollmentPage(authType: AuthType.fingerprint),
                ),
              );
            },
            icon: const Icon(Icons.fingerprint),
            label: const Text('Fingerprint'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserEnrollmentPage(authType: AuthType.face),
                ),
              );
            },
            icon: const Icon(Icons.face),
            label: const Text('Face'),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required AuthType authType,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AuthPage(authType: authType),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 20),
              Expanded(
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
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
