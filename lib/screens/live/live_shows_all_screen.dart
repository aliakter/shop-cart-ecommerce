import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:shop_cart/screens/live/audience_live_screen.dart';
import 'package:shop_cart/screens/live/audience_replay_screen.dart';
import 'package:shop_cart/screens/live/audience_upcoming_screen.dart';

class LiveShowsAllScreen extends StatefulWidget {
  final List<dynamic> streams;
  final List<dynamic> categories;
  final List<dynamic> replays;
  final List<dynamic> upcoming;
  final String? initialCategory;
  // Optionally choose which sub-tab to show by default: 'Live' | 'Upcoming' | 'Replay'
  final String? initialSubTab;
  const LiveShowsAllScreen({
    super.key,
    required this.streams,
    required this.categories,
    this.replays = const [],
    this.upcoming = const [],
    this.initialCategory,
    this.initialSubTab,
  });

  @override
  State<LiveShowsAllScreen> createState() => _LiveShowsAllScreenState();
}

class _LiveShowsAllScreenState extends State<LiveShowsAllScreen> {
  String _selected = 'All';
  String _subTab = 'Live'; // 'Live' | 'Upcoming' | 'Replay'
  final GlobalKey _chipsListKey = GlobalKey();
  final Map<String, GlobalKey> _chipKeys = {};
  final GlobalKey _subTabsKey = GlobalKey();
  double _subTabsLeft = 12;

  List<dynamic> get _filteredStreams {
    // If stream objects have a category, filter by it; otherwise return all.
    if (_selected == 'All') return widget.streams;
    return widget.streams.where((s) {
      try {
        final cat = (s.category?.toString() ?? '').toLowerCase();
        return cat.contains(_selected.toLowerCase());
      } catch (_) {
        return true; // no category info -> keep
      }
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    // Preselect category if provided
    if (widget.initialCategory != null && widget.initialCategory!.isNotEmpty) {
      _selected = widget.initialCategory!;
      _subTab = 'Live';
    }
    // Override with initialSubTab when provided and valid
    const validTabs = ['Live', 'Upcoming', 'Replay'];
    if (widget.initialSubTab != null && validTabs.contains(widget.initialSubTab)) {
      _subTab = widget.initialSubTab!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateSubTabsOffset());
  }

  void _updateSubTabsOffset() {
    if (!mounted || _selected == 'All') return;
    final chipKey = _chipKeys[_selected];
    final chipBox = chipKey?.currentContext?.findRenderObject() as RenderBox?;
    final listBox = _chipsListKey.currentContext?.findRenderObject() as RenderBox?;
    final stBox = _subTabsKey.currentContext?.findRenderObject() as RenderBox?;
    if (chipBox == null || listBox == null) return;
    final listLeft = listBox.localToGlobal(Offset.zero).dx;
    final centerX = chipBox.localToGlobal(Offset.zero).dx + chipBox.size.width / 2;
    final stWidth = stBox?.size.width ?? 180.0;
    final maxLeft = listBox.size.width - stWidth - 12;
    final desiredLeft = centerX - stWidth / 2 - listLeft;
    setState(() {
      _subTabsLeft = desiredLeft.clamp(12.0, math.max(12.0, maxLeft));
    });
  }

  @override
  Widget build(BuildContext context) {
    final chips = <String>['All', ...widget.categories.map((c) {
      try {
        return c.name?.toString() ?? c.toString();
      } catch (_) {
        return c.toString();
      }
    })];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'All Live Shows',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 48), // to balance the back button
                ],
              ),
            ),

            // Category chips
            SizedBox(
              height: 45,
              child: ListView.separated(
                key: _chipsListKey,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, i) {
                  final label = chips[i];
                  final selected = label == _selected;
                  _chipKeys.putIfAbsent(label, () => GlobalKey());
                  return Container(
                    key: _chipKeys[label],
                    child: ChoiceChip(
                    selected: selected,
                    label: Text(label),
                    labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
                    shape: StadiumBorder(side: BorderSide(color: Colors.black12)),
                    selectedColor: Colors.black,
                    backgroundColor: Colors.white,
                    showCheckmark: false, // remove tick icon as requested
                    onSelected: (_) {
                      setState(() {
                        _selected = label;
                        if (label == 'All') _subTab = 'Live';
                      });
                      WidgetsBinding.instance.addPostFrameCallback((_) => _updateSubTabsOffset());
                    },
                  ),
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: chips.length,
              ),
            ),

            // Sub-tabs (only when a specific category is selected)
            if (_selected != 'All')
              SizedBox(
                height: 55,
                child: Stack(
                  children: [
                    Positioned(
                      left: _subTabsLeft,
                      top: 6,
                      child: Container(
                        key: _subTabsKey,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            _SubTabChip(
                              label: 'Live',
                              selected: _subTab == 'Live',
                              onSelected: () {
                                setState(() => _subTab = 'Live');
                                WidgetsBinding.instance.addPostFrameCallback((_) => _updateSubTabsOffset());
                              },
                            ),
                            _SubTabChip(
                              label: 'Upcoming',
                              selected: _subTab == 'Upcoming',
                              onSelected: () {
                                setState(() => _subTab = 'Upcoming');
                                WidgetsBinding.instance.addPostFrameCallback((_) => _updateSubTabsOffset());
                              },
                            ),
                            _SubTabChip(
                              label: 'Replay',
                              selected: _subTab == 'Replay',
                              onSelected: () {
                                setState(() => _subTab = 'Replay');
                                WidgetsBinding.instance.addPostFrameCallback((_) => _updateSubTabsOffset());
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 8),

            // Grid of live shows
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: _currentItems.length,
                itemBuilder: (context, i) {
                  if (_subTab == 'Live') {
                    final s = _currentItems[i];
                    final title = _safeString(() => s.title) ?? 'My Stream description';
                    final viewers = _safeInt(() => s.viewers) ?? 0;
                    final image = _safeString(() => s.imageUrl);
                    final streamID = _safeString(() => s.streamID);
                    final avatar = _storeAvatarFrom(s);
                    return _LiveCard(
                      title: title,
                      viewers: viewers,
                      imageUrl: image,
                      storeAvatar: avatar,
                      showCenterPlay: false,
                      topLeftLabel: '21 MAR, 08:58 PM',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AudienceLiveScreen(
                              streamID: streamID,
                              storeName: title,
                              viewers: viewers,
                              products: const [],
                            ),
                          ),
                        );
                      },
                    );
                  } else if (_subTab == 'Upcoming') {
                    final s = _currentItems[i];
                    final title = _safeString(() => s.title) ?? 'Upcoming';
                    final image = _safeString(() => s.imageUrl);
                    final sched = _safeString(() => s.scheduledTime) ?? 'Scheduled';
                    return _LiveCard(
                      title: title,
                      viewers: 0,
                      imageUrl: image,
                      storeAvatar: null,
                      showCenterPlay: false,
                      bottomLeftLabel: sched,
                      onTap: () {
                        if (image != null && image.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AudienceUpcomingScreen(
                                title: title,
                                imageUrl: image,
                                storeName: title,
                                scheduledLabel: sched,
                              ),
                            ),
                          );
                        }
                      },
                    );
                  } else {
                    final s = _currentItems[i];
                    final title = _safeString(() => s.title) ?? 'Replay';
                    final image = _safeString(() => s.imageUrl);
                    return _LiveCard(
                      title: title,
                      viewers: 0,
                      imageUrl: image,
                      storeAvatar: null,
                      showCenterPlay: true,
                      topLeftLabel: 'Replay',
                      onTap: () {
                        if (image != null && image.isNotEmpty) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AudienceReplayScreen(
                                title: title,
                                imageUrl: image,
                                storeName: title,
                                products: const [],
                              ),
                            ),
                          );
                        }
                      },
                    );
                  }
                },
              ),
            ),
         
          ],
        ),
      ),
    );
  }

  // Items for current sub-tab
  List<dynamic> get _currentItems {
    if (_subTab == 'Live') return _filteredStreams;
    if (_subTab == 'Upcoming') return widget.upcoming;
    return widget.replays; // Replay
  }

  String? _safeString(String? Function() pick) {
    try { return pick()?.toString(); } catch (_) { return null; }
  }

  int? _safeInt(int? Function() pick) {
    try { return pick(); } catch (_) { return null; }
  }
}

