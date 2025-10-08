class TaggedProduct {
  final String id;
  final String title;
  final String imageAsset;
  final String price; // current price as string (₹)
  final String? oldPrice; // optional old price

  const TaggedProduct({
    required this.id,
    required this.title,
    required this.imageAsset,
    required this.price,
    this.oldPrice,
  });

  int? get discountPercent {
    if (oldPrice == null) return null;
    final double? oldP = double.tryParse(oldPrice!.replaceAll(',', ''));
    final double? newP = double.tryParse(price.replaceAll(',', ''));
    if (oldP == null || newP == null || oldP <= 0 || newP >= oldP) return null;
    return (((oldP - newP) / oldP) * 100).round();
  }
}
