import 'package:flutter/material.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/widgets/price_pattern.dart';

class AudienceReplayScreen extends StatefulWidget {
  const AudienceReplayScreen({
    super.key,
    required this.title,
    required this.imageUrl,
    this.storeName,
    this.storeAvatarAsset = 'assets/images/cloth_logo.webp',
    this.products = const [],
    this.viewersLabel = '1.2k',
  });

  final String title;
  final String imageUrl;
  final String? storeName;
  final String storeAvatarAsset;
  final List<Deal> products;
  final String viewersLabel;

  @override
  State<AudienceReplayScreen> createState() => _AudienceReplayScreenState();
}

class _AudienceReplayScreenState extends State<AudienceReplayScreen> {
  bool _muted = false; // UI toggle only (no actual playback here)

  String _normalized(String p) => p.startsWith('assets/') ? p : 'assets/' + p;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              _normalized(widget.imageUrl),
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: Colors.black54, alignment: Alignment.center, child: const Icon(Icons.image, color: Colors.white38, size: 48)),
            ),
          ),
          // Dark scrim
          Positioned.fill(child: Container(color: Colors.black26)),

          // Header
          Positioned(
            left: 12,
            right: 12,
            top: top + 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _roundIconButton(context, Icons.arrow_back, () => Navigator.pop(context)),
                          const SizedBox(width: 8),
                          CircleAvatar(radius: 14, backgroundImage: AssetImage(widget.storeAvatarAsset)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.storeName ?? widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        margin: EdgeInsets.only(left: 60,top: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.yellow.shade700, borderRadius: BorderRadius.circular(16)),
                        child: const Text('Follow', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 12)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.visibility, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text(widget.viewersLabel, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Vertical right overlay (similar to live)
      Positioned(
            right: 8,
            bottom: bottom + 120,
            child: Column(
              children: [
                _roundIcon(_muted ? Icons.volume_off : Icons.volume_up, () {
                  setState(() => _muted = !_muted);
                }),
                const SizedBox(height: 12),
        _roundIcon(Icons.comment_outlined, () {}),
        const SizedBox(height: 12),
                _roundIcon(Icons.share, () {}),
                const SizedBox(height: 12),
                _roundIcon(Icons.shopping_bag_outlined, () {}),
                const SizedBox(height: 12),
                _roundIcon(Icons.storefront, _openShopSheet),
              ],
            ),
          ),

          // Center play icon
          const Positioned.fill(
            child: Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Icon(Icons.play_arrow, color: Colors.black, size: 34),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openShopSheet() {
    final h = MediaQuery.of(context).size.height * 0.7;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: h,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)) ),
              const SizedBox(height: 12),
              const Text('Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Divider(height: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: widget.products.isEmpty
                      ? const Center(child: Text('No products', style: TextStyle(color: Colors.black54)))
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                          itemCount: widget.products.length,
                          itemBuilder: (c, i) => _GridDealTile(deal: widget.products[i], index: i),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _roundIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44,
        height: 44,
  decoration: const BoxDecoration(color: Color(0x33000000), shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }

  Widget _roundIconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _GridDealTile extends StatelessWidget {
  const _GridDealTile({required this.deal, required this.index});
  final Deal deal;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(deal.imageUrl, fit: BoxFit.cover),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        deal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      PricePattern(priceText: deal.price, oldPriceText: deal.oldPrice, discountText: deal.discount),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 6,
            left: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
              child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
