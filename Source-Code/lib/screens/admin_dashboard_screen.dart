import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';
import 'parent_guides_screen.dart';
import 'special_schools_screen.dart';
import 'support_groups_screen.dart';
import 'therapy_centres_screen.dart';

/// Secure, role-protected Admin Dashboard for SpecialPro.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    super.key,
    required this.userRole,
    this.firestore,
  });

  final String userRole;
  final FirebaseFirestore? firestore;

  bool get _isAdmin => userRole == 'Admin';

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(AppTokens.spaceLg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 56),
                SizedBox(height: 12),
                Text(
                  'Access Denied',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Text(
                  'Only authorized administrators can access management tools.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final db = firestore ?? FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _AdminTile(
                    icon: Icons.medical_services_outlined,
                    title: 'Therapy Centres',
                    subtitle: 'Add, edit & delete',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const TherapyCentresScreen(isAdmin: true),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.school_outlined,
                    title: 'Special Schools',
                    subtitle: 'Manage school listings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SpecialSchoolsScreen(),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.groups_outlined,
                    title: 'Support Groups',
                    subtitle: 'Manage group listings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SupportGroupsScreen(),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.menu_book_outlined,
                    title: 'Parent Guides',
                    subtitle: 'Add, edit & delete',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ParentGuidesScreen(isAdmin: true),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.people_outline,
                    title: 'Registered Users',
                    subtitle: 'View accounts & roles',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _AdminCollectionView(
                          title: 'Registered Users',
                          collection: db.collection('users'),
                          emptyMessage: 'No registered users found.',
                          itemBuilder: (doc) => ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(
                              (doc.data()['name'] as String?) ?? 'User',
                            ),
                            subtitle: Text(
                              '${doc.data()['email'] ?? ''} • Role: ${doc.data()['role'] ?? 'Parent'}',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.calendar_month_outlined,
                    title: 'Appointments',
                    subtitle: 'Update booking statuses',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _AdminAppointmentsScreen(firestore: db),
                      ),
                    ),
                  ),
                  _AdminTile(
                    icon: Icons.feedback_outlined,
                    title: 'User Feedback',
                    subtitle: 'Review parent submissions',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _AdminCollectionView(
                          title: 'User Feedback',
                          collection: db.collection('feedback'),
                          emptyMessage: 'No feedback submitted yet.',
                          itemBuilder: (doc) => ListTile(
                            leading: const Icon(Icons.comment_outlined),
                            title: Text(
                              (doc.data()['subject'] as String?) ?? 'Feedback',
                            ),
                            subtitle: Text(
                              (doc.data()['message'] as String?) ?? '',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: colorScheme.primary, size: 28),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminCollectionView extends StatelessWidget {
  const _AdminCollectionView({
    required this.title,
    required this.collection,
    required this.emptyMessage,
    required this.itemBuilder,
  });

  final String title;
  final CollectionReference<Map<String, dynamic>> collection;
  final String emptyMessage;
  final Widget Function(QueryDocumentSnapshot<Map<String, dynamic>>)
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ResponsivePageBody(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: collection.snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            if (docs.isEmpty) {
              return Center(child: Text(emptyMessage));
            }
            return ListView.separated(
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) =>
                  Card(child: itemBuilder(docs[index])),
            );
          },
        ),
      ),
    );
  }
}

class _AdminAppointmentsScreen extends StatelessWidget {
  const _AdminAppointmentsScreen({required this.firestore});

  final FirebaseFirestore firestore;

  static const _statuses = ['Pending', 'Confirmed', 'Completed', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    final collection = firestore.collection('appointments');
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Appointments')),
      body: ResponsivePageBody(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: collection.snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            if (docs.isEmpty) {
              return const Center(child: Text('No appointments found.'));
            }
            return ListView.separated(
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final doc = docs[index];
                final data = doc.data();
                final currentStatus = (data['status'] as String?) ?? 'Pending';
                return Card(
                  child: ListTile(
                    title: Text((data['service'] as String?) ?? 'Appointment'),
                    subtitle: Text(
                      '${data['date'] ?? ''} ${data['time'] ?? ''} • Ref: ${data['referenceNumber'] ?? doc.id}',
                    ),
                    trailing: DropdownButton<String>(
                      value: _statuses.contains(currentStatus)
                          ? currentStatus
                          : 'Pending',
                      items: _statuses
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          collection.doc(doc.id).update({
                            'status': value,
                            'updatedAt': FieldValue.serverTimestamp(),
                          });
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
