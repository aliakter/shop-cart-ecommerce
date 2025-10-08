import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// A TikTok/Instagram-style reels viewer that matches the provided UI.
/// Focuses on the UI/UX layer with placeholder content. Each reel page
/// can have one or multiple product cards shown in a bottom horizontal
/// scroller, unique per reel.
class ReelsScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const ReelsScreen({super.key, this.onBack});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  // Simulated feed items (images used as backgrounds to avoid video setup)
  final List<_ReelItem> _items = [
    _ReelItem(
   profileAsset: 'assets/images/cloth_logo.webp',
   userHandle: 'Opolium Store',
      userFollowing: true,
      description: 'Eco tee',
      videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      products: const [
        _Product(
          title: 'Eco Tee – Green',
          priceText: '149',
          oldPriceText: '249',
          imageAsset: 'assets/images/eco_tee.webp',
        ),
        _Product(
          title: 'Wallet – Vegan Leather',
          priceText: '89',
          oldPriceText: '129',
          imageAsset: 'assets/images/wallet.webp',
        ),
      ],
      likes: 128,
      comments: 12,
    ),
   
    _ReelItem(
      profileAsset: 'assets/images/cloth_logo.webp',
      userHandle: 'Opolium Store',
      userFollowing: true,
      description: 'S24',
      videoUrl: 'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
      products: const [
        _Product(
          title: 'Samsung Galaxy S24 Lightyellow',
          priceText: '14,499',
          oldPriceText: '19,999',
          imageAsset: 'assets/images/samsung.jpeg',
        ),
      ],
      likes: 2,
      comments: 0,
    ),
    _ReelItem(
      profileAsset: 'assets/images/mart.jpeg',
      userHandle: 'Mart',
      userFollowing: true,
      description: 'Wireless Charger',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      products: const [
        _Product(
          title: 'Wireless Charger 15W',
          priceText: '1,299',
          oldPriceText: '1,999',
          imageAsset: 'assets/images/wireless_charger.webp',
        ),
      ],
      likes: 45,
      comments: 6,
    ),
    _ReelItem(
      profileAsset: 'assets/images/perfume_logo.webp',
      userHandle: 'Perfume House',
      userFollowing: false,
      description: 'Top fragrances',
      videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      products: const [
        _Product(
          title: 'Signature Perfume',
          priceText: '2,499',
          oldPriceText: '3,499',
          imageAsset: 'assets/images/perfumes.webp',
        ),
      ],
      likes: 312,
      comments: 21,
    ),
    _ReelItem(
      profileAsset: 'assets/images/shoes_logo.webp',
      userHandle: 'Shoe Hub',
      userFollowing: true,
      description: 'Daily sneakers',
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-5s.mp4',
      products: const [
        _Product(
          title: 'Running Shoes',
          priceText: '2,199',
          oldPriceText: '3,499',
          imageAsset: 'assets/images/shoes.webp',
        ),
        _Product(
          title: 'Tea Shirts',
          priceText: '299',
          oldPriceText: '499',
          imageAsset: 'assets/images/shirt.webp',
        ),
      ],
      likes: 87,
      comments: 9,
    ),
  
  ];

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Fullscreen vertical pager
        PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          onPageChanged: (i) => setState(() => _currentIndex = i),
          itemCount: _items.length,
          itemBuilder: (context, index) => _ReelPage(item: _items[index], isActive: index == _currentIndex),
        ),

        // Top bar: back arrow + tabs
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Back arrow to return to dashboard bottom bar
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (widget.onBack != null) {
                      widget.onBack!.call();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                ),
                
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReelPage extends StatefulWidget {
  const _ReelPage({required this.item, required this.isActive});
  final _ReelItem item;
  final bool isActive;

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  late final VideoPlayerController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl))
      ..setLooping(true)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _initialized = true);
        if (widget.isActive) _controller.play();
      });
  }

  @override
  void didUpdateWidget(covariant _ReelPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_initialized) {
      if (widget.isActive && !_controller.value.isPlaying) {
        _controller.play();
      } else if (!widget.isActive && _controller.value.isPlaying) {
        _controller.pause();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  final bottomSafe = MediaQuery.of(context).padding.bottom;
  final hasMultiple = widget.item.products.length > 1;
  // bottom bar hidden on reels; keeping layout paddings minimal
    return Stack(
      children: [
        // Background network video
        Positioned.fill(
          child: _initialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size.width,
                    height: _controller.value.size.height,
                    child: VideoPlayer(_controller),
                  ),
                )
              : Container(color: Colors.black12, child: const Center(child: CircularProgressIndicator())),
        ),

        // Right vertical action rail
        Positioned(
          right: 10,
          top: MediaQuery.of(context).size.height * 0.35,
          child: Column(
            children: [
              _ActionIcon(
                icon: Icons.favorite,
                label: widget.item.likes.toString(),
              ),
              const SizedBox(height: 16),
              _ActionIcon(
                icon: Icons.chat_bubble_outline,
                label: widget.item.comments.toString(),
              ),
              const SizedBox(height: 16),
              const _ActionIcon(
                icon: Icons.share,
                label: 'Share',
              ),
              const SizedBox(height: 16),
              const _ActionIcon(
                icon: Icons.more_horiz,
                label: 'More',
              ),
              const SizedBox(height: 16),
              // Seller profile avatar with a small badge
              Stack(
                alignment: Alignment.topRight,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/cloth_logo.webp',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: const Text('1', style: TextStyle(color: Colors.white, fontSize: 10, height: 1)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Bottom-left user + caption
        Positioned(
          left: 80,
          top: bottomSafe + 60,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HandlePill(handle: widget.item.userHandle, profileAsset: widget.item.profileAsset),
                  const SizedBox(width: 8),
                  if (widget.item.userFollowing)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        border: Border.all(color: Colors.white, width: 1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text('Following', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                ],
              ),
             
            ],
          ),
        ),

        // Bottom white product card(s) overlay (unique per reel)
        Positioned(
          left: 12,
          right: hasMultiple ? -32 : 12,
          bottom: bottomSafe + 10,
          child: SizedBox(
            height: 96,
      child: Builder(
              builder: (context) {
                final products = widget.item.products;
                final hasMultiple = products.length > 1;
                final screenW = MediaQuery.of(context).size.width;
                // Available width is screen width minus horizontal padding (12 + 12)
                final available = screenW - 24;
        // Keep a small peek of the next card visible when multiple products
        const peek = 36.0; // subtle reveal
        const separator = 12.0;
        final firstWidth = hasMultiple
          ? (available - (peek + separator)).clamp(260.0, 340.0)
          : 340.0;

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => _ProductCard(
                    product: products[i],
                    width: i == 0 ? firstWidth.toDouble() : 340.0,
                  ),
                );
              },
            ),
          ),
        ),
    
    
      ],
    );
  }
}

