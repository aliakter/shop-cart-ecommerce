import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:shop_cart/screens/create%20_reel/post_reel_screen.dart';

class EditReelScreen extends StatefulWidget {
  final File videoFile;
  const EditReelScreen({super.key, required this.videoFile});

  @override
  State<EditReelScreen> createState() => _EditReelScreenState();
}

class _EditReelScreenState extends State<EditReelScreen> {
  late VideoPlayerController _controller;
  bool _isInit = false;
  int _selectedFilterIndex = 0; // 0: Normal, 1: Chrome, 2: Fade

  final _filters = const [
    _FilterDef('Normal', _FilterKind.normal),
    _FilterDef('Chrome', _FilterKind.chrome),
    _FilterDef('Fade', _FilterKind.fade),
  ];

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.videoFile)
      ..setLooping(true)
      ..initialize().then((_) async {
        await _controller.play();
        if (mounted) setState(() => _isInit = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _filteredVideo() {
    final filter = _filters[_selectedFilterIndex].kind;
    final child = FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: _controller.value.size.width,
        height: _controller.value.size.height,
        child: VideoPlayer(_controller),
      ),
    );

    switch (filter) {
      case _FilterKind.normal:
        return child;
      case _FilterKind.chrome:
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.393, 0.769, 0.189, 0, 0,
            0.349, 0.686, 0.168, 0, 0,
            0.272, 0.534, 0.131, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: child,
        );
      case _FilterKind.fade:
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            1, 0, 0, 0, 0,
            0, 1, 0, 0, 0,
            0, 0, 1, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: Opacity(opacity: 0.85, child: child),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text('Edit'),
        actions: [
          TextButton(
            onPressed: () async {
              // Go to Post screen with the same file for now (filters are preview only)
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PostReelScreen(videoFile: widget.videoFile),
                ),
              );
            },
            child: const Text('Next'),
          )
        ],
      ),
      body: !_isInit
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: _controller.value.aspectRatio,
                      child: _filteredVideo(),
                    ),
                  ),
                ),
                Container(
                  height: 130,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (context, i) {
                      final def = _filters[i];
                      final selected = i == _selectedFilterIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedFilterIndex = i),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selected ? Colors.blue : Colors.black12,
                                  width: selected ? 2 : 1,
                                ),
                                image: DecorationImage(
                                  image: FileImage(widget.videoFile),
                                  fit: BoxFit.cover,
                                  colorFilter: def.kind == _FilterKind.chrome
                                      ? const ColorFilter.matrix(<double>[
                                          0.393, 0.769, 0.189, 0, 0,
                                          0.349, 0.686, 0.168, 0, 0,
                                          0.272, 0.534, 0.131, 0, 0,
                                          0, 0, 0, 1, 0,
                                        ])
                                      : def.kind == _FilterKind.fade
                                          ? const ColorFilter.mode(Colors.white70, BlendMode.srcATop)
                                          : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(def.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemCount: _filters.length,
                  ),
                ),
              ],
            ),
    );
  }
}

enum _FilterKind { normal, chrome, fade }

class _FilterDef {
  final String name;
  final _FilterKind kind;
  const _FilterDef(this.name, this.kind);
}
