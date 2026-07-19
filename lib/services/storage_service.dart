import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/review_model.dart';

class StorageService {
  static const String _wishlistKey = 'wishlist_ids';
  static const String _reviewsKey = 'reviews_list';
  static const String _recentlyViewedKey = 'recently_viewed_list';

  Future<List<String>> getWishlistIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_wishlistKey) ?? [];
  }

  Future<bool> isInWishlist(String foodId) async {
    final ids = await getWishlistIds();
    return ids.contains(foodId);
  }

  Future<bool> toggleWishlist(String foodId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_wishlistKey) ?? [];
    bool added;
    if (ids.contains(foodId)) {
      ids.remove(foodId);
      added = false;
    } else {
      ids.add(foodId);
      added = true;
    }
    await prefs.setStringList(_wishlistKey, ids);
    return added;
  }

  Future<void> removeFromWishlist(String foodId) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_wishlistKey) ?? [];
    ids.remove(foodId);
    await prefs.setStringList(_wishlistKey, ids);
  }

  Future<List<ReviewModel>> getReviews(String foodId) async {
    final all = await getAllReviews();
    return all.where((r) => r.foodId == foodId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<List<ReviewModel>> getAllReviews() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_reviewsKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    return decoded.map((e) => ReviewModel.fromJson(e)).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    final prefs = await SharedPreferences.getInstance();
    final all = await getAllReviews();
    all.add(review);
    final encoded = jsonEncode(all.map((r) => r.toJson()).toList());
    await prefs.setString(_reviewsKey, encoded);
  }

  Future<Map<int, int>> getRatingDistribution(String foodId) async {
    final reviews = await getReviews(foodId);
    final Map<int, int> dist = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      if (dist.containsKey(r.rating)) {
        dist[r.rating] = dist[r.rating]! + 1;
      }
    }
    return dist;
  }

  Future<List<RecentlyViewedModel>> getRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recentlyViewedKey);
    if (raw == null || raw.isEmpty) return [];
    final List<dynamic> decoded = jsonDecode(raw);
    final items = decoded.map((e) => RecentlyViewedModel.fromJson(e)).toList();
    items.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
    return items;
  }

  Future<void> addRecentlyViewed(String foodId) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getRecentlyViewed();
    items.removeWhere((i) => i.foodId == foodId);
    items.insert(0, RecentlyViewedModel(foodId: foodId, viewedAt: DateTime.now()));
    final trimmed = items.take(50).toList();
    final encoded = jsonEncode(trimmed.map((i) => i.toJson()).toList());
    await prefs.setString(_recentlyViewedKey, encoded);
  }

  Future<void> removeRecentlyViewed(String foodId) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await getRecentlyViewed();
    items.removeWhere((i) => i.foodId == foodId);
    final encoded = jsonEncode(items.map((i) => i.toJson()).toList());
    await prefs.setString(_recentlyViewedKey, encoded);
  }

  Future<void> clearRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentlyViewedKey);
  }
}