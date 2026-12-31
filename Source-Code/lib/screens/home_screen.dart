import 'package:material_ui/material_ui.dart';

import '../core/breakpoints.dart';
import '../providers/app_state.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';
import '../widgets/section_header.dart';
import 'special_schools_screen.dart';
import 'support_groups_screen.dart';
import 'therapy_centres_screen.dart';

class _DirectoryItem {
  const _DirectoryItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.distance,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String category;
  final String distance;
  final IconData icon;
}

class _RecommendedService {
  const _RecommendedService({
    required this.title,
    required this.description,
    required this.roleTag,
    required this.icon,
  });

  final String title;
  final String description;
  final String roleTag;
  final IconData icon;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  static const List<_DirectoryItem> _nearbyCentres = [
    _DirectoryItem(
      title: 'BrightSteps Therapy Centre',
      subtitle: 'Speech, OT & sensory integration',
      category: 'Therapy Centres',
      distance: '1.2 km',
      icon: Icons.medical_services_outlined,
    ),
    _DirectoryItem(
      title: 'Horizon Inclusive Academy',
      subtitle: 'Individualized IEP & small classrooms',
      category: 'Special Schools',
      distance: '2.4 km',
      icon: Icons.school_outlined,
    ),
    _DirectoryItem(
      title: 'CalmHands Family Circle',
      subtitle: 'Weekly parent peer support meetups',
      category: 'Support Groups',
      distance: '1.8 km',
      icon: Icons.groups_outlined,
    ),
  ];

  static const List<_RecommendedService> _allRecommendations = [
    _RecommendedService(
      title: 'Daily Visual Schedule Builder',
      description: 'Create calm morning and bedtime picture routines.',
      roleTag: 'Parent',
      icon: Icons.view_timeline_outlined,
    ),
    _RecommendedService(
      title: 'Caregiver Handoff Notes',
      description: 'Share meals, sensory cues, and medication logs safely.',
      roleTag: 'Caregiver',
      icon: Icons.assignment_outlined,
    ),
    _RecommendedService(
      title: 'IEP Classroom Accommodation Guide',
      description: 'Practical supports for inclusive learning environments.',
      roleTag: 'Educator',
      icon: Icons.menu_book_outlined,
    ),
    _RecommendedService(
      title: 'Session Progress Templates',
      description: 'Track speech, motor, and behavioral milestones easily.',
      roleTag: 'Therapist',
      icon: Icons.analytics_outlined,
    ),
    _RecommendedService(
      title: 'Local Parent Support Directory',
      description: 'Connect with nearby families and trusted mentors.',
      roleTag: 'All',
      icon: Icons.favorite_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final profile = widget.state.userProfile;
    final displayName = profile?.name ?? widget.state.child.primaryCaregiver;
    final userRole = profile?.role ?? 'Parent';
    final query = _searchQuery.trim().toLowerCase();

    final filteredCentres = _nearbyCentres.where((item) {
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    final recommended = _allRecommendations.where((item) {
      final matchesRole = item.roleTag == userRole || item.roleTag == 'All';
      if (!matchesRole) return false;
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpecialPro'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.state.toggleThemeMode,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;
              final categoryColumns = Breakpoints.isMobile(context) ? 1 : 3;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Personalized Welcome Banner (from Firebase user profile & role)
                  Card(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.7),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            child: Text(
                              displayName.isNotEmpty
                                  ? displayName[0].toUpperCase()
                                  : 'S',
                              style: textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTokens.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, $displayName',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$userRole View • Personalized support for your family',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(userRole),
                            backgroundColor: colorScheme.surface,
                            side: BorderSide.none,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),

                  // Search Bar
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: const InputDecoration(
                      hintText:
                          'Search therapy centres, schools, support groups...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: AppTokens.spaceMd),

                  // Quick Actions
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.checklist, size: 18),
                        label: const Text('Routines'),
                        onPressed: () => widget.state.selectTab(1),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.calendar_month, size: 18),
                        label: const Text('Schedule'),
                        onPressed: () => widget.state.selectTab(2),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.menu_book, size: 18),
                        label: const Text('Resources'),
                        onPressed: () => widget.state.selectTab(3),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.person_outline, size: 18),
                        label: const Text('Profile'),
                        onPressed: () => widget.state.selectTab(4),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceLg),

                  // Category Cards
                  const SectionHeader(title: 'Explore Support Categories'),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: categoryColumns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: categoryColumns == 1 ? 3.2 : 1.5,
                    children: [
                      _CategoryCard(
                        icon: Icons.medical_services_outlined,
                        title: 'Therapy Centres',
                        subtitle: 'Speech, OT & PT clinics',
                        onTap: () {
                          final isAdmin =
                              widget.state.userProfile?.role == 'Admin' ||
                              widget.state.userProfile?.role == 'Therapist';
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  TherapyCentresScreen(isAdmin: isAdmin),
                            ),
                          );
                        },
                      ),
                      _CategoryCard(
                        icon: Icons.school_outlined,
                        title: 'Special Schools',
                        subtitle: 'Inclusive learning spaces',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SpecialSchoolsScreen(),
                            ),
                          );
                        },
                      ),
                      _CategoryCard(
                        icon: Icons.groups_outlined,
                        title: 'Support Groups',
                        subtitle: 'Local parent communities',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SupportGroupsScreen(
                                userId: widget.state.userProfile?.uid,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.spaceLg),

                  // Nearby Support Centres & Role-Based Recommendations
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _buildNearbySection(context, filteredCentres),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 2,
                          child: _buildRecommendedSection(
                            context,
                            userRole,
                            recommended,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _buildNearbySection(context, filteredCentres),
                    const SizedBox(height: AppTokens.spaceLg),
                    _buildRecommendedSection(context, userRole, recommended),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNearbySection(BuildContext context, List<_DirectoryItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Nearby Support Centres'),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No support centres match your search.'),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  ListTile(
                    leading: CircleAvatar(child: Icon(items[i].icon, size: 20)),
                    title: Text(
                      items[i].title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${items[i].subtitle}\n${items[i].category}',
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      items[i].distance,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (i < items.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRecommendedSection(
    BuildContext context,
    String role,
    List<_RecommendedService> items,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Recommended for $role'),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No recommendations match your search.'),
            ),
          )
        else
          Column(
            children: [
              for (final item in items) ...[
                Card(
                  child: ListTile(
                    leading: Icon(
                      item.icon,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(item.description),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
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
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Icon(icon, color: colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
