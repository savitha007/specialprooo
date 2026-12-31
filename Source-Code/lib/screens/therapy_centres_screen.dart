import 'package:material_ui/material_ui.dart';

import '../models/therapy_centre.dart';
import '../services/therapy_centres_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';
import 'appointment_booking_screen.dart';
import 'listing_detail_screen.dart';

/// Displays therapy centres from Firestore with admin management controls
/// for authorized administrators.
class TherapyCentresScreen extends StatefulWidget {
  const TherapyCentresScreen({
    super.key,
    this.isAdmin = false,
    this.repository,
  });

  final bool isAdmin;
  final TherapyCentresRepository? repository;

  @override
  State<TherapyCentresScreen> createState() => _TherapyCentresScreenState();
}

class _TherapyCentresScreenState extends State<TherapyCentresScreen> {
  late final TherapyCentresRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? TherapyCentresRepository();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Therapy Centres')),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _showCentreForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Centre'),
            )
          : null,
      body: ResponsivePageBody(
        child: StreamBuilder<List<TherapyCentre>>(
          stream: _repository.watchCentres(),
          initialData: TherapyCentresRepository.fallbackCentres,
          builder: (context, snapshot) {
            final centres = snapshot.data ?? const <TherapyCentre>[];
            if (centres.isEmpty) {
              return const Center(
                child: Text('No therapy centres listed yet.'),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 760 ? 2 : 1;

                Widget buildCard(TherapyCentre centre) {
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
                                  centre.name,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.star,
                                size: 16,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                centre.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final therapy in centre.therapies)
                                Chip(
                                  label: Text(therapy),
                                  backgroundColor:
                                      colorScheme.secondaryContainer,
                                  side: BorderSide.none,
                                  visualDensity: VisualDensity.compact,
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 16),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  centre.location,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${centre.distanceKm.toStringAsFixed(1)} km',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined, size: 16),
                              const SizedBox(width: 6),
                              Expanded(child: Text(centre.contactPhone)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              FilledButton.tonal(
                                onPressed: () =>
                                    _showDetailsSheet(context, centre),
                                child: const Text('View Details'),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const AppointmentBookingScreen(
                                            userId: 'demo-user',
                                          ),
                                    ),
                                  );
                                },
                                child: const Text('Book'),
                              ),
                              if (widget.isAdmin) ...[
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Edit centre',
                                  onPressed: () => _showCentreForm(
                                    context,
                                    existing: centre,
                                  ),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  tooltip: 'Delete centre',
                                  onPressed: () =>
                                      _repository.deleteCentre(centre.id),
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: colorScheme.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (columns == 1) {
                  return ListView.separated(
                    itemCount: centres.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => buildCard(centres[index]),
                  );
                }

                return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.45,
                  ),
                  itemCount: centres.length,
                  itemBuilder: (context, index) => buildCard(centres[index]),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showDetailsSheet(BuildContext context, TherapyCentre centre) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailScreen(
          initialData: ListingDetailData(
            name: centre.name,
            category: 'Therapy Centres',
            description:
                'Rated ${centre.rating.toStringAsFixed(1)} / 5.0 • ${centre.distanceKm.toStringAsFixed(1)} km away. Offering ${centre.therapies.join(', ')}.',
            address: centre.location,
            services: centre.therapies,
            phone: centre.contactPhone,
            email: centre.contactEmail,
            timings: centre.hours,
          ),
          collection: 'therapy_centres',
          documentId: centre.id,
        ),
      ),
    );
  }

  Future<void> _showCentreForm(
    BuildContext context, {
    TherapyCentre? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final therapiesCtrl = TextEditingController(
      text: existing?.therapies.join(', ') ?? 'Speech Therapy, OT',
    );
    final locationCtrl = TextEditingController(text: existing?.location ?? '');
    final phoneCtrl = TextEditingController(text: existing?.contactPhone ?? '');
    final emailCtrl = TextEditingController(text: existing?.contactEmail ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Add Therapy Centre' : 'Edit Centre'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Centre name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: therapiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Therapies (comma-separated)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: locationCtrl,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Contact phone'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Contact email'),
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
    );

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      final centre = TherapyCentre(
        id: existing?.id ?? '',
        name: nameCtrl.text.trim(),
        therapies: therapiesCtrl.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        location: locationCtrl.text.trim(),
        contactPhone: phoneCtrl.text.trim(),
        contactEmail: emailCtrl.text.trim(),
        rating: existing?.rating ?? 4.8,
        distanceKm: existing?.distanceKm ?? 2.0,
      );
      if (existing == null) {
        await _repository.addCentre(centre);
      } else {
        await _repository.updateCentre(centre);
      }
    }

    nameCtrl.dispose();
    therapiesCtrl.dispose();
    locationCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
  }
}
