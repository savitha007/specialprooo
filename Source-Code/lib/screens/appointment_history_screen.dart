import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Displays previous and upcoming appointments for the authenticated user,
/// synchronized in real time with Cloud Firestore (`appointments`).
class AppointmentHistoryScreen extends StatefulWidget {
  const AppointmentHistoryScreen({
    super.key,
    required this.userId,
    this.firestore,
  });

  final String userId;
  final FirebaseFirestore? firestore;

  @override
  State<AppointmentHistoryScreen> createState() =>
      _AppointmentHistoryScreenState();
}

class _AppointmentHistoryScreenState extends State<AppointmentHistoryScreen> {
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Upcoming', 'Previous'];

  CollectionReference<Map<String, dynamic>> get _collection =>
      (widget.firestore ?? FirebaseFirestore.instance).collection(
        'appointments',
      );

  Stream<QuerySnapshot<Map<String, dynamic>>> _watchBookings() {
    return _collection.where('userId', isEqualTo: widget.userId).snapshots();
  }

  Future<void> _cancelAppointment(String docId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text(
          'Are you sure you want to cancel this appointment?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await _collection.doc(docId).update({
      'status': 'Cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Color _statusColor(BuildContext context, String status) {
    final colorScheme = Theme.of(context).colorScheme;
    switch (status) {
      case 'Confirmed':
        return colorScheme.primaryContainer;
      case 'Pending':
        return colorScheme.tertiaryContainer;
      case 'Completed':
        return colorScheme.secondaryContainer;
      case 'Cancelled':
        return colorScheme.errorContainer;
      default:
        return colorScheme.surfaceContainerHighest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Appointment History')),
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final filter in _filters)
                  ChoiceChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _watchBookings(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Unable to load appointments right now. Please try again later.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? const [];
                  final filtered = docs.where((doc) {
                    final status =
                        (doc.data()['status'] as String?) ?? 'Pending';
                    if (_selectedFilter == 'Upcoming') {
                      return status == 'Pending' || status == 'Confirmed';
                    }
                    if (_selectedFilter == 'Previous') {
                      return status == 'Completed' || status == 'Cancelled';
                    }
                    return true;
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No appointments found for this filter.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      final data = doc.data();
                      final service =
                          (data['service'] as String?) ?? 'Appointment';
                      final date = (data['date'] as String?) ?? '';
                      final time = (data['time'] as String?) ?? '';
                      final ref =
                          (data['referenceNumber'] as String?) ?? doc.id;
                      final status = (data['status'] as String?) ?? 'Pending';
                      final canCancel =
                          status == 'Pending' || status == 'Confirmed';

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      service,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(status),
                                    backgroundColor: _statusColor(
                                      context,
                                      status,
                                    ),
                                    side: BorderSide.none,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Reference: $ref'),
                              const SizedBox(height: 4),
                              Text('Date: $date  •  Time: $time'),
                              if (canCancel) ...[
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _cancelAppointment(doc.id),
                                    icon: const Icon(Icons.cancel_outlined),
                                    label: const Text('Cancel'),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
