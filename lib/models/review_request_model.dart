class ReviewRequestModel {
  final double rating;
  final String comment;
  final String purchasedVeriation;
  final List<String> images;

  ReviewRequestModel({
    required this.rating,
    required this.comment,
    required this.purchasedVeriation,
    required this.images,
  });

  Map<String, dynamic> toJson() {
    return {
      "rating": rating,
      "comment": comment,
      "purchasedVeriation": purchasedVeriation,
      "images": images,
    };
  }
}
