import 'package:material_ui/material_ui.dart';

import '../models/special_school.dart';
import '../services/special_schools_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Displays special schools from Firestore with live updates and filters.
class SpecialSchoolsScreen extends StatefulWidget {
  const SpecialSchoolsScreen({super.key, this.repository});

  final SpecialSchoolsRepository? repository;

  @override
  State<SpecialSchoolsScreen> createState() => _SpecialSchoolsScreenState();
}

class _SpecialSchoolsScreenState extends State<SpecialSchoolsScreen> {
  late final SpecialSchoolsRepository _repository;
  String _selectedAgeGroup = 'All';
  String _searchQuery = '';

  static const _ageFilters = ['All', '3–5 yrs', '6–10 yrs', '11–16 yrs'];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SpecialSchoolsRepository();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Special Schools')),
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search school name, location, or facilities...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final age in _ageFilters)
                  ChoiceChip(
                    label: Text(age),
                    selected: _selectedAgeGroup == age,
                    onSelected: (_) => setState(() => _selectedAgeGroup = age),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: StreamBuilder<List<SpecialSchool>>(
                stream: _repository.watchSchools(),
                initialData: SpecialSchoolsRepository.fallbackSchools,
                builder: (context, snapshot) {
                  final schools = snapshot.data ?? const <SpecialSchool>[];
                  final query = _searchQuery.trim().toLowerCase();

                  final filtered = schools.where((school) {
                    if (_selectedAgeGroup != 'All' &&
                        !school.ageGroups.contains(_selectedAgeGroup)) {
                      return false;
                    }
                    if (query.isEmpty) return true;
                    return school.name.toLowerCase().contains(query) ||
                        school.location.toLowerCase().contains(query) ||
                        school.facilities.any(
                          (f) => f.toLowerCase().contains(query),
                        ) ||
                        school.educationalSupport.toLowerCase().contains(query);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text('No special schools match your filters.'),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 760 ? 2 : 1;

                      Widget buildCard(SpecialSchool school) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  school.name,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on_outlined,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        school.location,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final age in school.ageGroups)
                                      Chip(
                                        label: Text(age),
                                        backgroundColor:
                                            colorScheme.primaryContainer,
                                        side: BorderSide.none,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    for (final facility in school.facilities)
                                      Chip(
                                        label: Text(facility),
                                        backgroundColor:
                                            colorScheme.secondaryContainer,
                                        side: BorderSide.none,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  school.educationalSupport,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(Icons.phone_outlined, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(school.contactPhone)),
                                    FilledButton.tonal(
                                      onPressed: () =>
                                          _showDetailsSheet(context, school),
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
                              childAspectRatio: 1.35,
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

  void _showDetailsSheet(BuildContext context, SpecialSchool school) {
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
              school.name,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text('Location: ${school.location}'),
            const SizedBox(height: 6),
            Text('Age Groups: ${school.ageGroups.join(', ')}'),
            const SizedBox(height: 6),
            Text('Facilities: ${school.facilities.join(', ')}'),
            const SizedBox(height: 6),
            Text('Educational Support: ${school.educationalSupport}'),
            const SizedBox(height: 6),
            Text('Phone: ${school.contactPhone}'),
            const SizedBox(height: 6),
            Text('Email: ${school.contactEmail}'),
          ],
        ),
      ),
    );
  }
}
