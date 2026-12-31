import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Unified detail model displayed for any therapy centre, special school,
/// or support group.
class ListingDetailData {
  const ListingDetailData({
    required this.name,
    required this.category,
    required this.description,
    required this.address,
    this.services = const <String>[],
    this.facilities = const <String>[],
    this.phone = '',
    this.email = '',
    this.website = '',
    this.timings = '',
    this.latitude,
    this.longitude,
  });

  final String name;
  final String category;
  final String description;
  final String address;
  final List<String> services;
  final List<String> facilities;
  final String phone;
  final String email;
  final String website;
  final String timings;
  final double? latitude;
  final double? longitude;

  /// True only when both coordinates are present and within valid WGS84 bounds.
  bool get hasVerifiedCoordinates =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180;

  factory ListingDetailData.fromMap(
    Map<String, dynamic> data, {
    required String fallbackCategory,
  }) {
    List<String> toList(dynamic raw) =>
        raw is List ? raw.map((e) => e.toString()).toList() : const <String>[];

    final rawLat = data['latitude'];
    final rawLng = data['longitude'];
    final lat = rawLat is num ? rawLat.toDouble() : null;
    final lng = rawLng is num ? rawLng.toDouble() : null;

    return ListingDetailData(
      name: (data['name'] as String?) ?? 'Listing',
      category: (data['category'] as String?) ?? fallbackCategory,
      description: (data['description'] as String?) ?? '',
      address:
          (data['address'] as String?) ?? (data['location'] as String?) ?? '',
      services: toList(data['services'] ?? data['therapies']),
      facilities: toList(data['facilities']),
      phone:
          (data['contactPhone'] as String?) ?? (data['phone'] as String?) ?? '',
      email:
          (data['contactEmail'] as String?) ?? (data['email'] as String?) ?? '',
      website: (data['website'] as String?) ?? '',
      timings:
          (data['hours'] as String?) ?? (data['meetingInfo'] as String?) ?? '',
      latitude: lat,
      longitude: lng,
    );
  }
}

/// Detailed information screen for therapy centres, special schools, and
/// support groups. Dynamically streams updates from Cloud Firestore when
/// [collection] and [documentId] are provided.
class ListingDetailScreen extends StatelessWidget {
  const ListingDetailScreen({
    super.key,
    required this.initialData,
    this.collection,
    this.documentId,
  });

  final ListingDetailData initialData;
  final String? collection;
  final String? documentId;

  @override
  Widget build(BuildContext context) {
    final canStream =
        collection != null && documentId != null && documentId!.isNotEmpty;

    if (!canStream) {
      return _buildScaffold(context, initialData);
    }

    Stream<ListingDetailData> stream;
    try {
      stream = FirebaseFirestore.instance
          .collection(collection!)
          .doc(documentId!)
          .snapshots()
          .map((doc) {
            final data = doc.data();
            if (data == null) return initialData;
            return ListingDetailData.fromMap(
              data,
              fallbackCategory: initialData.category,
            );
          })
          .handleError((_) => initialData);
    } catch (_) {
      return _buildScaffold(context, initialData);
    }

    return StreamBuilder<ListingDetailData>(
      stream: stream,
      initialData: initialData,
      builder: (context, snapshot) {
        return _buildScaffold(context, snapshot.data ?? initialData);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, ListingDetailData item) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    void notifyAction(String label, String value) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$label: $value')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Card(
                color: colorScheme.primaryContainer.withValues(alpha: 0.65),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Chip(
                        label: Text(item.category),
                        backgroundColor: colorScheme.surface,
                        side: BorderSide.none,
                      ),
                      const SizedBox(height: AppTokens.spaceSm),
                      Text(
                        item.name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: AppTokens.spaceSm),
                        Text(item.description, style: textTheme.bodyLarge),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.spaceMd),

              // Quick Contact Actions (Call, Email, Website)
              if (item.phone.isNotEmpty ||
                  item.email.isNotEmpty ||
                  item.website.isNotEmpty) ...[
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    if (item.phone.isNotEmpty)
                      FilledButton.icon(
                        onPressed: () => notifyAction('Calling', item.phone),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('Call'),
                      ),
                    if (item.email.isNotEmpty)
                      FilledButton.tonalIcon(
                        onPressed: () => notifyAction('Email', item.email),
                        icon: const Icon(Icons.email_outlined),
                        label: const Text('Email'),
                      ),
                    if (item.website.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => notifyAction('Website', item.website),
                        icon: const Icon(Icons.language_outlined),
                        label: const Text('Website'),
                      ),
                  ],
                ),
                const SizedBox(height: AppTokens.spaceMd),
              ],

              // Services & Facilities
              if (item.services.isNotEmpty) ...[
                _ChipCard(title: 'Services', items: item.services),
                const SizedBox(height: AppTokens.spaceMd),
              ],
              if (item.facilities.isNotEmpty) ...[
                _ChipCard(title: 'Facilities', items: item.facilities),
                const SizedBox(height: AppTokens.spaceMd),
              ],

              // Map & Location Section
              _MapLocationCard(
                item: item,
                onOpenDirections: (url) =>
                    notifyAction('Google Maps Directions', url),
              ),
              const SizedBox(height: AppTokens.spaceMd),

              // Address, Timings & Contact Details
              Card(
                child: Column(
                  children: [
                    if (item.address.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: const Text('Address'),
                        subtitle: Text(item.address),
                      ),
                    if (item.timings.isNotEmpty) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.schedule),
                        title: const Text('Available Timings'),
                        subtitle: Text(item.timings),
                      ),
                    ],
                    if (item.phone.isNotEmpty) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.phone_outlined),
                        title: const Text('Phone Number'),
                        subtitle: Text(item.phone),
                      ),
                    ],
                    if (item.email.isNotEmpty) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(item.email),
                      ),
                    ],
                    if (item.website.isNotEmpty) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.language_outlined),
                        title: const Text('Website'),
                        subtitle: Text(item.website),
                      ),
                    ],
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

class _MapLocationCard extends StatelessWidget {
  const _MapLocationCard({required this.item, required this.onOpenDirections});

  final ListingDetailData item;
  final ValueChanged<String> onOpenDirections;

  String? _buildDirectionsUrl() {
    if (item.hasVerifiedCoordinates) {
      return 'https://www.google.com/maps/dir/?api=1&destination=${item.latitude},${item.longitude}';
    }
    if (item.address.trim().isNotEmpty) {
      final encoded = Uri.encodeComponent(item.address.trim());
      return 'https://www.google.com/maps/dir/?api=1&destination=$encoded';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final directionsUrl = _buildDirectionsUrl();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.map_outlined, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Map & Location',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (directionsUrl == null)
              Text(
                'Location information is currently unavailable for this listing.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.address.isNotEmpty
                                ? item.address
                                : 'Verified location pin available',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (item.hasVerifiedCoordinates) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Verified coordinates: ${item.latitude!.toStringAsFixed(5)}, ${item.longitude!.toStringAsFixed(5)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => onOpenDirections(directionsUrl),
                icon: const Icon(Icons.directions_outlined),
                label: const Text('Open Directions in Google Maps'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChipCard extends StatelessWidget {
  const _ChipCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in items)
                  Chip(
                    label: Text(entry),
                    side: BorderSide.none,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
