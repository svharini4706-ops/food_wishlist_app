import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/review_model.dart';
import '../providers/food_provider.dart';
import '../widgets/rating_bar_widget.dart';

class ReviewScreen extends StatefulWidget {
  final String foodId;
  final String currentUserName;

  const ReviewScreen({
    super.key,
    required this.foodId,
    this.currentUserName = 'Guest User',
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  int _rating = 0;
  String? _ratingError;

  List<ReviewModel> _existingReviews = [];
  Map<int, int> _distribution = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
  double _averageRating = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<FoodProvider>();
    final reviews = await provider.getReviewsFor(widget.foodId);
    final dist = await provider.getRatingDistribution(widget.foodId);
    final total = reviews.fold<int>(0, (sum, r) => sum + r.rating);
    setState(() {
      _existingReviews = reviews;
      _distribution = dist;
      _averageRating = reviews.isEmpty ? 0.0 : total / reviews.length;
      _loading = false;
    });
  }

  Future<void> _submitReview() async {
    setState(() {
      _ratingError = _rating == 0 ? 'Rating is required.' : null;
    });

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || _rating == 0) return;

    final review = ReviewModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      foodId: widget.foodId,
      userName: widget.currentUserName,
      rating: _rating,
      title: _titleController.text.trim(),
      comment: _commentController.text.trim(),
      date: DateTime.now(),
    );

    await context.read<FoodProvider>().submitReview(review);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Review submitted successfully')),
    );

    _titleController.clear();
    _commentController.clear();
    setState(() => _rating = 0);
    await _loadData();
  }

  void _cancel() {
    _titleController.clear();
    _commentController.clear();
    setState(() {
      _rating = 0;
      _ratingError = null;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ratings & Reviews')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingSummaryWidget(
                    averageRating: _averageRating,
                    totalReviews: _existingReviews.length,
                    distribution: _distribution,
                  ),
                  const Divider(height: 32),
                  const Text('Write a Review',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Rating'),
                        const SizedBox(height: 4),
                        StarInputWidget(
                          rating: _rating,
                          onChanged: (value) {
                            setState(() {
                              _rating = value;
                              _ratingError = null;
                            });
                          },
                        ),
                        if (_ratingError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, bottom: 8),
                            child: Text(
                              _ratingError!,
                              style: const TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            labelText: 'Review Title',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Review title cannot be empty.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _commentController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Comments',
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return 'Review cannot be empty.';
                            }
                            if (text.length < 10) {
                              return 'Review must be at least 10 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            ElevatedButton(
                              onPressed: _submitReview,
                              child: const Text('Submit Review'),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: _cancel,
                              child: const Text('Cancel'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 32),
                  const Text('Customer Reviews',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_existingReviews.isEmpty)
                    const Text('No reviews yet. Be the first to review!'),
                  ..._existingReviews.map((r) => _ReviewTile(review: r)),
                ],
              ),
            ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(review.date);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(dateStr, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < review.rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(review.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(review.comment),
          ],
        ),
      ),
    );
  }
}