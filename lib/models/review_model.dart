class ReviewModel {
  final String id;
  final String foodId;
  final String userName;
  final int rating;
  final String title;
  final String comment;
  final DateTime date;

  ReviewModel({
    required this.id,
    required this.foodId,
    required this.userName,
    required this.rating,
    required this.title,
    required this.comment,
    required this.date,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'].toString(),
      foodId: json['foodId'].toString(),
      userName: json['userName'] ?? 'Guest',
      rating: json['rating'] ?? 0,
      title: json['title'] ?? '',
      comment: json['comment'] ?? '',
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'foodId': foodId,
      'userName': userName,
      'rating': rating,
      'title': title,
      'comment': comment,
      'date': date.toIso8601String(),
    };
  }
}

class RecentlyViewedModel {
  final String foodId;
  final DateTime viewedAt;

  RecentlyViewedModel({required this.foodId, required this.viewedAt});

  factory RecentlyViewedModel.fromJson(Map<String, dynamic> json) {
    return RecentlyViewedModel(
      foodId: json['foodId'].toString(),
      viewedAt: DateTime.parse(json['viewedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodId': foodId,
      'viewedAt': viewedAt.toIso8601String(),
    };
  }
}