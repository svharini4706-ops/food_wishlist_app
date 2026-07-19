import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_model.dart';
import '../providers/food_provider.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final items = provider.wishlistItems;

    return Scaffold(
      appBar: AppBar(
        title: Text('My Wishlist (${provider.wishlistCount})'),
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Your wishlist is empty.\nTap the heart icon on any food to add it here.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final food = items[index];
                return _WishlistTile(food: food);
              },
            ),
    );
  }
}

class _WishlistTile extends StatelessWidget {
  final FoodModel food;
  const _WishlistTile({required this.food});

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove from Wishlist'),
        content: const Text('Remove this item from your wishlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<FoodProvider>().removeFromWishlist(food.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Removed from wishlist')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 70,
                height: 70,
                child: food.imageUrl.isNotEmpty
                    ? Image.network(food.imageUrl, fit: BoxFit.cover)
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.fastfood),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(food.category, style: TextStyle(color: Colors.grey[600])),
                  Row(
                    children: [
                      Text('₹${food.price.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(food.averageRating.toStringAsFixed(1)),
                    ],
                  ),
                  Text(
                    food.isAvailable ? 'Available' : 'Unavailable',
                    style: TextStyle(
                      color: food.isAvailable ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_shopping_cart),
                  tooltip: 'Add to Cart',
                  onPressed: food.isAvailable
                      ? () {
                          context.read<FoodProvider>().addToCart(food.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to cart')),
                          );
                        }
                      : null,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Remove from Wishlist',
                  onPressed: () => _confirmRemove(context),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/foodDetails', arguments: food.id);
                  },
                  child: const Text('View Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}