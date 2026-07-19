class FoodModel {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  final double averageRating;
  final int totalReviews;
  final bool isAvailable;

  FoodModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.isAvailable = true,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      averageRating: (json['averageRating'] ?? 0).toDouble(),
      totalReviews: json['totalReviews'] ?? 0,
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'averageRating': averageRating,
      'totalReviews': totalReviews,
      'isAvailable': isAvailable,
    };
  }

  FoodModel copyWith({
    double? averageRating,
    int? totalReviews,
    bool? isAvailable,
  }) {
    return FoodModel(
      id: id,
      name: name,
      category: category,
      price: price,
      imageUrl: imageUrl,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}