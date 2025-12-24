import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '/models/product.dart';
import '/models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final Map<int, CartItem> _items = {}; // key = productId
  Map<int, CartItem> get items => _items;

  int get itemCount => _items.length;

  double get total {
    double sum = 0;
    for (final item in _items.values) {
      sum += item.price * item.qty;
    }
    return sum;
  }

  CollectionReference<Map<String, dynamic>> _cartCol(String uid) {
    return _db.collection('users').doc(uid).collection('cart');
  }

  /// ✅ App restart хийсэн ч firebase-с cart сэргээж авна
  Future<void> loadCart(String uid) async {
    final snap = await _cartCol(uid).get();
    _items.clear();

    for (final d in snap.docs) {
      final m = d.data();
      final productId = int.tryParse(d.id) ?? (m['productId'] as int? ?? 0);
      if (productId == 0) continue;

      _items[productId] = CartItem(
        productId: productId,
        title: (m['title'] ?? '') as String,
        price: (m['price'] as num?)?.toDouble() ?? 0,
        image: (m['image'] ?? '') as String,
        qty: (m['qty'] as int?) ?? 1,
      );
    }
    notifyListeners();
  }

  /// ✅ Product-оо cart-д нэмэх (firebase-д хадгална)
  Future<void> add(String uid, Product p) async {
    final ref = _cartCol(uid).doc(p.id.toString());

    // Firestore дээр qty-г increment хийнэ (ачаалал даах найдвартай)
    await ref.set({
      'productId': p.id,
      'title': p.title,
      'price': p.price,
      'image': p.image,
      'qty': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Local state update
    if (_items.containsKey(p.id)) {
      _items[p.id]!.qty++;
    } else {
      _items[p.id] = CartItem(
        productId: p.id,
        title: p.title,
        price: p.price,
        image: p.image,
        qty: 1,
      );
    }
    notifyListeners();
  }

  /// ✅ +1 (firebase + local)
  Future<void> increaseById(String uid, int productId) async {
    final item = _items[productId];
    if (item == null) return;

    await _cartCol(uid).doc(productId.toString()).set({
      'qty': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    item.qty++;
    notifyListeners();
  }

  /// ✅ -1 (qty==1 бол устгана)
  Future<void> decrease(String uid, int productId) async {
    final item = _items[productId];
    if (item == null) return;

    if (item.qty > 1) {
      await _cartCol(uid).doc(productId.toString()).set({
        'qty': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      item.qty--;
    } else {
      await _cartCol(uid).doc(productId.toString()).delete();
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// ✅ бүрэн устгах
  Future<void> remove(String uid, int productId) async {
    await _cartCol(uid).doc(productId.toString()).delete();
    _items.remove(productId);
    notifyListeners();
  }

  /// ✅ cart clear (firebase дээрх бүх doc устгана)
  Future<void> clear(String uid) async {
    final snap = await _cartCol(uid).get();
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    await batch.commit();

    _items.clear();
    notifyListeners();
  }
}
