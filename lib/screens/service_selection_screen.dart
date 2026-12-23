
import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'queue_ticket_screen.dart';

class ServiceSelectionScreen extends StatefulWidget {
  const ServiceSelectionScreen({super.key});

  @override
  State<ServiceSelectionScreen> createState() =>
      _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState
    extends State<ServiceSelectionScreen> {

  String? selectedService;
  bool isLoading = false;

  final List<String> services = [
    'Outpatient Department (OPD)',
    'Laboratory',
    'Pharmacy',
    'Dental Clinic',
    'Eye Clinic',
  ];

  String getServiceCode(String service) {
    switch (service) {
      case 'Outpatient Department (OPD)':
        return 'OPD';
      case 'Laboratory':
        return 'LAB';
      case 'Pharmacy':
        return 'PHA';
      case 'Dental Clinic':
        return 'DEN';
      case 'Eye Clinic':
        return 'EYE';
      default:
        return 'GEN';
    }
  }

  Future<void> generateQueueNumber() async {
    if (selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a hospital service.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first.'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      final serviceCode = getServiceCode(selectedService!);

      final counterRef = firestore
          .collection('queueCounters')
          .doc(serviceCode);

      final queueRef = firestore
          .collection('queues')
          .doc();

      final queueNumber = await firestore.runTransaction(
            (transaction) async {
          final counterSnapshot =
          await transaction.get(counterRef);

          int lastNumber = 0;

          if (counterSnapshot.exists) {
            lastNumber =
                counterSnapshot.data()?['lastNumber'] ?? 0;
          }

          final nextNumber = lastNumber + 1;

          transaction.set(counterRef, {
            'lastNumber': nextNumber,
          });

          transaction.set(queueRef, {
            'uid': user.uid,
            'patientName': user.displayName ?? 'Patient',
            'email': user.email ?? '',
            'service': selectedService,
            'serviceCode': serviceCode,
            'queueNumber': '$serviceCode-${nextNumber.toString().padLeft(3, '0')}',
            'status': 'waiting',
            'createdAt': FieldValue.serverTimestamp(),
          });

          return '$serviceCode-${nextNumber.toString().padLeft(3, '0')}';
        },
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QueueTicketScreen(
            queueNumber: queueNumber,
            service: selectedService!,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating queue: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Hospital Service'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              'Choose a Service',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Select the hospital department you want to visit.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: services.length,
                itemBuilder: (context, index) {
                  final service = services[index];

                  return Card(
                    child: RadioListTile<String>(
                      title: Text(service),
                      value: service,
                      groupValue: selectedService,
                      onChanged: isLoading
                          ? null
                          : (value) {
                        setState(() {
                          selectedService = value;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : generateQueueNumber,
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Generate Queue Number'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
