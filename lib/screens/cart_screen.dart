import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/providers/auth_provider.dart';
import '/providers/cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final uid = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Сагс")),
      body: cart.items.isEmpty
          ? const Center(child: Text("Сагс хоосон байна"))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Нийт: \$${cart.total.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () => cart.clear(uid),
                        child: const Text("Бүгдийг устгах"),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    children: cart.items.values.map((item) {
                      final lineTotal = (item.price * item.qty).toStringAsFixed(
                        2,
                      );

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            item.image,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          "\$${item.price}  x ${item.qty}  =  \$$lineTotal",
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () =>
                                  cart.decrease(uid, item.productId),
                              icon: const Icon(Icons.remove),
                            ),
                            IconButton(
                              onPressed: () =>
                                  cart.increaseById(uid, item.productId),
                              icon: const Icon(Icons.add),
                            ),
                            IconButton(
                              onPressed: () => cart.remove(uid, item.productId),
                              icon: const Icon(Icons.delete),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }
}