class _LiveCard extends StatelessWidget {
  final String title;
  final int viewers;
  final String? imageUrl;
  final String? storeAvatar;
  final bool showCenterPlay;
  final String? topLeftLabel;
  final String? bottomLeftLabel; // e.g., scheduled time for Upcoming
  final VoidCallback onTap;
  const _LiveCard({
    required this.title,
    required this.viewers,
    required this.imageUrl,
    required this.onTap,
    this.storeAvatar,
    this.showCenterPlay = false,
    this.topLeftLabel,
    this.bottomLeftLabel,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
             
          Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundImage: AssetImage(
                  _normalizedAsset(storeAvatar ?? 'assets/images/cloth_logo.webp'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
      const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Background placeholder or image
                Container(height: 180, color: const Color(0xFFBDBDBD)),

                if (imageUrl != null && imageUrl!.isNotEmpty)
                  Positioned.fill(
                    child: Image.asset(
                      imageUrl!.startsWith('assets/') ? imageUrl! : 'assets/' + imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFBDBDBD),
                        alignment: Alignment.center,
                        child: const Icon(Icons.image_not_supported, color: Colors.white70),
                      ),
                    ),
                  ),

                // Top-left date/time (if any)
                if (topLeftLabel != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Text(
                      topLeftLabel!,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),

                // Center play icon for replay
                if (showCenterPlay)
                  const Positioned.fill(
                    child: Center(
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.play_arrow, color: Colors.black),
                      ),
                    ),
                  ),

                // Bottom-left time tag (for Upcoming)
                if (bottomLeftLabel != null)
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.schedule, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Text(
                            bottomLeftLabel!,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
         ],
      ),
    );
  }
}

// Small sub-tab chip widget
class _SubTabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  const _SubTabChip({required this.label, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: Colors.black,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
      shape: const StadiumBorder(side: BorderSide(color: Colors.black12)),
      onSelected: (_) => onSelected(),
    );
  }
}

// Helpers
String _normalizedAsset(String path) {
  return path.startsWith('assets/') ? path : 'assets/' + path;
}

String? _storeAvatarFrom(dynamic s) {
  try {
    // Try several common field names safely
    final avatar = s.storeProfile ?? s.storeImage ?? s.storeLogo ?? s.logo ?? s.avatar;
    if (avatar is String && avatar.isNotEmpty) return _normalizedAsset(avatar);
  } catch (_) {}
  return 'assets/images/cloth_logo.webp';
}
