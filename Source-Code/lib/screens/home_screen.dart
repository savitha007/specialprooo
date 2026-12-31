import 'package:material_ui/material_ui.dart';

import '../core/breakpoints.dart';
import '../providers/app_state.dart';
import '../widgets/responsive_page_body.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final child = state.child;
    final nextAppointment =
        state.appointments.isNotEmpty ? state.appointments.first : null;
    final bookmarkedCount =
        state.resources.where((r) => r.isBookmarked).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SpecialPro'),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: state.toggleThemeMode,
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
              final statColumns = Breakpoints.gridColumns(constraints.maxWidth);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome / Child profile hero card
                  Card(
                    color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            child: Text(
                              child.name.isNotEmpty ? child.name[0] : 'S',
                              style: textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back, ${child.primaryCaregiver}',
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${child.name} • ${child.ageYears} yrs • ${child.supportFocus}',
                                  style: textTheme.bodyMedium?.copyWith(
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
                  const SizedBox(height: 20),

                  // Responsive stats grid
                  GridView.count(
                    crossAxisCount: statColumns == 1 ? 2 : statColumns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: statColumns == 1 ? 1.15 : 1.35,
                    children: [
                      StatCard(
                        icon: Icons.checklist,
                        label: 'Routines Done',
                        value:
                            '${state.completedRoutinesCount}/${state.routines.length}',
                        subtitle: 'Today',
                      ),
                      StatCard(
                        icon: Icons.calendar_today,
                        label: 'Upcoming Visits',
                        value: '${state.appointments.length}',
                        subtitle: nextAppointment?.dateLabel ?? 'None',
                      ),
                      StatCard(
                        icon: Icons.bookmark_outline,
                        label: 'Saved Guides',
                        value: '$bookmarkedCount',
                        subtitle: 'Resources',
                      ),
                      StatCard(
                        icon: Icons.support_agent,
                        label: 'Emergency Line',
                        value: 'Ready',
                        subtitle: 'In Profile',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Two-column layout on tablet/web, stacked on mobile
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _buildTodayRoutines(context)),
                        const SizedBox(width: 20),
                        Expanded(flex: 2, child: _buildNextAppointment(context)),
                      ],
                    )
                  else ...[
                    _buildTodayRoutines(context),
                    const SizedBox(height: 20),
                    _buildNextAppointment(context),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTodayRoutines(BuildContext context) {
    final preview = state.routines.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Today’s Routines',
          actionLabel: 'View all',
          onAction: () => state.selectTab(1),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < preview.length; i++) ...[
                CheckboxListTile(
                  value: preview[i].isCompleted,
                  onChanged: (_) => state.toggleRoutine(preview[i].id),
                  title: Text(
                    preview[i].title,
                    style: TextStyle(
                      decoration: preview[i].isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle:
                      Text('${preview[i].timeLabel} • ${preview[i].category}'),
                ),
                if (i < preview.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNextAppointment(BuildContext context) {
    final next =
        state.appointments.isNotEmpty ? state.appointments.first : null;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Next Appointment',
          actionLabel: 'Schedule',
          onAction: () => state.selectTab(2),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: next == null
                ? const Text('No upcoming therapy appointments.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Chip(
                        label: Text(next.type),
                        backgroundColor: colorScheme.secondaryContainer,
                        side: BorderSide.none,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        next.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(next.specialist),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.schedule, size: 16),
                          const SizedBox(width: 6),
                          Text('${next.dateLabel} at ${next.timeLabel}'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 16),
                          const SizedBox(width: 6),
                          Expanded(child: Text(next.location)),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
