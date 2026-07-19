import 'package:flutter/foundation.dart';
import '../models/food_model.dart';
import '../models/review_model.dart';
import '../services/storage_service.dart';

class FoodProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();

  List<FoodModel> _allFoods = [];
  List<String> _wishlistIds = [];
  List<RecentlyViewedModel> _recentlyViewed = [];
  final List<String> _cartIds = [];

  List<FoodModel> get allFoods => _allFoods;
  List<String> get wishlistIds => _wishlistIds;
  List<RecentlyViewedModel> get recentlyViewed => _recentlyViewed;

  List<FoodModel> get wishlistItems =>
      _allFoods.where((f) => _wishlistIds.contains(f.id)).toList();

  int get wishlistCount => _wishlistIds.length;

  FoodProvider() {
    _init();
  }

  Future<void> _init() async {
    _wishlistIds = await _storage.getWishlistIds();
    _recentlyViewed = await _storage.getRecentlyViewed();
    notifyListeners();
  }

  void setFoods(List<FoodModel> foods) {
    _allFoods = foods;
    notifyListeners();
  }

  FoodModel? getFoodById(String id) {
    try {
      return _allFoods.firstWhere((f) => f.id == id);
    } catch (_) {
      return null;
    }
  }

  bool isWishlisted(String foodId) => _wishlistIds.contains(foodId);

  Future<bool> toggleWishlist(String foodId) async {
    final added = await _storage.toggleWishlist(foodId);
    _wishlistIds = await _storage.getWishlistIds();
    notifyListeners();
    return added;
  }

  Future<void> removeFromWishlist(String foodId) async {
    await _storage.removeFromWishlist(foodId);
    _wishlistIds = await _storage.getWishlistIds();
    notifyListeners();
  }

  void addToCart(String foodId) {
    if (!_cartIds.contains(foodId)) {
      _cartIds.add(foodId);
      notifyListeners();
    }
  }

  Future<void> submitReview(ReviewModel review) async {
    await _storage.addReview(review);
    await _recalculateRating(review.foodId);
    notifyListeners();
  }

  Future<List<ReviewModel>> getReviewsFor(String foodId) {
    return _storage.getReviews(foodId);
  }

  Future<Map<int, int>> getRatingDistribution(String foodId) {
    return _storage.getRatingDistribution(foodId);
  }

  Future<void> _recalculateRating(String foodId) async {
    final reviews = await _storage.getReviews(foodId);
    if (reviews.isEmpty) return;
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    final avg = total / reviews.length;

    final index = _allFoods.indexWhere((f) => f.id == foodId);
    if (index != -1) {
      _allFoods[index] = _allFoods[index].copyWith(
        averageRating: double.parse(avg.toStringAsFixed(1)),
        totalReviews: reviews.length,
      );
    }
  }

  Future<void> markAsViewed(String foodId) async {
    await _storage.addRecentlyViewed(foodId);
    _recentlyViewed = await _storage.getRecentlyViewed();
    notifyListeners();
  }

  Future<void> removeFromRecentlyViewed(String foodId) async {
    await _storage.removeRecentlyViewed(foodId);
    _recentlyViewed = await _storage.getRecentlyViewed();
    notifyListeners();
  }

  Future<void> clearRecentlyViewed() async {
    await _storage.clearRecentlyViewed();
    _recentlyViewed = [];
    notifyListeners();
  }
}