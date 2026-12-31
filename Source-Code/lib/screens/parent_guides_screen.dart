import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Parent guide article stored in Cloud Firestore (`parent_guides`).
class ParentGuide {
  const ParentGuide({
    required this.id,
    required this.title,
    required this.topic,
    required this.summary,
    required this.content,
  });

  final String id;
  final String title;
  final String topic;
  final String summary;
  final String content;

  factory ParentGuide.fromMap(String id, Map<String, dynamic> data) {
    return ParentGuide(
      id: id,
      title: (data['title'] as String?) ?? 'Guide',
      topic: (data['topic'] as String?) ?? 'Daily Care',
      summary: (data['summary'] as String?) ?? '',
      content: (data['content'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'topic': topic,
    'summary': summary,
    'content': content,
  };
}

/// Parent Tips & Guides section backed by Cloud Firestore with admin CRUD.
class ParentGuidesScreen extends StatefulWidget {
  const ParentGuidesScreen({super.key, this.isAdmin = false, this.firestore});

  final bool isAdmin;
  final FirebaseFirestore? firestore;

  @override
  State<ParentGuidesScreen> createState() => _ParentGuidesScreenState();
}

class _ParentGuidesScreenState extends State<ParentGuidesScreen> {
  String _selectedTopic = 'All';

  static const _topics = [
    'All',
    'Daily Care',
    'Communication',
    'Education',
    'Therapy Support',
    'Emotional Well-being',
    'Parent Guidance',
  ];

  static const List<ParentGuide> _fallbackGuides = [
    ParentGuide(
      id: 'g1',
      topic: 'Daily Care',
      title: 'Building Calm Morning Transitions',
      summary: 'Use visual schedules and predictable timers to ease mornings.',
      content: 'Lay out clothes the night before, use a 3-step picture chart (wake, dress, breakfast), and give a gentle 5-minute countdown before each transition.',
    ),
    ParentGuide(
      id: 'g2',
      topic: 'Communication',
      title: 'Encouraging Everyday Expression',
      summary: 'Combine pauses, gestures, and visual choice cards.',
      content: 'Pause for 5–7 seconds after asking a question so your child has processing time. Offer two clear visual choices during meals and play.',
    ),
    ParentGuide(
      id: 'g3',
      topic: 'Education',
      title: 'Preparing for IEP Meetings',
      summary: 'A practical checklist for partnering with teachers.',
      content: 'Write down your child’s strengths, sensory triggers, and top two goals before the meeting. Request accommodations in writing and agree on a review date.',
    ),
    ParentGuide(
      id: 'g4',
      topic: 'Therapy Support',
      title: 'Carrying Therapy Tips Home',
      summary: 'Turn 10 minutes of play into meaningful practice.',
      content: 'Ask your therapist for one simple activity to weave into daily routines. Short, joyful repetitions often build confidence faster than long drills.',
    ),
    ParentGuide(
      id: 'g5',
      topic: 'Emotional Well-being',
      title: 'Creating a Quiet Regulation Corner',
      summary: 'A soft, predictable space to pause when overwhelmed.',
      content: 'Use dim lighting, a comfortable cushion, headphones, or a favorite calm toy. Practice visiting the corner during peaceful moments too.',
    ),
    ParentGuide(
      id: 'g6',
      topic: 'Parent Guidance',
      title: 'Caring for Yourself as a Caregiver',
      summary: 'Small pauses and trusted support keep you resilient.',
      content: 'Keep a brief care note ready for trusted family members so you can take short breaks. Connect with local or online parent circles regularly.',
    ),
  ];

  CollectionReference<Map<String, dynamic>> get _collection =>
      (widget.firestore ?? FirebaseFirestore.instance).collection(
        'parent_guides',
      );

  Stream<List<ParentGuide>> _watchGuides() {
    try {
      return _collection
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return _fallbackGuides;
            return snapshot.docs
                .map((doc) => ParentGuide.fromMap(doc.id, doc.data()))
                .toList();
          })
          .handleError((_) => _fallbackGuides);
    } catch (_) {
      return Stream.value(_fallbackGuides);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Parent Tips & Guides')),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showGuideForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Guide'),
            )
          : null,
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final topic in _topics) ...[
                    ChoiceChip(
                      label: Text(topic),
                      selected: _selectedTopic == topic,
                      onSelected: (_) => setState(() => _selectedTopic = topic),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: StreamBuilder<List<ParentGuide>>(
                stream: _watchGuides(),
                initialData: _fallbackGuides,
                builder: (context, snapshot) {
                  final guides = (snapshot.data ?? _fallbackGuides)
                      .where(
                        (g) =>
                            _selectedTopic == 'All' ||
                            g.topic == _selectedTopic,
                      )
                      .toList();

                  if (guides.isEmpty) {
                    return const Center(
                      child: Text('No guides found for this topic.'),
                    );
                  }

                  return ListView.separated(
                    itemCount: guides.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final guide = guides[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            AppTokens.radiusLg,
                          ),
                          onTap: () => _showGuideDetails(context, guide),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Chip(
                                      label: Text(guide.topic),
                                      backgroundColor:
                                          colorScheme.secondaryContainer,
                                      side: BorderSide.none,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    const Spacer(),
                                    if (widget.isAdmin) ...[
                                      IconButton(
                                        tooltip: 'Edit guide',
                                        onPressed: () => _showGuideForm(
                                          context,
                                          existing: guide,
                                        ),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete guide',
                                        onPressed: () =>
                                            _collection.doc(guide.id).delete(),
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: colorScheme.error,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  guide.title,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  guide.summary,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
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

  void _showGuideDetails(BuildContext context, ParentGuide guide) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spaceLg,
          0,
          AppTokens.spaceLg,
          AppTokens.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(guide.topic), side: BorderSide.none),
            const SizedBox(height: 8),
            Text(
              guide.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(guide.content, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Future<void> _showGuideForm(
    BuildContext context, {
    ParentGuide? existing,
  }) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final summaryCtrl = TextEditingController(text: existing?.summary ?? '');
    final contentCtrl = TextEditingController(text: existing?.content ?? '');
    String topic = existing?.topic ?? 'Daily Care';

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Guide' : 'Edit Guide'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: topic,
                  decoration: const InputDecoration(labelText: 'Topic'),
                  items: _topics
                      .where((t) => t != 'All')
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => topic = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: summaryCtrl,
                  decoration: const InputDecoration(labelText: 'Summary'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: contentCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Detailed content',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      final data = {
        'title': titleCtrl.text.trim(),
        'topic': topic,
        'summary': summaryCtrl.text.trim(),
        'content': contentCtrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (existing == null) {
        await _collection.add(data);
      } else {
        await _collection.doc(existing.id).set(data, SetOptions(merge: true));
      }
    }

    titleCtrl.dispose();
    summaryCtrl.dispose();
    contentCtrl.dispose();
  }
}
