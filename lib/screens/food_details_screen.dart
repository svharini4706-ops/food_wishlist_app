import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import 'review_screen.dart';

class FoodDetailsScreen extends StatefulWidget {
  final String foodId;

  const FoodDetailsScreen({super.key, required this.foodId});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FoodProvider>().markAsViewed(widget.foodId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final food = provider.getFoodById(widget.foodId);

    if (food == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Food Details')),
        body: const Center(child: Text('Item not found.')),
      );
    }

    final isWishlisted = provider.isWishlisted(food.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(food.name),
        actions: [
          IconButton(
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: isWishlisted ? Colors.red : null,
            ),
            onPressed: () async {
              final added = await context.read<FoodProvider>().toggleWishlist(food.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      added ? 'Added to Wishlist Successfully' : 'Removed from Wishlist',
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.5,
              child: food.imageUrl.isNotEmpty
                  ? Image.network(food.imageUrl, fit: BoxFit.cover)
                  : Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.fastfood, size: 60),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(food.category, style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '₹${food.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      Text(' ${food.averageRating.toStringAsFixed(1)} (${food.totalReviews})'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food.isAvailable ? 'Available' : 'Currently Unavailable',
                    style: TextStyle(
                      color: food.isAvailable ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: food.isAvailable
                            ? () {
                                context.read<FoodProvider>().addToCart(food.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Added to cart')),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text('Add to Cart'),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReviewScreen(foodId: food.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.rate_review_outlined),
                        label: const Text('Ratings & Reviews'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}