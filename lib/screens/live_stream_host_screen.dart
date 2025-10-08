import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shop_cart/utils/zego_config.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class LiveStreamHostScreen extends StatefulWidget {
  const LiveStreamHostScreen({super.key});

  @override
  LiveStreamHostScreenState createState() => LiveStreamHostScreenState();
}

class LiveStreamHostScreenState extends State<LiveStreamHostScreen> {
  late ZegoExpressEngine _engine;
  bool _isEngineActive = false;
  bool _isPreviewing = false;
  bool _isPublishing = false;
  bool _isCameraOn = true;
  bool _isMicrophoneOn = true;
  
  ZegoVideoConfigPreset _videoConfigPreset = ZegoVideoConfigPreset.Preset720P;
  ZegoViewMode _viewMode = ZegoViewMode.AspectFill;
  ZegoVideoMirrorMode _previewMirrorMode = ZegoVideoMirrorMode.OnlyPreviewMirror;
  ZegoVideoMirrorMode _publishMirrorMode = ZegoVideoMirrorMode.NoMirror;
  DeviceOrientation _appOrientation = DeviceOrientation.portraitUp;

  int _previewViewID = -1;
  Widget? _previewViewWidget;
  String _roomID = 'LiveRoom_${DateTime.now().millisecondsSinceEpoch}';
  String _userID = 'User_${DateTime.now().millisecondsSinceEpoch}';
  // Use a fixed debug stream ID so Audience can join from the Home card across devices
  String _streamID = 'live_shop_001';

  bool _showViewerList = false;
  int _viewerCount = 42;
  List<String> _viewers = ['drews_solez', 'tycoconnections', 'culncooking', 'mitesh0403', 'johnvstorch'];

  @override
  void initState() {
    super.initState();
    _initializeEngine();
  }

  @override
  void dispose() {
    _stopPublishing();
    _stopPreview();
    if (_isEngineActive) {
      ZegoExpressEngine.destroyEngine();
    }
    super.dispose();
  }

  Future<void> _initializeEngine() async {
    print('Initializing engine with AppID: ${ZegoConfig.instance.appID}, AppSign: ${ZegoConfig.instance.appSign}');
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (!cameraStatus.isGranted || !micStatus.isGranted) {
      _showAlert('Camera and microphone permissions are required');
      return;
    }

    final profile = ZegoEngineProfile(
      ZegoConfig.instance.appID,
      ZegoConfig.instance.scenario,
      appSign: kIsWeb ? null : ZegoConfig.instance.appSign,
      enablePlatformView: ZegoConfig.instance.enablePlatformView,
    );

    try {
      print('Creating engine with profile: $profile');
      await ZegoExpressEngine.createEngineWithProfile(profile);
      _engine = ZegoExpressEngine.instance;
      print('Engine created successfully');
      setState(() => _isEngineActive = true);

      _setupEventHandlers();
      await _loginRoom();
      await _startPreview();
    } catch (e) {
      print('Engine initialization error: $e');
      _showAlert('Failed to initialize engine: $e');
    }
  }

  void _setupEventHandlers() {
    ZegoExpressEngine.onRoomStateUpdate = (String roomID, ZegoRoomState state, int errorCode, Map<String, dynamic> extendedData) {
      print('Room state: $state, error: $errorCode, data: $extendedData');
      if (state == ZegoRoomState.Disconnected) {
        setState(() => _isPublishing = false);
      }
    };

    ZegoExpressEngine.onPublisherStateUpdate = (String streamID, ZegoPublisherState state, int errorCode, Map<String, dynamic> extendedData) {
      print('Publisher state: $state, error: $errorCode, streamID: $streamID, data: $extendedData');
      setState(() => _isPublishing = state == ZegoPublisherState.Publishing);
      if (errorCode != 0) {
        _showAlert('Publish error: $errorCode - ${extendedData['info'] ?? 'Unknown error'}');
      }
    };

    ZegoExpressEngine.onPublisherQualityUpdate = (String streamID, ZegoPublishStreamQuality quality) {
      debugPrint('Stream quality: ${quality.videoKBPS}kbps, FPS: ${quality.videoCaptureFPS}');
    };
  }

  void _setVideoConfig(ZegoVideoConfigPreset preset) {
    final config = ZegoVideoConfig.preset(preset);
    _engine.setVideoConfig(config);
  }

  Future<void> _loginRoom() async {
    final user = ZegoUser(_userID, 'Vendor$_userID');
    try {
      print('Logging into room: $_roomID with user: $user');
      if (kIsWeb) {
        final config = ZegoRoomConfig.defaultConfig();
        config.token = ZegoConfig.instance.token;
        await _engine.loginRoom(_roomID, user, config: config);
      } else {
        await _engine.loginRoom(_roomID, user);
      }
      print('Logged into room successfully');
    } catch (e) {
      print('Login room error: $e');
      _showAlert('Failed to login to room: $e');
    }
  }

