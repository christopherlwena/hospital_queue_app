import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/queue_model.dart';

class QueueService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<QueueModel> requestQueueNumber({
    required String serviceId,
    required String serviceName,
  }) async {
    final User? currentUser = _auth.currentUser;
    if (currentUser == null) {
      throw Exception('Mgonjwa hajajisajili au kuingia kwenye mfumo.');
    }

    final String patientId = currentUser.uid;

    final existingActiveTicket = await _firestore
        .collection('queues')
        .where('patientId', isEqualTo: patientId)
        .where('status', whereIn: ['waiting', 'serving'])
        .limit(1)
        .get();

    if (existingActiveTicket.docs.isNotEmpty) {
      throw Exception(
          'Tayari una tiketi ya foleni inayotumika. Tafadhali kamilisha huduma ya sasa kwanza.');
    }

    final String today = DateTime.now().toIso8601String().split('T')[0];
    final DocumentReference counterRef =
        _firestore.collection('service_counters').doc('${serviceId}_$today');
    final DocumentReference newQueueRef = _firestore.collection('queues').doc();

    return await _firestore.runTransaction<QueueModel>((transaction) async {
      final DocumentSnapshot counterSnapshot = await transaction.get(counterRef);

      int nextQueueNumber = 1;
      if (counterSnapshot.exists) {
        final data = counterSnapshot.data() as Map<String, dynamic>;
        nextQueueNumber = (data['lastNumber'] ?? 0) + 1;
      }

      final DateTime now = DateTime.now();
      final QueueModel newTicket = QueueModel(
        id: newQueueRef.id,
        patientId: patientId,
        serviceId: serviceId,
        serviceName: serviceName,
        queueNumber: nextQueueNumber,
        status: 'waiting',
        createdAt: now,
      );

      transaction.set(counterRef, {
        'serviceId': serviceId,
        'date': today,
        'lastNumber': nextQueueNumber,
      }, SetOptions(merge: true));

      transaction.set(newQueueRef, newTicket.toMap());

      return newTicket;
    });
  }
}
