import 'package:material_ui/material_ui.dart';

import '../models/support_group.dart';
import '../services/support_groups_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Displays parent & caregiver support groups from Firestore with save/bookmark
/// and detail sheet options.
class SupportGroupsScreen extends StatefulWidget {
  const SupportGroupsScreen({super.key, this.userId, this.repository});

  final String? userId;
  final SupportGroupsRepository? repository;

  @override
  State<SupportGroupsScreen> createState() => _SupportGroupsScreenState();
}

class _SupportGroupsScreenState extends State<SupportGroupsScreen> {
  late final SupportGroupsRepository _repository;
  final Set<String> _savedIds = {'sg-1'};
  bool _savedOnly = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SupportGroupsRepository();
  }

  Future<void> _toggleSave(String groupId) async {
    final willSave = !_savedIds.contains(groupId);
    setState(() {
      if (willSave) {
        _savedIds.add(groupId);
      } else {
        _savedIds.remove(groupId);
      }
    });

    final uid = widget.userId;
    if (uid != null && uid.isNotEmpty) {
      try {
        await _repository.setGroupSaved(
          uid: uid,
          groupId: groupId,
          saved: willSave,
        );
      } catch (_) {
        // Keep local UI state responsive even if offline.
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Support Groups')),
      body: ResponsivePageBody(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: const InputDecoration(
                      hintText: 'Search support groups or locations...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilterChip(
                  label: const Text('Saved'),
                  selected: _savedOnly,
                  onSelected: (value) => setState(() => _savedOnly = value),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: StreamBuilder<List<SupportGroup>>(
                stream: _repository.watchGroups(),
                initialData: SupportGroupsRepository.fallbackGroups,
                builder: (context, snapshot) {
                  final groups = snapshot.data ?? const <SupportGroup>[];
                  final query = _searchQuery.trim().toLowerCase();

                  final filtered = groups.where((group) {
                    if (_savedOnly && !_savedIds.contains(group.id)) {
                      return false;
                    }
                    if (query.isEmpty) return true;
                    return group.name.toLowerCase().contains(query) ||
                        group.location.toLowerCase().contains(query) ||
                        group.description.toLowerCase().contains(query);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No support groups match your filters.'),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 760 ? 2 : 1;

                      Widget buildCard(SupportGroup group) {
                        final isSaved = _savedIds.contains(group.id);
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
                                        group.name,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: isSaved
                                          ? 'Remove from saved'
                                          : 'Save group',
                                      onPressed: () => _toggleSave(group.id),
                                      icon: Icon(
                                        isSaved
                                            ? Icons.bookmark
                                            : Icons.bookmark_border,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        group.location,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  group.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.schedule, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        group.meetingInfo,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(group.contactPhone)),
                                    FilledButton.tonal(
                                      onPressed: () =>
                                          _showDetailsSheet(context, group),
                                      child: const Text('View Details'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (columns == 1) {
                        return ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) =>
                              buildCard(filtered[index]),
                        );
                      }

                      return GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.4,
                            ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            buildCard(filtered[index]),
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

  void _showDetailsSheet(BuildContext context, SupportGroup group) {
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
            Text(
              group.name,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(group.description),
            const SizedBox(height: 10),
            Text('Location: ${group.location}'),
            const SizedBox(height: 6),
            Text('Meetings: ${group.meetingInfo}'),
            const SizedBox(height: 6),
            Text('Phone: ${group.contactPhone}'),
            const SizedBox(height: 6),
            Text('Email: ${group.contactEmail}'),
          ],
        ),
      ),
    );
  }
}
