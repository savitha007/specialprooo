import 'package:cloud_firestore/cloud_firestore.dart';

/// Favourite place stored under `users/{uid}/favourites/{itemId}`.
class FavouritePlace {
  const FavouritePlace({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
  });

  final String id;
  final String name;
  final String category;
  final String location;

  factory FavouritePlace.fromMap(String id, Map<String, dynamic> data) {
    return FavouritePlace(
      id: id,
      name: (data['name'] as String?) ?? 'Saved Place',
      category: (data['category'] as String?) ?? 'Therapy Centres',
      location: (data['location'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'category': category,
    'location': location,
    'savedAt': FieldValue.serverTimestamp(),
  };
}

/// Synchronizes favourites in Cloud Firestore per authenticated user.
class FavouritesRepository {
  FavouritesRepository({required this.userId, this.firestore});

  final String userId;
  final FirebaseFirestore? firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(userId)
          .collection('favourites');

  Stream<List<FavouritePlace>> watchFavourites() {
    try {
      return _collection
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => FavouritePlace.fromMap(doc.id, doc.data()))
                .toList(),
          )
          .handleError((_) => const <FavouritePlace>[]);
    } catch (_) {
      return Stream.value(const <FavouritePlace>[]);
    }
  }

  Future<void> addFavourite(FavouritePlace place) {
    return _collection.doc(place.id).set(place.toMap());
  }

  Future<void> removeFavourite(String id) {
    return _collection.doc(id).delete();
  }
}
