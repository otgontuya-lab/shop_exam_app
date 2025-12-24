import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/providers/favorites_provider.dart';
import '/providers/product_provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesProvider>();
    final products = context.watch<ProductsProvider>().products;

    final favProducts = products
        .where((p) => fav.favIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Дуртай бүтээгдэхүүнүүд")),
      body: favProducts.isEmpty
          ? const Center(child: Text("Дуртай бүтээгдэхүүн алга байна"))
          : ListView.builder(
              itemCount: favProducts.length,
              itemBuilder: (ctx, i) {
                final p = favProducts[i];
                return ListTile(
                  leading: Image.network(
                    p.image,
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(
                    p.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text("\$${p.price}"),
                );
              },
            ),
    );
  }
}
