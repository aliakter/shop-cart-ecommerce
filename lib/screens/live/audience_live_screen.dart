import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/utils/zego_config.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import 'package:android_pip/android_pip.dart';

class AudienceLiveScreen extends StatefulWidget {
  const AudienceLiveScreen({super.key, this.streamID, required this.storeName, required this.viewers, required this.products, this.storeAvatarAsset = 'assets/images/cloth_logo.webp'});

  final String? streamID; // ZEGO stream to play (optional for now)
  final String storeName;
  final int viewers;
  final List<Deal> products;
  final String storeAvatarAsset;

  @override
  State<AudienceLiveScreen> createState() => _AudienceLiveScreenState();
}

class _AudienceLiveScreenState extends State<AudienceLiveScreen> with WidgetsBindingObserver {
  // ZEGO play state
  bool _engineReady = false;
  String? _playingStream;
  Widget? _playView;
  int _playViewID = -1;
  bool _muted = false;
  bool _minimized = false;
  bool _uiHidden = false; // when true, only video is shown
  double _swipeDelta = 0; // accumulates horizontal drag
  late final DateTime _joinedAt = DateTime.now();

  // Products viewing state (bottom strip)
  late List<Deal> _displayProducts;
  bool _scrollLocked = false;
  int? _requestedNumber; // 1-based requested index to show
  final ScrollController _bottomScroll = ScrollController();
  Timer? _lockTimer;
  final Set<String> _pinned = <String>{};

