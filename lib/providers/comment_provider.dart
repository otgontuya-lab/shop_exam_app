import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment.dart';

class CommentsProvider {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Comment>> watchComments(int productId) {
    return _db
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Comment.fromDoc(d)).toList());
  }

  Future<void> addComment({
    required int productId,
    required String uid,
    required String email,
    required String text,
  }) async {
    await _db
        .collection('products')
        .doc(productId.toString())
        .collection('comments')
        .add({
          'uid': uid,
          'email': email,
          'text': text,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }
}
