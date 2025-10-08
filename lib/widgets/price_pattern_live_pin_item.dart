import 'package:flutter/material.dart';

/// Renders: old price (struck, grey), current price (red, bold), and -XX% discount.
/// Accepts string inputs and tolerates values like "1699", "1,699", or "50 zł".
class PricePatternLivePinItem extends StatelessWidget {
  final dynamic priceText; // current price
  final dynamic oldPriceText; // original price
  final dynamic discountText; // percent, e.g., "50"
  final String currencySymbol;
  final double spacing;

  const PricePatternLivePinItem({
    super.key,
    required this.priceText,
    this.oldPriceText,
    this.discountText,
    this.currencySymbol = '₹',
    this.spacing = 6,
  });

  static double? _parseNumber(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final cleaned = raw
        .replaceAll(RegExp(r'[^0-9.,]'), '') // keep digits and separators
        .replaceAll(',', ''); // drop thousand separator
    return double.tryParse(cleaned);
  }

  static int? _parsePercent(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  String _fmt(double? n) {
    if (n == null) return '';
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toStringAsFixed(0); // show as integer for compact UI
  }

  @override
  Widget build(BuildContext context) {
    final price = _parseNumber(priceText);
    final old = _parseNumber(oldPriceText);
    int? percent = _parsePercent(discountText);
    if ((percent == null || percent == 0) && old != null && price != null && old > 0 && old > price) {
      percent = (((old - price) / old) * 100).round();
    }

    final List<Widget> tokens = [];
    if (old != null && old > 0 && (price == null || old > price)) {
      tokens.add(Text(
        '$currencySymbol ${_fmt(old)}',
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.lineThrough,
        ),
      ));
    }
    if (price != null) {
      tokens.add(Text(
        '$currencySymbol ${_fmt(price)}',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.red.shade700,
        ),
      ));
    }
    if (percent != null && percent > 0) {
      tokens.add(Text(
        '-$percent%',
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ));
    }

    return Wrap(
      spacing: spacing,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: tokens,
    );
  }
}
