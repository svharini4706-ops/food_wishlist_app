import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/food_model.dart';
import '../providers/food_provider.dart';

class RecentlyViewedScreen extends StatelessWidget {
  const RecentlyViewedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final recentEntries = provider.recentlyViewed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Viewed'),
        actions: [
          if (recentEntries.isNotEmpty)
            TextButton(
              onPressed: () async {
                final foodProvider = context.read<FoodProvider>();
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Remove History'),
                    content: const Text('Clear all recently viewed items?'),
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
                if (confirmed == true) {
                  await foodProvider.clearRecentlyViewed();
                }
              },
              child: const Text('Remove History', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: recentEntries.isEmpty
          ? const Center(child: Text('No recently viewed items.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: recentEntries.length,
              itemBuilder: (context, index) {
                final entry = recentEntries[index];
                final food = provider.getFoodById(entry.foodId);
                if (food == null) return const SizedBox.shrink();
                return _RecentTile(food: food, viewedAt: entry.viewedAt);
              },
            ),
    );
  }
}

class _RecentTile extends StatelessWidget {
  final FoodModel food;
  final DateTime viewedAt;

  const _RecentTile({required this.food, required this.viewedAt});

  @override
  Widget build(BuildContext context) {
    final formatted = DateFormat('dd MMM yyyy, hh:mm a').format(viewedAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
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
                  Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(food.category, style: TextStyle(color: Colors.grey[600])),
                  Text(
                    'Viewed: $formatted',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await context.read<FoodProvider>().markAsViewed(food.id);
                    if (!context.mounted) return;
                    navigator.pushNamed('/foodDetails', arguments: food.id);
                  },
                  child: const Text('View Again'),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  tooltip: 'Remove',
                  onPressed: () {
                    context.read<FoodProvider>().removeFromRecentlyViewed(food.id);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}