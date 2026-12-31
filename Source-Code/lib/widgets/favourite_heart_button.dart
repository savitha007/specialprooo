import 'package:material_ui/material_ui.dart';

/// Accessible heart icon toggle for saving/removing favourite places.
class FavouriteHeartButton extends StatelessWidget {
  const FavouriteHeartButton({
    super.key,
    required this.isFavourite,
    required this.onToggle,
  });

  final bool isFavourite;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: isFavourite ? 'Remove from Saved Places' : 'Save to Favourites',
      onPressed: onToggle,
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: isFavourite ? colorScheme.error : colorScheme.onSurfaceVariant,
      ),
    );
  }
}
