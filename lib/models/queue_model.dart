import 'package:cloud_firestore/cloud_firestore.dart';

class QueueModel {
  final String id;
  final String patientId;
  final String serviceId;
  final String serviceName;
  final int queueNumber;
  final String status; // 'waiting', 'serving', 'served', 'cancelled'
  final DateTime createdAt;

  QueueModel({
    required this.id,
    required this.patientId,
    required this.serviceId,
    required this.serviceName,
    required this.queueNumber,
    required this.status,
    required this.createdAt,
  });

  factory QueueModel.fromMap(Map<String, dynamic> map, String documentId) {
    return QueueModel(
      id: documentId,
      patientId: map['patientId'] ?? '',
      serviceId: map['serviceId'] ?? '',
      serviceName: map['serviceName'] ?? '',
      queueNumber: map['queueNumber'] ?? 0,
      status: map['status'] ?? 'waiting',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'queueNumber': queueNumber,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  String get formattedTicketNumber {
    final prefix = serviceId.toUpperCase();
    final paddedNumber = queueNumber.toString().padLeft(3, '0');
    return '$prefix-$paddedNumber';
  }
}
