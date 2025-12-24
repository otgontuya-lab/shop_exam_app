import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '/providers/auth_provider.dart';
import '/providers/comment_provider.dart';
import '../models/comment.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _controller = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    setState(() => _sending = true);

    try {
      await context.read<CommentsProvider>().addComment(
        productId: widget.product.id,
        uid: user.uid,
        email: user.email ?? 'unknown',
        text: text,
      );
      _controller.clear();
      FocusScope.of(context).unfocus();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(title: const Text("Product Detail")),
      body: Column(
        children: [
          // --- Product info ---
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Center(
                  child: Image.network(
                    p.image,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  p.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text("\$${p.price}", style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),
                Text(p.description),
                const SizedBox(height: 18),
                const Text(
                  "Сэтгэгдлүүд",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                // --- Comments list (stream) ---
                StreamBuilder<List<Comment>>(
                  stream: context.read<CommentsProvider>().watchComments(p.id),
                  builder: (ctx, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final comments = snap.data ?? [];
                    if (comments.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text("Одоогоор сэтгэгдэл алга байна."),
                      );
                    }

                    return Column(
                      children: comments.map((c) {
                        final dateText = c.createdAt == null
                            ? ""
                            : "${c.createdAt!.year}-${c.createdAt!.month.toString().padLeft(2, '0')}-${c.createdAt!.day.toString().padLeft(2, '0')}";

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text(
                              c.text,
                              style: const TextStyle(fontSize: 14),
                            ),
                            subtitle: Text("${c.email}  $dateText"),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),

          // --- Comment input ---
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                border: const Border(top: BorderSide(width: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: "Сэтгэгдэл бичих...",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _sendComment,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
