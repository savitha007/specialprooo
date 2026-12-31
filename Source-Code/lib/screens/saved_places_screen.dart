import 'package:material_ui/material_ui.dart';

import '../services/favourites_repository.dart';
import '../theme/app_tokens.dart';
import '../widgets/favourite_heart_button.dart';
import '../widgets/responsive_page_body.dart';

/// Displays all favourite therapy centres, special schools, and support groups
/// synchronized with the authenticated user's Firebase account.
class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key, required this.userId, this.repository});

  final String userId;
  final FavouritesRepository? repository;

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  late final FavouritesRepository _repository;
  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'Therapy Centres',
    'Special Schools',
    'Support Groups',
  ];

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ?? FavouritesRepository(userId: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Places')),
      body: ResponsivePageBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final category in _categories) ...[
                    ChoiceChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppTokens.spaceMd),
            Expanded(
              child: StreamBuilder<List<FavouritePlace>>(
                stream: _repository.watchFavourites(),
                initialData: const <FavouritePlace>[],
                builder: (context, snapshot) {
                  final items = (snapshot.data ?? const <FavouritePlace>[])
                      .where(
                        (item) =>
                            _selectedCategory == 'All' ||
                            item.category == _selectedCategory,
                      )
                      .toList();

                  if (items.isEmpty) {
                    return const Center(
                      child: Text(
                        'No saved places yet. Tap the heart icon on any listing to save it here.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final place = items[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colorScheme.primaryContainer,
                            child: Icon(
                              Icons.favorite,
                              color: colorScheme.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            place.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${place.category}\n${place.location}',
                          ),
                          isThreeLine: true,
                          trailing: FavouriteHeartButton(
                            isFavourite: true,
                            onToggle: () =>
                                _repository.removeFavourite(place.id),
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
}