  String get _elapsed {
    final d = DateTime.now().difference(_joinedAt);
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void initState() {
    super.initState();
  WidgetsBinding.instance.addObserver(this);
    _displayProducts = List<Deal>.from(widget.products);
    // Pin product number 2 by default (if available)
    if (widget.products.length > 1) {
      _pinned.add(widget.products[1].id);
    }
    _initZego();
  }

  @override
  void dispose() {
    _stopPlay();
    if (_engineReady) {
      ZegoExpressEngine.destroyEngine();
    }
    _lockTimer?.cancel();
    _bottomScroll.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When coming back from Android PiP, show overlays again
    if (state == AppLifecycleState.resumed && _uiHidden) {
      setState(() => _uiHidden = false);
    }
  }

  Future<void> _enterSystemPip() async {
    // Hide overlays so PiP shows clean video
    if (!_uiHidden) setState(() => _uiHidden = true);
    // Give a beat for the frame to draw without overlays
    await Future.delayed(const Duration(milliseconds: 80));
    try {
      await AndroidPIP().enterPipMode();
    } catch (_) {
      // If PiP fails (unsupported), restore overlays
      if (mounted) setState(() => _uiHidden = false);
    }
  }

  Future<void> _initZego() async {
    try {
      await Permission.microphone.request();
      final profile = ZegoEngineProfile(
        ZegoConfig.instance.appID,
        ZegoConfig.instance.scenario,
        appSign: ZegoConfig.instance.appSign,
        enablePlatformView: ZegoConfig.instance.enablePlatformView,
      );
      await ZegoExpressEngine.createEngineWithProfile(profile);
      _engineReady = true;
      if (widget.streamID != null && widget.streamID!.isNotEmpty) {
        _startPlay(widget.streamID!);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Player init failed: $e')));
      }
    }
  }

  Future<void> _startPlay(String streamID) async {
    if (!_engineReady) return;
    if (_playingStream == streamID) return;
    _playingStream = streamID;
    await ZegoExpressEngine.instance.createCanvasView((viewID) {
      _playViewID = viewID;
      final canvas = ZegoCanvas(viewID, viewMode: ZegoViewMode.AspectFill, backgroundColor: 0x000000);
      ZegoExpressEngine.instance.startPlayingStream(streamID, canvas: canvas);
    }).then((w) {
      if (!mounted) return;
      setState(() => _playView = w);
    });
  }

  Future<void> _stopPlay() async {
    if (_playingStream == null) return;
    try {
      await ZegoExpressEngine.instance.stopPlayingStream(_playingStream!);
      if (_playViewID != -1) {
        await ZegoExpressEngine.instance.destroyCanvasView(_playViewID);
      }
    } catch (_) {}
    _playingStream = null;
    _playView = null;
  }

  void _toggleMute() {
    _muted = !_muted;
    if (_playingStream != null) {
      ZegoExpressEngine.instance.mutePlayStreamAudio(_playingStream!, _muted);
    }
    setState(() {});
  }

  // Public helper: call this when audience asks for a product number (1-based)
  void focusProductByNumber(int number, {Duration lockFor = const Duration(seconds: 6)}) {
    if (number < 1 || number > widget.products.length) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Product not found')));
      return;
    }
    final target = widget.products[number - 1];
    final list = List<Deal>.from(_displayProducts);
    list.removeWhere((d) => d.id == target.id);
    list.insert(0, target);

    setState(() {
      _displayProducts = list;
      _requestedNumber = number;
      _scrollLocked = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_bottomScroll.hasClients) {
        _bottomScroll.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });

    _lockTimer?.cancel();
    _lockTimer = Timer(lockFor, () {
      if (!mounted) return;
      setState(() {
        _scrollLocked = false;
        _requestedNumber = null;
      });
    });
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
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 12),
              const Text('Products', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Divider(height: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: GridView.builder(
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

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    final hasMultiple = widget.products.length > 1;
    print('streamID: ${widget.streamID}');
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => _swipeDelta = 0,
        onHorizontalDragUpdate: (d) => _swipeDelta += d.delta.dx,
        onHorizontalDragEnd: (_) {
          const threshold = 40.0;
          if (_swipeDelta <= -threshold && !_uiHidden) {
            setState(() {
              _uiHidden = true;
              _minimized = false; // video goes full when UI hidden
            });
          } else if (_swipeDelta >= threshold && _uiHidden) {
            setState(() => _uiHidden = false);
          }
          _swipeDelta = 0;
        },
        onVerticalDragStart: (_) => _swipeDelta = 0,
        onVerticalDragUpdate: (d) => _swipeDelta += d.delta.dy,
        onVerticalDragEnd: (_) {
          const threshold = 40.0;
          if (_swipeDelta <= -threshold && !_uiHidden) {
            // swipe up hides
            setState(() {
              _uiHidden = true;
              _minimized = false;
            });
          } else if (_swipeDelta >= threshold && _uiHidden) {
            // swipe down shows
            setState(() => _uiHidden = false);
          }
          _swipeDelta = 0;
        },
        child: Stack(
        children: [
          // Video: full screen vs top-right PiP (no conflicting constraints)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            left: _minimized ? null : 0,
            right: _minimized ? 12 : 0,
            top: _minimized ? null : 0,
            bottom: _minimized ? (bottom + 140) : 0,
            width: _minimized ? 160 : null,
            height: _minimized ? 280 : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_minimized ? 12 : 0),
              child: _playView ??
               Container(color: Colors.black),
            ),
          ),
           // Top view
          Positioned(
            left: 12,
            right: 12,
            top: 12 + MediaQuery.of(context).padding.top,
            child: _overlayChild(Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                   
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(24)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              CircleAvatar(radius: 14, backgroundColor: Colors.white, backgroundImage: AssetImage(widget.storeAvatarAsset)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  widget.storeName,
                                  softWrap: true,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                ),
                              ),
                               Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const Icon(Icons.remove_red_eye, color: Colors.white70, size: 16),
                        const SizedBox(width: 4),
                        Text('${widget.viewers}', style: const TextStyle(color: Colors.white70)),
                      ]),
                    ),
                     const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: IconButton(
                        onPressed: _enterSystemPip,
                        icon: FittedBox(
                          fit: BoxFit.none,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children:  [
                              Icon(Icons.picture_in_picture_alt, color: Colors.white70, size: 20),
                              Transform.translate(
                                offset: Offset(0, -6), // move up
                                child: Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )

                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                                Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.timer, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          TweenAnimationBuilder<Duration>(
                            duration: const Duration(days: 1),
                            tween: Tween(begin: Duration.zero, end: const Duration(days: 1)),
                            builder: (_, __, ___) => Text(_elapsed, style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: Colors.yellow.shade700, borderRadius: BorderRadius.circular(16)),
                                child: const Text('Follow', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                )),
              ], 
            )),
          ),
         // vertical right overlay
          Positioned(
            right: 8,
            bottom: 160,
            child: _overlayChild(Column(
              children: [
                _roundIcon(_muted ? Icons.volume_off : Icons.volume_up, _toggleMute),
                const SizedBox(height: 12),
                _roundIcon(Icons.share, () {}),
                const SizedBox(height: 12),
                _roundIcon(Icons.shopping_bag_outlined, () {}),
                   const SizedBox(height: 12),
                _roundIcon(Icons.storefront, _openShopSheet),
              ],
            )),
          ),

          // Static live chat overlay (mock messages)
          Positioned(
            left: 12,
            right: 160, // leave room for right action rail
            bottom: bottom + 160, // sit above product strip
            child: _overlayChild(SizedBox(
              height: 200,
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.only(right: 8),
                itemCount: _mockMessages.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (context, i) {
                  final m = _mockMessages[i];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.white,
                        child: Text(m.initials, style: const TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(text: '${m.user}: ', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                                TextSpan(text: m.text, style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )),
          ),

          // Say something... input (static, non-interactive placeholder)
          Positioned(
            left: 12,
            right: 12,
            bottom: bottom + 110,
            child: _overlayChild(Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white24, width: 1),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: const Text(
                'Say something...',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            )),
          ),
          // Bottom product strip
          Positioned(
            left: 12,
            right: hasMultiple ? -32 : 12,
            bottom: bottom + 10,
            child: _overlayChild(SizedBox(
              height: 96,
              child: Builder(builder: (context) {
                // Build display order:
                // - If a requested product is active (front of base), keep it first, then pinned, then others
                // - Otherwise, show all pinned first, then others
                final base = List<Deal>.from(_displayProducts);
                late final List<Deal> ordered;
                if (base.isEmpty) {
                  ordered = const [];
                } else if (_requestedNumber != null) {
                  final lead = base.first; // requested item moved to front elsewhere
                  final pinned = base.where((d) => _pinned.contains(d.id) && d.id != lead.id).toList();
                  final rest = base.where((d) => !_pinned.contains(d.id) && d.id != lead.id).toList();
                  ordered = [lead, ...pinned, ...rest];
                } else {
                  final pinnedFirst = base.where((d) => _pinned.contains(d.id)).toList();
                  final rest = base.where((d) => !_pinned.contains(d.id)).toList();
                  ordered = [...pinnedFirst, ...rest];
                }
                final hasMultiple = ordered.length > 1;
                final screenW = MediaQuery.of(context).size.width;
                final available = screenW - 24;
                const peek = 36.0;
                const separator = 12.0;
                final firstWidth = hasMultiple ? (available - (peek + separator)).clamp(260.0, 340.0) : 340.0;

                return ListView.separated(
                  controller: _bottomScroll,
                  scrollDirection: Axis.horizontal,
                  physics: _scrollLocked ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
                  itemCount: ordered.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final item = ordered[i];
                    final originalNumber = widget.products.indexWhere((p) => p.id == item.id) + 1;
                    final isPinned = _pinned.contains(item.id);
                    final card = _DealProductCard(deal: item, width: i == 0 ? firstWidth.toDouble() : 340.0);
                    return GestureDetector(
                      onLongPress: () => _togglePin(item.id),
                      child: Stack(
                        children: [
                          card,
                          // top-right number badge and name chip behind it
              Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                child: Text('$originalNumber', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ),
                         if (isPinned)
                            const Positioned(
                              top: 0,
                              left: 78,
                              child: Text('📌', style: TextStyle(fontSize: 16)),
                            ),
                          if (i == 0 && _requestedNumber != null)
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12)),
                                child: Text('Requested #${_requestedNumber}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              }),
    )),
  ),
        ],
    ),
    ),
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

  // Wrap overlays to toggle visibility and interaction
  Widget _overlayChild(Widget child) {
    return AnimatedOpacity(
      opacity: _uiHidden ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: IgnorePointer(ignoring: _uiHidden, child: child),
    );
  }

  void _togglePin(String id) {
    setState(() {
      if (_pinned.contains(id)) {
        _pinned.remove(id);
      } else {
        _pinned.add(id);
      }
    });
  }
}


// ===== Static chat data =====
class _ChatMessage {
  final String user;
  final String text;
  const _ChatMessage(this.user, this.text);
  String get initials {
    final p = user.trim().split(RegExp(r"\s+"));
    final a = p.isNotEmpty ? p.first[0] : '';
    final b = p.length > 1 ? p.last[0] : '';
    return (a + b).toUpperCase();
  }
}

const List<_ChatMessage> _mockMessages = [
  _ChatMessage('Aarav', 'This looks nice! Do you have size M?'),
  _ChatMessage('Priya', 'Color options?'),
  _ChatMessage('Rohit', 'What is the fabric quality?'),
  _ChatMessage('Isha', 'Can you show the back side please?'),
  _ChatMessage('Vikram', 'Price after discount?'),
  _ChatMessage('Sara', 'Add to bag button works smooth!'),
];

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

class _DealProductCard extends StatelessWidget {
  const _DealProductCard({required this.deal, this.width});
  final Deal deal;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? 340,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      
      ),
      padding: const EdgeInsets.only(left:4),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(deal.imageUrl, width: 80,height: 86, fit: BoxFit.cover),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 160),
                              child: Text(
                                  deal.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w600),
                                ),
                              
                            ),
                // Text(deal.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w500, color: Colors.grey[800])),
                const SizedBox(height: 4),
                PricePattern(priceText: deal.price, oldPriceText: deal.oldPrice, discountText: deal.discount),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to bag'))),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), textStyle: const TextStyle(fontSize: 14)),
                        child: const Text('Add to bag'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                      child: IconButton(icon: const Icon(Icons.message, color: Colors.white), onPressed: () {}),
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