  Future<void> _startPreview() async {
    if (_isPreviewing || !_isEngineActive) return;

    try {
      print('Starting preview with mirror mode: $_previewMirrorMode');
      await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _previewViewID = viewID;
        final canvas = ZegoCanvas(
          viewID,
          viewMode: _viewMode,
          backgroundColor: 0x000000,
        );
        ZegoExpressEngine.instance.startPreview(canvas: canvas);
      }).then((widget) {
        setState(() {
          _previewViewWidget = widget;
          _isPreviewing = true;
        });
      });
    } catch (e) {
      print('Preview error: $e');
      _showAlert('Failed to start preview: $e');
    }
  }

  Future<void> _stopPreview() async {
    if (!_isPreviewing) return;

    try {
      print('Stopping preview');
      await ZegoExpressEngine.instance.stopPreview();
      if (_previewViewWidget != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_previewViewID);
      }
      setState(() {
        _previewViewWidget = null;
        _isPreviewing = false;
      });
    } catch (e) {
      print('Stop preview error: $e');
      _showAlert('Failed to stop preview: $e');
    }
  }

  Future<void> _startPublishing() async {
    if (_isPublishing || !_isPreviewing || _streamID.isEmpty) return;

    try {
      print('Starting publishing with streamID: $_streamID, mirror mode: $_publishMirrorMode');
      await _engine.setVideoMirrorMode(_publishMirrorMode);
      await _engine.setAppOrientation(_appOrientation);
      await _engine.startPublishingStream(_streamID);
      setState(() => _isPublishing = true);
    } catch (e) {
      print('Publishing error: $e');
      _showAlert('Failed to start publishing: $e');
    }
  }

  Future<void> _stopPublishing() async {
    if (!_isPublishing) return;

    try {
      print('Stopping publishing');
      await _engine.stopPublishingStream();
      await _stopPreview();
      await _engine.logoutRoom(_roomID);
      setState(() => _isPublishing = false);
    } catch (e) {
      print('Stop publishing error: $e');
      _showAlert('Failed to stop publishing: $e');
    }
  }

  Future<void> _toggleCamera() async {
    if (!_isEngineActive) return;
    try {
      _isCameraOn = !_isCameraOn;
      await _engine.enableCamera(_isCameraOn);
      setState(() {});
    } catch (e) {
      _showAlert('Failed to toggle camera: $e');
    }
  }

  Future<void> _toggleMicrophone() async {
    if (!_isEngineActive) return;
    try {
      _isMicrophoneOn = !_isMicrophoneOn;
      await _engine.muteMicrophone(!_isMicrophoneOn);
      setState(() {});
    } catch (e) {
      _showAlert('Failed to toggle microphone: $e');
    }
  }

  Widget _buildVideoSettingsPanel() {
    return AlertDialog(
      title: Text('Video Configuration'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Resolution Preset:', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<ZegoVideoConfigPreset>(
              value: _videoConfigPreset,
              items: ZegoVideoConfigPreset.values.map((preset) {
                String resolution;
                switch (preset) {
                  case ZegoVideoConfigPreset.Preset180P: resolution = '180P (320x180)'; break;
                  case ZegoVideoConfigPreset.Preset270P: resolution = '270P (480x270)'; break;
                  case ZegoVideoConfigPreset.Preset360P: resolution = '360P (640x360)'; break;
                  case ZegoVideoConfigPreset.Preset540P: resolution = '540P (960x540)'; break;
                  case ZegoVideoConfigPreset.Preset720P: resolution = '720P (1280x720)'; break;
                  case ZegoVideoConfigPreset.Preset1080P: resolution = '1080P (1920x1080)'; break;
                }
                return DropdownMenuItem(value: preset, child: Text(resolution));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _videoConfigPreset = value);
                  _setVideoConfig(value);
                }
              },
            ),
            
            SizedBox(height: 20),
            
            Text('View Mode:', style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<ZegoViewMode>(
              value: _viewMode,
              items: [
                DropdownMenuItem(value: ZegoViewMode.AspectFit, child: Text('Aspect Fit (may have black edges)')),
                DropdownMenuItem(value: ZegoViewMode.AspectFill, child: Text('Aspect Fill (may be cropped)')),
                DropdownMenuItem(value: ZegoViewMode.ScaleToFill, child: Text('Scale to Fill (may be stretched)')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _viewMode = value);
                  if (_isPreviewing) {
                    _stopPreview().then((_) => _startPreview());
                  }
                }
              },
            ),
            
            SizedBox(height: 20),
            
            _buildMirrorModeDropdown('Preview Mirror Mode', _previewMirrorMode, (mode) => setState(() => _previewMirrorMode = mode)),
            SizedBox(height: 16),
            _buildMirrorModeDropdown('Publish Mirror Mode', _publishMirrorMode, (mode) => setState(() => _publishMirrorMode = mode)),
            
            SizedBox(height: 20),
            
            Text('Orientation:', style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() => _appOrientation = DeviceOrientation.portraitUp);
                    if (_isPublishing) {
                      _engine.setAppOrientation(DeviceOrientation.portraitUp);
                    }
                  },
                  child: Text('Portrait'),
                  style: ElevatedButton.styleFrom(backgroundColor: _appOrientation == DeviceOrientation.portraitUp ? Colors.blue : Colors.grey),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _appOrientation = DeviceOrientation.landscapeLeft);
                    if (_isPublishing) {
                      _engine.setAppOrientation(DeviceOrientation.landscapeLeft);
                    }
                  },
                  child: Text('Landscape Left'),
                  style: ElevatedButton.styleFrom(backgroundColor: _appOrientation == DeviceOrientation.landscapeLeft ? Colors.blue : Colors.grey),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _appOrientation = DeviceOrientation.landscapeRight);
                    if (_isPublishing) {
                      _engine.setAppOrientation(DeviceOrientation.landscapeRight);
                    }
                  },
                  child: Text('Landscape Right'),
                  style: ElevatedButton.styleFrom(backgroundColor: _appOrientation == DeviceOrientation.landscapeRight ? Colors.blue : Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Close')),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            if (_isPreviewing) {
              _stopPreview().then((_) => _startPreview());
            }
            if (_isPublishing) {
              _stopPublishing().then((_) => _startPublishing());
            }
          },
          child: Text('Apply'),
        ),
      ],
    );
  }

  Widget _buildMirrorModeDropdown(String title, ZegoVideoMirrorMode currentMode, ValueChanged<ZegoVideoMirrorMode> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        DropdownButton<ZegoVideoMirrorMode>(
          value: currentMode,
          isExpanded: true,
          items: ZegoVideoMirrorMode.values.map((mode) => DropdownMenuItem(value: mode, child: Text(_getMirrorModeName(mode)))).toList(),
          onChanged: (mode) => mode != null ? onChanged(mode) : null,
        ),
      ],
    );
  }

  String _getMirrorModeName(ZegoVideoMirrorMode mode) {
    switch (mode) {
      case ZegoVideoMirrorMode.OnlyPreviewMirror: return 'Preview Only';
      case ZegoVideoMirrorMode.BothMirror: return 'Both Preview and Publish';
      case ZegoVideoMirrorMode.NoMirror: return 'No Mirror';
      case ZegoVideoMirrorMode.OnlyPublishMirror: return 'Publish Only';
    }
  }

  Widget _buildMessageItem(String prefix, String username, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          children: [
            if (prefix.isNotEmpty) TextSpan(text: '$prefix ', style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)),
            TextSpan(text: '$username: ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            TextSpan(text: message, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, {bool isLive = false, VoidCallback? onPressed}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: Icon(icon, color: isLive ? Colors.red : Colors.white, size: 28), onPressed: onPressed),
        Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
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
          if (_previewViewWidget != null) Positioned.fill(child: _previewViewWidget!) else Center(child: CircularProgressIndicator(color: Colors.white)),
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
                      _buildMessageItem('TWO', 'tycoconnections', 'Yes sir!?!'),
                      _buildMessageItem('', 'culncooking', 'Yuh'),
                      _buildMessageItem('', 'culncooking', 'I can\'t bro I spent 1k this week maybe soon'),
                      _buildMessageItem('🌟', 'johnvstorch', 'won!'),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(color: Colors.grey[800]!.withOpacity(0.7), borderRadius: BorderRadius.circular(20)),
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(child: TextField(style: TextStyle(color: Colors.white), decoration: InputDecoration(border: InputBorder.none, hintText: 'Say something...', hintStyle: TextStyle(color: Colors.grey)))),
                      IconButton(icon: Icon(Icons.send, color: Colors.white), onPressed: () {}),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(Icons.settings, 'Settings', onPressed: () => showDialog(context: context, builder: (context) => _buildVideoSettingsPanel())),
                      _buildActionButton(_isCameraOn ? Icons.videocam : Icons.videocam_off, _isCameraOn ? 'Cam On' : 'Cam Off', onPressed: _toggleCamera),
                      _buildActionButton(_isMicrophoneOn ? Icons.mic : Icons.mic_off, _isMicrophoneOn ? 'Mic On' : 'Mic Off', onPressed: _toggleMicrophone),
                      _buildActionButton(Icons.people, 'Viewers', onPressed: () => setState(() => _showViewerList = !_showViewerList)),
                      _buildActionButton(_isPublishing ? Icons.stop : Icons.live_tv, _isPublishing ? 'End' : 'Go Live', isLive: _isPublishing, onPressed: _isPublishing ? _stopPublishing : _startPublishing),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_showViewerList)
            Positioned(
              right: 16,
              bottom: 200,
              child: Container(
                width: 150,
                height: 200,
                decoration: BoxDecoration(color: Colors.grey[900]!.withOpacity(0.8), borderRadius: BorderRadius.circular(12)),
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Viewers ($_viewerCount)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    Divider(color: Colors.grey),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _viewers.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(_viewers[index], style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}