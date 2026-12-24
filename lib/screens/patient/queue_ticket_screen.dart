import 'package:flutter/material.dart';
import '../../models/queue_model.dart';
import '../../services/queue_service.dart';

class QueueTicketScreen extends StatefulWidget {
  final String serviceId;
  final String serviceName;
  final QueueModel? existingTicket;

  const QueueTicketScreen({
    super.key,
    required this.serviceId,
    required this.serviceName,
    this.existingTicket,
  });

  @override
  State<QueueTicketScreen> createState() => _QueueTicketScreenState();
}

class _QueueTicketScreenState extends State<QueueTicketScreen> {
  final QueueService _queueService = QueueService();
  QueueModel? _generatedTicket;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.existingTicket != null) {
      _generatedTicket = widget.existingTicket;
    }
  }

  Future<void> _handleGenerateTicket() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ticket = await _queueService.requestQueueNumber(
        serviceId: widget.serviceId,
        serviceName: widget.serviceName,
      );

      if (mounted) {
        setState(() {
          _generatedTicket = ticket;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Queue Ticket'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: _generatedTicket != null
              ? _buildTicketView(_generatedTicket!)
              : _buildConfirmationView(),
        ),
      ),
    );
  }

  Widget _buildConfirmationView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.confirmation_number_outlined, size: 80, color: Colors.blue),
        const SizedBox(height: 16),
        Text(
          'Selected Service',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 8),
        Text(
          widget.serviceName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        if (_errorMessage != null)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red.shade800),
              textAlign: TextAlign.center,
            ),
          ),
        ElevatedButton(
          onPressed: _isLoading ? null : _handleGenerateTicket,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                )
              : const Text('Confirm & Get Queue Number', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget _buildTicketView(QueueModel ticket) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 12),
            const Text(
              'Queue Ticket Generated',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const Divider(height: 32),
            Text(
              'YOUR QUEUE NUMBER',
              style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              ticket.formattedTicketNumber,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Service:', ticket.serviceName),
            const SizedBox(height: 8),
            _buildDetailRow('Status:', ticket.status.toUpperCase()),
            const SizedBox(height: 8),
            _buildDetailRow(
              'Time Issued:',
              '${ticket.createdAt.hour.toString().padLeft(2, '0')}:${ticket.createdAt.minute.toString().padLeft(2, '0')}',
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