// (Tabs removed; back arrow only at top now)

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

class _HandlePill extends StatelessWidget {
  const _HandlePill({required this.handle, required this.profileAsset});
  final String handle;
  final String profileAsset;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: Colors.white,
          backgroundImage: AssetImage(profileAsset),
        ),
        const SizedBox(width: 6),
        Text(
          handle.startsWith('@') ? handle.substring(1) : handle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(blurRadius: 2, color: Colors.black54, offset: Offset(0, 1)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, this.width});
  final _Product product;
  final double? width;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
     padding: const EdgeInsets.only(left: 12),
      child: Row(
        children: [
          // Product image stack
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              product.imageAsset,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(width: 64, height: 64, color: Colors.grey[200]),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:  TextStyle(fontWeight: FontWeight.w500,color: Colors.grey[800]),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '₹${product.priceText}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                    if (product.oldPriceText != null && product.oldPriceText!.isNotEmpty)
                      Text(
                        '₹${product.oldPriceText}',
                        style: const TextStyle(
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(width: 6),
                    if (product.discountPercent != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-${product.discountPercent}%',
                          style: const TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
              
               Row(
  children: [
    Expanded(
      child: ElevatedButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Added to bag')),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          textStyle: const TextStyle(fontSize: 14),
        ),
        child: const Text('Add to bag'),
      ),
    ),
    const SizedBox(width: 10),
    Container(
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: const Icon(Icons.message, color: Colors.white),
        onPressed: () {},
      ),
    ),
      const SizedBox(width: 5),
  ],
),

              ],
            ),
          ),
          
        ],
      ),
    );
  }
}

class _ReelItem {
  final String profileAsset;
  final String userHandle;
  final bool userFollowing;
  final String description;
  final String videoUrl; // network video url
  final List<_Product> products; // per-reel unique products
  final int likes;
  final int comments;
  const _ReelItem({
    required this.profileAsset,
    required this.userHandle,
    required this.userFollowing,
    required this.description,
    required this.videoUrl,
    required this.products,
    required this.likes,
    required this.comments,
  });
}

class _Product {
  final String title;
  final String priceText;
  final String? oldPriceText;
  final String imageAsset;
  const _Product({
    required this.title,
    required this.priceText,
    this.oldPriceText,
    required this.imageAsset,
  });

  int? get discountPercent {
    if (oldPriceText == null || oldPriceText!.isEmpty) return null;
    final current = _parsePrice(priceText);
    final old = _parsePrice(oldPriceText!);
    if (current == null || old == null || old <= 0 || current >= old) return null;
    return ((1 - (current / old)) * 100).round();
  }

  double? _parsePrice(String value) {
    try {
      return double.parse(value.replaceAll(',', ''));
    } catch (_) {
      return null;
    }
  }
}