import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_model.dart';
import '../providers/food_provider.dart';
import '../widgets/food_card.dart';
import 'food_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    final demoFoods = <FoodModel>[
      FoodModel(
        id: '1',
        name: 'Margherita Pizza',
        category: 'Pizza',
        price: 249.0,
        imageUrl: 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002',
        averageRating: 4.3,
        totalReviews: 12,
        isAvailable: true,
      ),
      FoodModel(
        id: '2',
        name: 'Veg Burger',
        category: 'Burgers',
        price: 129.0,
        imageUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349',
        averageRating: 4.0,
        totalReviews: 8,
        isAvailable: true,
      ),
      FoodModel(
        id: '3',
        name: 'Chocolate Brownie',
        category: 'Desserts',
        price: 99.0,
        imageUrl: 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c',
        averageRating: 4.7,
        totalReviews: 20,
        isAvailable: false,
      ),
    ];

    if (mounted) {
      context.read<FoodProvider>().setFoods(demoFoods);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final foods = provider.allFoods;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Wishlist App'),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.favorite),
                tooltip: 'Wishlist',
                onPressed: () => Navigator.pushNamed(context, '/wishlist'),
              ),
              if (provider.wishlistCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${provider.wishlistCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Recently Viewed',
            onPressed: () => Navigator.pushNamed(context, '/recentlyViewed'),
          ),
        ],
      ),
      body: foods.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: foods.length,
              itemBuilder: (context, index) {
                final food = foods[index];
                return FoodCard(
                  food: food,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FoodDetailsScreen(foodId: food.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}