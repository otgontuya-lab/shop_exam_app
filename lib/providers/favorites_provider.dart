import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FavoritesProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final Set<int> _favIds = {};
  Set<int> get favIds => _favIds;

  bool isFav(int productId) => _favIds.contains(productId);

  Future<void> loadFavorites(String uid) async {
    final snap = await _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .get();
    _favIds
      ..clear()
      ..addAll(snap.docs.map((d) => int.parse(d.id)));
    notifyListeners();
  }

  Future<void> toggleFavorite(String uid, int productId) async {
    final ref = _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(productId.toString());

    if (_favIds.contains(productId)) {
      await ref.delete();
      _favIds.remove(productId);
    } else {
      await ref.set({
        'productId': productId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _favIds.add(productId);
    }
    notifyListeners();
  }
}
