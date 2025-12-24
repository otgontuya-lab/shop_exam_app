import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '/providers/auth_provider.dart';
import '/providers/product_provider.dart';
import '/providers/cart_provider.dart';
import '/providers/favorites_provider.dart';

import 'product_detail_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';

class ProductsOverviewScreen extends StatefulWidget {
  const ProductsOverviewScreen({super.key});

  @override
  State<ProductsOverviewScreen> createState() => _ProductsOverviewScreenState();
}

class _ProductsOverviewScreenState extends State<ProductsOverviewScreen> {
  bool _didInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_didInit) {
      _didInit = true;

      Future.microtask(() async {
        // 1) Products
        await context.read<ProductsProvider>().loadProducts();

        // 2) Favorites + Cart (Firebase)
        final user = context.read<AuthProvider>().user;
        if (user != null) {
          await context.read<FavoritesProvider>().loadFavorites(user.uid);
          await context.read<CartProvider>().loadCart(
            user.uid,
          ); // ✅ cart firebase-с ачаална
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final productsProvider = context.watch<ProductsProvider>();
    final cart = context.watch<CartProvider>();
    final fav = context.watch<FavoritesProvider>();

    final user = auth.user;
    final uid = user?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        actions: [
          //  Favorites list screen
          IconButton(
            tooltip: "Дуртай бүтээгдэхүүнүүд",
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),

          //  Cart icon + badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: "Сагс",
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const CartScreen()));
                },
              ),
              if (cart.itemCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${cart.itemCount}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // logout
          IconButton(
            tooltip: "Гарах",
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          ),
        ],
      ),

      body: productsProvider.loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await context.read<ProductsProvider>().loadProducts();

                if (uid != null) {
                  await context.read<FavoritesProvider>().loadFavorites(uid);
                  await context.read<CartProvider>().loadCart(
                    uid,
                  ); //  refresh дээр ч cart сэргээнэ
                }
              },
              child: ListView.builder(
                itemCount: productsProvider.products.length,
                itemBuilder: (ctx, i) {
                  final p = productsProvider.products[i];
                  final isFav = fav.isFav(p.id);

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p),
                          ),
                        );
                      },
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
                      subtitle: Text('\$${p.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🛒 Add to cart (Firebase)
                          IconButton(
                            tooltip: "Сагсанд нэмэх",
                            icon: const Icon(Icons.add_shopping_cart),
                            onPressed: uid == null
                                ? null
                                : () async {
                                    await context.read<CartProvider>().add(
                                      uid!,
                                      p,
                                    ); // ✅ uid хэрэгтэй
                                    ScaffoldMessenger.of(
                                      context,
                                    ).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text("Сагсанд нэмлээ"),
                                        duration: const Duration(seconds: 1),
                                        action: SnackBarAction(
                                          label: "Сагс",
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const CartScreen(),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                          ),

                          //  Favorite toggle (Firestore)
                          IconButton(
                            tooltip: "Дуртай",
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : null,
                            ),
                            onPressed: uid == null
                                ? null
                                : () async {
                                    await context
                                        .read<FavoritesProvider>()
                                        .toggleFavorite(uid!, p.id);
                                  },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
