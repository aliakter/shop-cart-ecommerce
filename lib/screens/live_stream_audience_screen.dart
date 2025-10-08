import 'package:flutter/material.dart';
import 'package:shop_cart/utils/zego_config.dart';
import 'package:zego_express_engine/zego_express_engine.dart';

class LiveStreamAudienceScreen extends StatefulWidget {
  final String streamID;

  LiveStreamAudienceScreen({required this.streamID});

  @override
  _LiveStreamAudienceScreenState createState() => _LiveStreamAudienceScreenState();
}

class _LiveStreamAudienceScreenState extends State<LiveStreamAudienceScreen> {
  late ZegoExpressEngine _engine;
  bool _isEngineActive = false;
  bool _isPlaying = false;
  int _playViewID = -1;
  Widget? _playViewWidget;
  int _viewerCount = 42;
  List<String> _viewers = ['drews_solez', 'tycoconnections', 'culncooking', 'mitesh0403', 'johnvstorch'];

  @override
  void initState() {
    super.initState();
    _initializeEngine();
  }

  @override
  void dispose() {
    _stopPlaying();
    if (_isEngineActive) {
      ZegoExpressEngine.destroyEngine();
    }
    super.dispose();
  }

  Future<void> _initializeEngine() async {
    final profile = ZegoEngineProfile(
      ZegoConfig.instance.appID,
      ZegoConfig.instance.scenario,
      appSign: null,
      enablePlatformView: ZegoConfig.instance.enablePlatformView,
    );

    try {
      await ZegoExpressEngine.createEngineWithProfile(profile);
      _engine = ZegoExpressEngine.instance;
      setState(() => _isEngineActive = true);

      _setupEventHandlers();
      await _startPlaying();
    } catch (e) {
      _showAlert('Failed to initialize engine: $e');
    }
  }

  void _setupEventHandlers() {
    ZegoExpressEngine.onPlayerStateUpdate = (String streamID, ZegoPlayerState state, int errorCode, Map<String, dynamic> extendedData) {
      setState(() => _isPlaying = state == ZegoPlayerState.Playing);
      if (errorCode != 0) {
        _showAlert('Play error: $errorCode - ${extendedData['info'] ?? 'Unknown error'}');
      }
    };

    ZegoExpressEngine.onPlayerQualityUpdate = (String streamID, ZegoPlayStreamQuality quality) {
      debugPrint('Stream quality: ${quality.videoKBPS}kbps, FPS: ${quality.videoRecvBytes}');
    };
  }

  Future<void> _startPlaying() async {
    if (_isPlaying || !_isEngineActive || widget.streamID.isEmpty) return;

    try {
      await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _playViewID = viewID;
        final canvas = ZegoCanvas(
          viewID,
          viewMode: ZegoViewMode.AspectFill,
          backgroundColor: 0x000000,
        );
        ZegoExpressEngine.instance.startPlayingStream(widget.streamID, canvas: canvas);
      }).then((widget) {
        setState(() {
          _playViewWidget = widget;
          _isPlaying = true;
        });
      });
    } catch (e) {
      _showAlert('Failed to start playing: $e');
    }
  }

  Future<void> _stopPlaying() async {
    if (!_isPlaying) return;

    try {
      await ZegoExpressEngine.instance.stopPlayingStream(widget.streamID);
      if (_playViewWidget != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_playViewID);
      }
      setState(() {
        _playViewWidget = null;
        _isPlaying = false;
      });
    } catch (e) {
      _showAlert('Failed to stop playing: $e');
    }
  }

  void _showAlert(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_playViewWidget != null) Positioned.fill(child: _playViewWidget!) else Center(child: CircularProgressIndicator(color: Colors.white)),
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 16,
            child: Row(
              children: [
                CircleAvatar(radius: 20, backgroundImage: NetworkImage('https://randomuser.me/api/portraits/men/1.jpg')),
                SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('drews_solez', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.yellow, size: 16),
                        SizedBox(width: 4),
                        Text('4.8', style: TextStyle(color: Colors.white, fontSize: 14)),
                        SizedBox(width: 8),
                        Text('<1d Follow', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Icon(Icons.remove_red_eye, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(_viewerCount.toString(), style: TextStyle(color: Colors.white, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  height: 150,
                  child: ListView(
                    reverse: true,
                    children: [
                      Text('TWO tycoconnections: Yes sir!?!', style: TextStyle(color: Colors.white)),
                      Text('culncooking: Yuh', style: TextStyle(color: Colors.white)),
                      Text('culncooking: I can\'t bro I spent 1k this week maybe soon', style: TextStyle(color: Colors.white)),
                      Text('🌟 johnvstorch: won!', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: Colors.grey[800]!.withOpacity(0.7), borderRadius: BorderRadius.circular(20)),
                        child: Text('View Only', style: TextStyle(color: Colors.white)),
                      ),
                    ],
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