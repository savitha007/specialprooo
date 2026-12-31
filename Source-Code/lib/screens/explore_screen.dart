import 'package:material_ui/material_ui.dart';

import '../models/support_service.dart';
import '../services/support_services_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';
import 'service_detail_screen.dart';

/// Responsive Explore screen with multi-select search and filtering across
/// categories, locations, disability-related needs, and service types.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.repository});

  final SupportServicesRepository? repository;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late final SupportServicesRepository _repository;
  final TextEditingController _searchController = TextEditingController();

  final Set<String> _selectedCategories = {};
  final Set<String> _selectedLocations = {};
  final Set<String> _selectedNeeds = {};
  final Set<String> _selectedTypes = {};
  String _searchQuery = '';

  static const _categories = [
    'Therapy Centres',
    'Special Schools',
    'Support Groups',
  ];
  static const _locations = ['Coimbatore', 'Chennai', 'Bengaluru'];
  static const _needs = [
    'Speech',
    'Sensory',
    'Motor / Mobility',
    'Learning / IEP',
    'Behavioral',
  ];
  static const _serviceTypes = [
    'In-Person',
    'Online',
    'Early Intervention',
    'Parent Support',
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SupportServicesRepository();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategories.isNotEmpty ||
      _selectedLocations.isNotEmpty ||
      _selectedNeeds.isNotEmpty ||
      _selectedTypes.isNotEmpty;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategories.clear();
      _selectedLocations.clear();
      _selectedNeeds.clear();
      _selectedTypes.clear();
    });
  }

  void _toggle(Set<String> target, String value) {
    setState(() {
      if (target.contains(value)) {
        target.remove(value);
      } else {
        target.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Services'),
        actions: [
          if (_hasActiveFilters)
            TextButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear Filters'),
            ),
        ],
      ),
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: const InputDecoration(
                hintText: 'Search services, needs, locations, or types...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: AppTokens.spaceSm),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Filters (${_selectedCategories.length + _selectedLocations.length + _selectedNeeds.length + _selectedTypes.length} active)',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              children: [
                _FilterSection(
                  label: 'Category',
                  options: _categories,
                  selected: _selectedCategories,
                  onToggle: (v) => _toggle(_selectedCategories, v),
                ),
                _FilterSection(
                  label: 'Location',
                  options: _locations,
                  selected: _selectedLocations,
                  onToggle: (v) => _toggle(_selectedLocations, v),
                ),
                _FilterSection(
                  label: 'Needs',
                  options: _needs,
                  selected: _selectedNeeds,
                  onToggle: (v) => _toggle(_selectedNeeds, v),
                ),
                _FilterSection(
                  label: 'Service Type',
                  options: _serviceTypes,
                  selected: _selectedTypes,
                  onToggle: (v) => _toggle(_selectedTypes, v),
                ),
                const SizedBox(height: AppTokens.spaceSm),
              ],
            ),
            const SizedBox(height: AppTokens.spaceSm),
            Expanded(
              child: StreamBuilder<List<SupportService>>(
                stream: _repository.watchServices(),
                initialData: SupportServicesRepository.fallbackServices,
                builder: (context, snapshot) {
                  final services = snapshot.data ?? const <SupportService>[];
                  final query = _searchQuery.trim().toLowerCase();

                  final filtered = services.where((item) {
                    if (_selectedCategories.isNotEmpty &&
                        !_selectedCategories.contains(item.category)) {
                      return false;
                    }
                    if (_selectedLocations.isNotEmpty &&
                        !_selectedLocations.contains(item.city)) {
                      return false;
                    }
                    if (_selectedNeeds.isNotEmpty &&
                        !item.needs.any(_selectedNeeds.contains)) {
                      return false;
                    }
                    if (_selectedTypes.isNotEmpty &&
                        !item.serviceTypes.any(_selectedTypes.contains)) {
                      return false;
                    }
                    if (query.isEmpty) return true;
                    return item.name.toLowerCase().contains(query) ||
                        item.description.toLowerCase().contains(query) ||
                        item.city.toLowerCase().contains(query) ||
                        item.category.toLowerCase().contains(query) ||
                        item.needs.any(
                          (n) => n.toLowerCase().contains(query),
                        ) ||
                        item.serviceTypes.any(
                          (t) => t.toLowerCase().contains(query),
                        );
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('No support services match your filters.'),
                          if (_hasActiveFilters) ...[
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _clearFilters,
                              child: const Text('Clear Filters'),
                            ),
                          ],
                        ],
                      ),
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 760 ? 2 : 1;

                      if (columns == 1) {
                        return ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) => _ServiceCard(
                            service: filtered[index],
                            colorScheme: colorScheme,
                            textTheme: textTheme,
                          ),
                        );
                      }

                      return GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.5,
                            ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _ServiceCard(
                          service: filtered[index],
                          colorScheme: colorScheme,
                          textTheme: textTheme,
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

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.label,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String label;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final option in options)
                FilterChip(
                  label: Text(option),
                  selected: selected.contains(option),
                  onSelected: (_) => onToggle(option),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.colorScheme,
    required this.textTheme,
  });

  final SupportService service;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ServiceDetailScreen(service: service),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(service.category),
                    backgroundColor: colorScheme.secondaryContainer,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                  ),
                  const Spacer(),
                  const Icon(Icons.star, size: 16),
                  const SizedBox(width: 4),
                  Text(service.rating.toStringAsFixed(1)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                service.name,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  service.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${service.address}, ${service.city}',
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
