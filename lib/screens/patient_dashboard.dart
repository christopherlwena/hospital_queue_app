
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_screen.dart';
import 'service_selection_screen.dart';

class PatientDashboard extends StatelessWidget {
  const PatientDashboard({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => logout(context),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Patient welcome section
            Text(
              'Welcome, ${user?.displayName ?? 'Patient'}!',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Manage your hospital queue easily.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Patient Services',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // Get Queue Number
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.confirmation_number,
                  color: Colors.blue,
                  size: 35,
                ),
                title: const Text('Get Queue Number'),
                subtitle: const Text(
                  'Register for a hospital service.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                      const ServiceSelectionScreen(),
                    ),
                  );
                },
              ),
            ),

            // Track Queue
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.track_changes,
                  color: Colors.green,
                  size: 35,
                ),
                title: const Text('Track My Queue'),
                subtitle: const Text(
                  'Check your current queue position.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Queue tracking will be implemented next.',
                      ),
                    ),
                  );
                },
              ),
            ),

            // Estimated Waiting Time
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.access_time,
                  color: Colors.orange,
                  size: 35,
                ),
                title: const Text('Estimated Waiting Time'),
                subtitle: const Text(
                  'View your estimated waiting time.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Waiting time feature will be implemented later.',
                      ),
                    ),
                  );
                },
              ),
            ),

            const Spacer(),

            const Center(
              child: Text(
                'Hospital Patient Queue Management System',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
