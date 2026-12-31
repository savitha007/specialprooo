import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Displays appointment updates, booking confirmations, reminders, and
/// announcements stored in Cloud Firestore (`users/{uid}/notifications`).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.userId, this.firestore});

  final String userId;
  final FirebaseFirestore? firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(userId)
          .collection('notifications');

  Future<void> _markRead(String docId) {
    return _collection.doc(docId).update({'isRead': true});
  }

  Future<void> _deleteNotification(String docId) {
    return _collection.doc(docId).delete();
  }

  Future<void> _markAllRead(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final db = firestore ?? FirebaseFirestore.instance;
    final batch = db.batch();
    for (final doc in docs) {
      if (doc.data()['isRead'] != true) {
        batch.update(doc.reference, {'isRead': true});
      }
    }
    await batch.commit();
  }

  Future<void> _clearAll(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    final db = firestore ?? FirebaseFirestore.instance;
    final batch = db.batch();
    for (final doc in docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Booking Confirmation':
        return Icons.check_circle_outline;
      case 'Appointment Update':
        return Icons.event_repeat_outlined;
      case 'Reminder':
        return Icons.alarm_outlined;
      default:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _collection.snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (docs.isNotEmpty) ...[
                IconButton(
                  tooltip: 'Mark all as read',
                  onPressed: () => _markAllRead(docs),
                  icon: const Icon(Icons.done_all),
                ),
                IconButton(
                  tooltip: 'Clear all',
                  onPressed: () => _clearAll(docs),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              ],
            ],
          ),
          body: ResponsivePageBody(
            child: snapshot.hasError
                ? const Center(
                    child: Text(
                      'Unable to load notifications right now.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : docs.isEmpty
                ? const Center(
                    child: Text(
                      'You are all caught up! No notifications right now.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.separated(
                    itemCount: docs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data();
                      final title =
                          (data['title'] as String?) ?? 'Notification';
                      final body = (data['body'] as String?) ?? '';
                      final type = (data['type'] as String?) ?? 'Announcement';
                      final dateLabel = (data['dateLabel'] as String?) ?? '';
                      final isRead = data['isRead'] == true;

                      return Card(
                        color: isRead
                            ? null
                            : colorScheme.primaryContainer.withValues(
                                alpha: 0.35,
                              ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(
                            AppTokens.spaceMd,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: isRead
                                ? colorScheme.surfaceContainerHighest
                                : colorScheme.primary,
                            foregroundColor: isRead
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.onPrimary,
                            child: Icon(_iconForType(type), size: 20),
                          ),
                          title: Text(
                            title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (body.isNotEmpty) Text(body),
                                const SizedBox(height: 4),
                                Text(
                                  '$type${dateLabel.isNotEmpty ? ' • $dateLabel' : ''} • ${isRead ? 'Read' : 'Unread'}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Wrap(
                            spacing: 0,
                            children: [
                              if (!isRead)
                                IconButton(
                                  tooltip: 'Mark as read',
                                  onPressed: () => _markRead(doc.id),
                                  icon: const Icon(
                                    Icons.mark_email_read_outlined,
                                  ),
                                ),
                              IconButton(
                                tooltip: 'Clear notification',
                                onPressed: () => _deleteNotification(doc.id),
                                icon: const Icon(Icons.close),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
