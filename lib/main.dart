import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/food_provider.dart';
import 'screens/main_navigation.dart';
import 'screens/wishlist_screen.dart';
import 'screens/recently_viewed_screen.dart';
import 'screens/food_details_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => FoodProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Wishlist App',
      debugShowCheckedModeBanner: false,
      home: const MainNavigation(),
      routes: {
        '/wishlist': (context) => const WishlistScreen(),
        '/recentlyViewed': (context) => const RecentlyViewedScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/foodDetails') {
          final foodId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => FoodDetailsScreen(foodId: foodId),
          );
        }
        return null;
      },
    );
  }
}