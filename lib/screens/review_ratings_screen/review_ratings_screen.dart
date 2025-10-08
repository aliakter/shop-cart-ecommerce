import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/review_rating/review_rating_bloc.dart';
import 'package:shop_cart/components/loading_indicator.dart';
import 'package:shop_cart/screens/review_ratings_screen/gallery_viewer_screen.dart';
import 'package:shop_cart/screens/review_ratings_screen/photo_grid_page.dart';
import 'package:shop_cart/screens/review_ratings_screen/read_more_text.dart';
import '../../blocs/review_rating/review_rating_event.dart';
import '../../blocs/review_rating/review_rating_state.dart';
import '../../models/review_rating_response.dart';
import 'package:timeago/timeago.dart' as timeago;

class RatingsReviewsScreen extends StatefulWidget {
  final String productId;

  const RatingsReviewsScreen({super.key, required this.productId});

  @override
  State<RatingsReviewsScreen> createState() => _RatingsReviewsScreenState();

  static Widget _buildRatingBar(int star, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text("$star ★", style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(
            child: LinearProgressIndicator(
              value: count / 465,
              // dynamically adjust with max count
              backgroundColor: Colors.grey[200],
              color: color,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 6),
          Text("$count", style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _RatingsReviewsScreenState extends State<RatingsReviewsScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _limit = 10;
  String sortBy = '';
  List<String> sampleImages = List.generate(
    30,
    (i) =>
        'https://cdn.kaykraft.com/wp-content/uploads/2025/01/SARI-HSL-MT-747.jpg',
  );
  int? _selectedStarFilter;

  @override
  void initState() {
    super.initState();
    context.read<ReviewRatingBloc>().add(ResetReviewRating());
    context.read<ReviewRatingBloc>().add(
      FetchReviewRatingData(
        productId: widget.productId,
        starFilter: '',
        sortBy: '',
      ),
    );
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<ReviewRatingBloc>().state;
        if (state is ReviewRatingLoaded && state.hasMore) {
          final nextPage = state.page + 1;
          context.read<ReviewRatingBloc>().add(
            FetchReviewRatingData(
              productId: widget.productId,
              starFilter: '',
              sortBy: '',
            ),
          );
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    context.read<ReviewRatingBloc>().add(
      FetchReviewRatingData(
        productId: widget.productId,
        starFilter: '',
        sortBy: '',
        refresh: true,
      ),
    );
    // wait until loaded or error (simple approach)
    await context.read<ReviewRatingBloc>().stream.firstWhere(
      (s) => s is! ReviewRatingLoading,
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text("Ratings & Reviews"),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: BlocBuilder<ReviewRatingBloc, ReviewRatingState>(
        builder: (context, state) {
          if (state is ReviewRatingLoading && state is! ReviewRatingLoaded) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReviewRatingError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [Text(state.message), const SizedBox(height: 12)],
              ),
            );
          } else if (state is ReviewRatingLoaded) {
            final reviewRating = state.reviewRating;
            final averageRating = state.averageRating;
            final starBreakdown = state.starBreakdown;
            final totalReviews = state.totalReviews;
            List<String> allAssets = state.allAssets;

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Rating Summary
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "$averageRating",
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(Icons.star, color: Colors.green, size: 30),
                            SizedBox(height: 4),
                            Text(
                              "1009 verified buyers",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
                        Flexible(
                          fit: FlexFit.loose,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildRatingBar(5, starBreakdown.five, totalReviews),
                              _buildRatingBar(4, starBreakdown.four, totalReviews),
                              _buildRatingBar(3, starBreakdown.three, totalReviews),
                              _buildRatingBar(2, starBreakdown.two, totalReviews),
                              _buildRatingBar(1, starBreakdown.one, totalReviews),
                            ],
                          ),
                        ),
                        // Expanded(
                        //   child: Column(
                        //     children: [
                        //       RatingsReviewsScreen._buildRatingBar(5, 465, Colors.teal),
                        //       RatingsReviewsScreen._buildRatingBar(4, 253, Colors.teal),
                        //       RatingsReviewsScreen._buildRatingBar(3, 104, Colors.teal),
                        //       RatingsReviewsScreen._buildRatingBar(2, 73, Colors.orange),
                        //       RatingsReviewsScreen._buildRatingBar(1, 114, Colors.red),
                        //     ],
                        //   ),
                        // )
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 10),
                    // Filter Buttons
                    const Text(
                      "Filter photos and reviews by",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFilterChip("All", null),
                        _buildFilterChip("5 ★", 5),
                        _buildFilterChip("4 ★", 4),
                        _buildFilterChip("3 ★", 3),
                        _buildFilterChip("2 ★", 2),
                        _buildFilterChip("1 ★", 1),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Sort Button
                    GestureDetector(
                      onTap: () {
                        _showSortSheet();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.arrow_upward,
                              size: 18,
                              color: Colors.red,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Most Helpful",
                              style: TextStyle(color: Colors.red, fontSize: 14),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.red,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Customer Photos & Videos
                    if (state is ReviewRatingLoaded) ...[
                      if (state.allAssets.isNotEmpty) ...[
                        Text(
                          "Customer Photos & Videos (${state.allAssets.length})",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                      ],
                      SizedBox(
                        height: 80,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.allAssets.length > 4 ? 4 : state.allAssets.length,
                          itemBuilder: (context, index) {
                            bool isFourth = index == 3;
                            bool moreThanFour = state.allAssets.length > 4;
                            if (isFourth && moreThanFour) {
                              return Stack(
                                children: [
                                  _photoBox(state.allAssets[index]),
                                  Positioned.fill(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => PhotosGridPage(images: state.allAssets),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          "+${state.allAssets.length - 3}",
                                          style: const TextStyle(color: Colors.white, fontSize: 16),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GalleryViewer(images: state.allAssets[index]),
                                  ),
                                );
                              },
                              child: _photoBox(state.allAssets[index]),
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    // Customer Reviews
                    totalReviews != 0
                        ? Text(
                          "Customer Reviews ($totalReviews)",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        )
                        : SizedBox.shrink(),
                    const SizedBox(height: 10),
                    if (state.isFiltering)
                      const Center(
                        child: SizedBox(
                          height: 250,
                          width: double.infinity,
                          child: LoadingIndicator(height: 30, width: 30),
                        ),
                      )
                    else if (reviewRating.isEmpty)
                      SizedBox(
                        height: 250,
                        width: double.infinity,
                        child: Center(
                          child: Text(
                            'No Review',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      )
                    else if (state is ReviewRatingLoaded)
                      SizedBox(
                        height: 300,
                        width: double.infinity,
                        child: ListView.builder(
                          itemCount: state.reviewRating.length,
                          itemBuilder: (context, index) {
                            final reviewList = state.reviewRating[index];
                            return _reviewCard(review: reviewList);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text(''));
          }
        },
      ),
    );
  }

  Widget _buildFilterChip(String text, int? starValue) {
    final isSelected = _selectedStarFilter == starValue;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStarFilter = starValue;
        });

        // 🔥 Bloc event fire করে নতুন ডেটা আনব
        context.read<ReviewRatingBloc>().add(
          FetchReviewRatingData(
            productId: widget.productId,
            starFilter: starValue?.toString() ?? '', // null হলে All
            sortBy: sortBy,
            refresh: true,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.red.withOpacity(0.1) : Colors.white,
          border: Border.all(color: isSelected ? Colors.red : Colors.grey),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.red : Colors.black87,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _reviewCard({required Review review}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "${review.rating} ★",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 6),
            Text(
              timeago.format(DateTime.parse(review.createdAt)),
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ReadMoreText(text: review.comment, trimLength: 150),
        const SizedBox(height: 8),
        Text(
          "Size bought: ${review.purchasedVeriation}",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (review.images.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: review.images.length,
              itemBuilder: (context, index) {
                final reviewImageUser = review.images[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => GalleryViewer(
                              images: reviewImageUser,
                              initialIndex: index,
                            ),
                      ),
                    );
                  },
                  child: Container(
                    width: 90,
                    height: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      image: DecorationImage(
                        image: NetworkImage(reviewImageUser),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 12),
        Text(
          "${review.user.firstName} ${review.user.lastName}",
          style: TextStyle(color: Colors.black),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _photoBox(String url, {bool isVideo = false}) {
    return Container(
      width: 90,
      height: 80,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
      child:
          isVideo
              ? const Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 30,
              )
              : null,
    );
  }

  Widget _buildRatingBar(int stars, int count, int totalReviews) {
    double progress = totalReviews > 0 ? count / totalReviews : 0.0;
    return Row(
      children: [
        Text('$stars ★'),
        const SizedBox(width: 8),
        Flexible(
          fit: FlexFit.loose,
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            color: _getStarColor(stars),
          ),
        ),
        const SizedBox(width: 8),
        Text('$count'),
      ],
    );
  }

  Color _getStarColor(int stars) {
    switch (stars) {
      case 5:
        return Colors.green;
      case 4:
        return Colors.blue;
      case 3:
        return Colors.yellow;
      case 2:
        return Colors.orange;
      case 1:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Sort Reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 18),
              ListTile(
                title: Text(
                  'Most Helpful',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color:
                        sortBy == 'Most Helpful' ? Colors.pink : Colors.black,
                  ),
                ),
                onTap: () {
                  setState(() => sortBy = 'most_impressed');
                  // 🔥 Bloc কে event fire করে sorted data আনার জন্য
                  context.read<ReviewRatingBloc>().add(
                    FetchReviewRatingData(
                      productId: widget.productId,
                      starFilter: _selectedStarFilter?.toString() ?? '',
                      sortBy: sortBy,
                      refresh: true, // refresh মানে filter/sort applied
                    ),
                  );
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                title: Text(
                  'Most Recent',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: sortBy == 'Most Recent' ? Colors.pink : Colors.black,
                  ),
                ),
                onTap: () {
                  setState(() => sortBy = 'latest');

                  // 🔥 Bloc কে event fire করে sorted data আনার জন্য
                  context.read<ReviewRatingBloc>().add(
                    FetchReviewRatingData(
                      productId: widget.productId,
                      starFilter: _selectedStarFilter?.toString() ?? '',
                      sortBy: sortBy,
                      refresh: true,
                    ),
                  );
                  Navigator.pop(ctx);
                },
              ),
              SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
