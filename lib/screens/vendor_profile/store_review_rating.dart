import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_state.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../blocs/vendor/vendor_profile_bloc.dart';
import '../../blocs/vendor/vendor_profile_event.dart';
import '../review_ratings_screen/gallery_viewer_screen.dart';
import '../review_ratings_screen/photo_grid_page.dart';
import '../review_ratings_screen/read_more_text.dart';
import '../../models/vendor_profile.dart';
import '../../components/loading_indicator.dart';

class StoreReviewRating extends StatefulWidget {
  final String storeId;
  final List<Review> review;
  final double averageRating;
  final int totalReviews;
  final StarBreakdown starBreakdown;
  final bool isFiltering;

  const StoreReviewRating({
    super.key,
    required this.storeId,
    required this.review,
    required this.averageRating,
    required this.totalReviews,
    required this.starBreakdown,
    this.isFiltering = false,
  });

  @override
  State<StoreReviewRating> createState() => _StoreReviewRatingState();
}

class _StoreReviewRatingState extends State<StoreReviewRating> {
  int? _selectedStarFilter;
  String sortBy = '';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                    "${widget.averageRating}",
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
                    _buildRatingBar(5, widget.starBreakdown.five, widget.totalReviews),
                    _buildRatingBar(4, widget.starBreakdown.four, widget.totalReviews),
                    _buildRatingBar(3, widget.starBreakdown.three, widget.totalReviews),
                    _buildRatingBar(2, widget.starBreakdown.two, widget.totalReviews),
                    _buildRatingBar(1, widget.starBreakdown.one, widget.totalReviews),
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
          const Divider(),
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
          // Customer Photos & Videos
          // if (state is ReviewRatingLoaded) ...[
          //   if (state.allAssets.isNotEmpty) ...[
          //     Text(
          //       "Customer Photos & Videos (${state.allAssets.length})",
          //       style: const TextStyle(fontWeight: FontWeight.bold),
          //     ),
          //     const SizedBox(height: 12),
          //   ],
          //   SizedBox(
          //     height: 80,
          //     child: ListView.builder(
          //       scrollDirection: Axis.horizontal,
          //       itemCount: state.allAssets.length > 4 ? 4 : state.allAssets.length,
          //       itemBuilder: (context, index) {
          //         bool isFourth = index == 3;
          //         bool moreThanFour = state.allAssets.length > 4;
          //         if (isFourth && moreThanFour) {
          //           return Stack(
          //             children: [
          //               _photoBox(state.allAssets[index]),
          //               Positioned.fill(
          //                 child: GestureDetector(
          //                   onTap: () {
          //                     Navigator.push(
          //                       context,
          //                       MaterialPageRoute(
          //                         builder: (_) => PhotosGridPage(images: state.allAssets),
          //                       ),
          //                     );
          //                   },
          //                   child: Container(
          //                     alignment: Alignment.center,
          //                     decoration: BoxDecoration(
          //                       borderRadius: BorderRadius.circular(6),
          //                     ),
          //                     child: Text(
          //                       "+${state.allAssets.length - 3}",
          //                       style: const TextStyle(color: Colors.white, fontSize: 16),
          //                     ),
          //                   ),
          //                 ),
          //               ),
          //             ],
          //           );
          //         }
          //         return GestureDetector(
          //           onTap: () {
          //             Navigator.push(
          //               context,
          //               MaterialPageRoute(
          //                 builder: (_) => GalleryViewer(images: state.allAssets[index]),
          //               ),
          //             );
          //           },
          //           child: _photoBox(state.allAssets[index]),
          //         );
          //       },
          //     ),
          //   ),
          // ],
          const SizedBox(height: 8),
          // Customer Reviews
          widget.totalReviews != 0
              ? Text(
            "Customer Reviews (${widget.totalReviews})",
            style: const TextStyle(fontWeight: FontWeight.bold),
          )
              : SizedBox.shrink(),
          if (widget.isFiltering)
            const Center(
              child: SizedBox(
                height: 250,
                width: double.infinity,
                child: LoadingIndicator(height: 30, width: 30),
              ),
            )
          else if (widget.review.isEmpty)
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Center(
                child: Text('No Review', style: TextStyle(color: Colors.black54)),
              ),
            )
          else
            const SizedBox(height: 8),
            SizedBox(
              height: 300,
              width: double.infinity,
              child: ListView.builder(
                itemCount: widget.review.length,
                padding: EdgeInsets.zero,
                itemBuilder: (context, index) {
                  final reviewList = widget.review[index];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: _reviewCard(review: reviewList),
                  );
                },
              ),
            ),
        ],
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

        // 🔹 Fire Bloc event to fetch filtered reviews
        context.read<VendorProfileBloc>().add(
          FetchVendorReviewRatingData(
            storeId: widget.storeId,
            starFilter: starValue?.toString() ?? '', // null = All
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
              timeago.format(DateTime.parse(review.createdAt.toString())),
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ReadMoreText(text: review.comment.toString(), trimLength: 150),
        const SizedBox(height: 8),
        Text(
          "Size bought: ${review.purchasedVariation ?? ""}",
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
                        builder: (_) => GalleryViewer(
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
          "${review.user!.firstName} ${review.user!.lastName}",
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
                    color: sortBy == 'Most Helpful' ? Colors.pink : Colors.black,
                  ),
                ),
                onTap: () {
                  setState(() => sortBy = 'most_impressed');
                  // 🔥 Bloc কে event fire করে sorted data আনার জন্য
                  context.read<VendorProfileBloc>().add(
                    FetchVendorReviewRatingData(
                      storeId: widget.storeId,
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
                  context.read<VendorProfileBloc>().add(
                    FetchVendorReviewRatingData(
                      storeId: widget.storeId,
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
