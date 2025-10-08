import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camera/camera.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
// import 'package:shop_cart/screens/post_reel_screen.dart';
import 'package:shop_cart/screens/create%20_reel/edit_reel_screen.dart';

// Simulated song data
class Song {
  final String title;
  final String artist;
  final String duration;
  final String url; // use actual mp3 URLs for real sound picker
  final String imageUrl;
  Song(this.title, this.artist, this.duration, this.url, this.imageUrl);
}

class CreateReelScreen extends StatefulWidget {
  const CreateReelScreen({Key? key}) : super(key: key);

  @override
  State<CreateReelScreen> createState() => _CreateReelScreenState();
}

class _CreateReelScreenState extends State<CreateReelScreen> with WidgetsBindingObserver {
  File? _pickedVideo;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isRecording = false;
  bool _flashOn = false;
  double _speed = 1.0;
  int _timerSeconds = 0;
  String? _selectedSound;
  int _selectedMode = 2; // 0: Albums, 2: 15s, 3: 60s
  int _cameraIndex = 0;
  int? _countdownDisplay;
  int _autoStopToken = 0;
  bool _isMediaPickerActive = false;
  bool _isCameraInitializing = false;
  bool _isSwitchingCamera = false;
  bool _isStartingRecording = false;
  bool _isStoppingRecording = false;

  List<double> speeds = [0.1, 0.5, 1.0, 2.0, 3.0];

  // Replace with your actual audio URLs and images
  List<Song> hotSongs = [
    Song('Nokia', 'Nokia', '0:12',
      'https://www2.cs.uic.edu/~i101/SoundFiles/StarWars60.wav', // Example audio
      'https://randomuser.me/api/portraits/men/1.jpg'),
    Song('Sample Song', 'Artist', '0:20',
      'https://www2.cs.uic.edu/~i101/SoundFiles/PinkPanther30.wav',
      'https://randomuser.me/api/portraits/women/2.jpg'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (_isCameraInitializing) return;
    _isCameraInitializing = true;
    try {
      await Permission.camera.request();
      await Permission.microphone.request();
      _cameras ??= await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        // Dispose any existing controller first to avoid stale state
        await _cameraController?.dispose();
        _cameraController = CameraController(
          _cameras![_cameraIndex],
          ResolutionPreset.high,
          enableAudio: true,
        );
        await _cameraController!.initialize();
        // Ensure flash is off by default
        try { await _cameraController!.setFlashMode(FlashMode.off); } catch (_) {}
        if (mounted) setState(() {});
      }
    } finally {
      _isCameraInitializing = false;
    }
  }

  Future<void> _switchCamera() async {
    if (_isSwitchingCamera) return;
    if (_cameras == null || _cameras!.length <= 1) return;
    _isSwitchingCamera = true;
    try {
      // Stop any active recording before switching
      if (_cameraController != null) {
        try {
          if (_cameraController!.value.isRecordingVideo) {
            await _cameraController!.stopVideoRecording();
          }
        } catch (_) {}
      }
      _autoStopToken++; // invalidate pending auto-stop
      _isRecording = false;

      final newIndex = 1 - _cameraIndex;
      await _cameraController?.dispose();
      final newController = CameraController(
        _cameras![newIndex],
        ResolutionPreset.high,
        enableAudio: true,
      );
      await newController.initialize();
      try { await newController.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off); } catch (_) {
        _flashOn = false;
      }
      if (!mounted) return;
      setState(() {
        _cameraController = newController;
        _cameraIndex = newIndex;
      });
    } finally {
      _isSwitchingCamera = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Best effort: stop recording before disposal to avoid plugin lingering state
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      () async {
        try {
          if (controller.value.isRecordingVideo) {
            await controller.stopVideoRecording();
          }
        } catch (_) {}
        await controller.dispose();
      }();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null) return;
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      // Release resources when not in foreground
      () async {
        try {
          if (_cameraController!.value.isRecordingVideo) {
            await _cameraController!.stopVideoRecording();
          }
        } catch (_) {}
        try { await _cameraController!.dispose(); } catch (_) {}
        if (mounted) {
          setState(() {
            _cameraController = null;
            _isRecording = false;
            _autoStopToken++;
          });
        }
      }();
    } else if (state == AppLifecycleState.resumed) {
      // Re-initialize when returning to foreground
      _initCamera();
    }
  }

  Future<void> _pickVideo() async {
    if (_isMediaPickerActive) return;
    setState(() => _isMediaPickerActive = true);
    try {
      final pickedFile = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _pickedVideo = File(pickedFile.path);
        });
        if (!mounted) return;
        // Release camera while navigating to post screen to prevent plugin from keeping stale state
        try { await _cameraController?.dispose(); } catch (_) {}
        _cameraController = null;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EditReelScreen(videoFile: _pickedVideo!)),
        ).then((_) async {
          if (!mounted) return;
          setState(() { _pickedVideo = null; });
          await _initCamera();
        });
      }
    } on PlatformException catch (e) {
      if (e.code != 'already_active') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open gallery: ${e.code}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isMediaPickerActive = false);
    }
  }

  // ...existing code...

  // ...existing code...

  void _toggleFlash() async {
    if (_cameraController != null) {
      try {
        _flashOn = !_flashOn;
        await _cameraController!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Flash not supported on this camera')),
        );
        _flashOn = false;
      }
      setState(() {});
    }
  }

  void _startRecording() async {
    if (_cameraController == null) return;
    if (_isStartingRecording || _isStoppingRecording || _isSwitchingCamera) return;
    // If plugin still thinks it's recording, sync state and bail
    if (_cameraController!.value.isRecordingVideo) {
      if (!mounted) return;
      setState(() => _isRecording = true);
      return;
    }
    if (_isRecording) return;
    // Show countdown if set
    if (_timerSeconds > 0) {
      for (int i = _timerSeconds; i > 0; i--) {
        if (!mounted) return;
        setState(() => _countdownDisplay = i);
        await Future.delayed(const Duration(seconds: 1));
      }
      if (!mounted) return;
      setState(() => _countdownDisplay = null);
    }
    _isStartingRecording = true;
    try {
      await _cameraController!.startVideoRecording();
      if (mounted) setState(() => _isRecording = true);
    } on CameraException catch (e) {
      // If already recording, just sync state
      if (e.description?.contains('already in progress') == true) {
        if (mounted) setState(() => _isRecording = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to start recording')),
        );
      }
      return;
    } finally {
      _isStartingRecording = false;
    }
    // Auto-stop for 15s/60s modes
    final maxSeconds = _selectedMode == 2
        ? 15
        : _selectedMode == 3
            ? 60
            : null;
    if (maxSeconds != null) {
      final token = ++_autoStopToken;
      Future.delayed(Duration(seconds: maxSeconds)).then((_) {
        if (!mounted) return;
        if (token == _autoStopToken && _isRecording) {
          _stopRecording();
        }
      });
    }
  }

  void _stopRecording() async {
    if (_cameraController == null) return;
    if (_isStoppingRecording) return;
    if (!_isRecording && !_cameraController!.value.isRecordingVideo) return;
    _isStoppingRecording = true;
    try {
      XFile? file;
      try {
        file = await _cameraController!.stopVideoRecording();
      } on CameraException catch (_) {
        // Swallow; plugin state might already be stopped
      }
      if (file != null) {
        setState(() {
          _pickedVideo = File(file!.path);
        });
      }
      _autoStopToken++; // invalidate pending auto-stop
      if (mounted) setState(() => _isRecording = false);
      if (!mounted || _pickedVideo == null) return;
      // Navigate to post screen, then re-init camera after returning
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EditReelScreen(videoFile: _pickedVideo!)),
      );
      if (!mounted) return;
      setState(() {
        _pickedVideo = null;
      });
      await _initCamera();
    } finally {
      _isStoppingRecording = false;
    }
  }

  void _onPrimaryButtonPressed() {
    _isRecording ? _stopRecording() : _startRecording();
  }

  void _showSoundPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) => _SoundPicker(
        hotSongs: hotSongs,
        selectedSound: _selectedSound,
        onSelect: (s) {
          setState(() {
            _selectedSound = s.title;
          });
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _setSpeed(double speed) {
    setState(() {
      _speed = speed;
    });
    // Actual speed change requires video editing (FFmpeg)
  }

  void _setTimer(int seconds) {
    setState(() {
      _timerSeconds = seconds;
    });
  }

  void _setMode(int mode) {
    setState(() {
      _selectedMode = mode;
    });
  }

  void _confirmReel() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reel saved!')));
  }

  // Albums picker simulation - use image_picker for now
  void _showGalleryPicker() async {
    await _pickVideo();
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview or picked video/image
          if (_pickedVideo != null)
            Center(child: Text('Video Selected', style: TextStyle(color: Colors.white, fontSize: 24)))
          else if (_cameraController != null && _cameraController!.value.isInitialized)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Container(
              color: Colors.brown[300],
              child: Center(
                child: Text(
                  'Camera Preview',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ),

          // Countdown overlay
          if (_countdownDisplay != null)
            Positioned.fill(
              child: Container(
                color: Colors.black45,
                child: Center(
                  child: Text(
                    '$_countdownDisplay',
                    style: TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),

          // Top center: Close + Add a sound
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: _showSoundPicker,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Close icon on the left
                  SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: Colors.white, size: 28),
                  ),
                  SizedBox(width: 60),
                  Icon(Icons.music_note, color: Colors.white),
                  SizedBox(width: 8),
                  Text(_selectedSound ?? 'Add a sound', style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
          ),

          // Right icons (vertical)
          Positioned(
            top: 140,
            right: 16,
            child: Column(
              children: [
                IconButton(
                  icon: Icon(Icons.sync, color: Colors.white, size: 32),
                  onPressed: _switchCamera,
                ),
                SizedBox(height: 24),
                IconButton(
                  icon: Icon(Icons.timer, color: Colors.white, size: 32),
                  onPressed: () => _setTimer(_timerSeconds == 0 ? 3 : 0),
                ),
                SizedBox(height: 24),
                IconButton(
                  icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white, size: 32),
                  onPressed: _toggleFlash,
                ),
              ],
            ),
          ),

          // Record & confirm
          Positioned(
            bottom: 110,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Albums icon (left)
                IconButton(
                  icon: Icon(Icons.photo_album, color: _isMediaPickerActive ? Colors.white54 : Colors.white),
                  onPressed: _isMediaPickerActive ? null : _showGalleryPicker,
                ),
                SizedBox(width: 16),
                // Primary button (record or capture)
                GestureDetector(
                  onTap: _onPrimaryButtonPressed,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: _isRecording ? Colors.green : Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Icon(_isRecording ? Icons.stop : Icons.videocam,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                SizedBox(width: 16),
                // Confirm
                GestureDetector(
                  onTap: _confirmReel,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(Icons.check, color: Colors.white, size: 28),
                  ),
                ),
              ],
            ),
          ),

          // Horizontal speed controls (scrollable, equal min width)
          Positioned(
            bottom: 190,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 45,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final speed = speeds[index];
                  final selected = _speed == speed;
                  return GestureDetector(
                    onTap: () => _setSpeed(speed),
                    child: Container(
                      width: 64,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('${speed}x',
                          style: TextStyle(
                            fontSize: 16,
                            color: selected ? Colors.black : Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                  );
                },
                separatorBuilder: (_, __) => SizedBox(width: 8),
                itemCount: speeds.length,
              ),
            ),
          ),

          // Bottom controls (Albums, Photo, 15s, 60s) BELOW record & confirm
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Albums (gallery picker)
                GestureDetector(
                  onTap: _isMediaPickerActive ? null : () { _setMode(0); _showGalleryPicker(); },
                  child: Text('Albums', style: TextStyle(
                      color: _isMediaPickerActive ? Colors.white54 : (_selectedMode == 0 ? Colors.white : Colors.white70),
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
                ),
                SizedBox(width: 22),
                // Photo removed
                // 15s
                GestureDetector(
                  onTap: () => _setMode(2),
                  child: Text('15s', style: TextStyle(
                      color: _selectedMode == 2 ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
                ),
                SizedBox(width: 22),
                // 60s
                GestureDetector(
                  onTap: () => _setMode(3),
                  child: Text('60s', style: TextStyle(
                      color: _selectedMode == 3 ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoundPicker extends StatefulWidget {
  final List<Song> hotSongs;
  final String? selectedSound;
  final Function(Song) onSelect;
  const _SoundPicker({required this.hotSongs, required this.onSelect, this.selectedSound});

  @override
  State<_SoundPicker> createState() => _SoundPickerState();
}

class _SoundPickerState extends State<_SoundPicker> {
  late AudioPlayer _audioPlayer;
  String? _playingTitle;
  StreamSubscription<PlayerState>? _playerStateSub;
  bool _isLoadingAudio = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _playerStateSub = _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) setState(() => _playingTitle = null);
      }
    });
  }

  @override
  void dispose() {
    _playerStateSub?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playSong(Song song) async {
    if (_isLoadingAudio) return;
    setState(() => _isLoadingAudio = true);
    try {
      // Stop any current playback before switching source
      await _audioPlayer.stop();
      await _audioPlayer.setUrl(song.url);
      await _audioPlayer.play();
      if (mounted) setState(() => _playingTitle = song.title);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio preview failed')),
      );
      setState(() => _playingTitle = null);
    } finally {
      if (mounted) setState(() => _isLoadingAudio = false);
    }
  }

  void _stopSong() async {
    try {
      await _audioPlayer.stop();
    } finally {
      if (mounted) setState(() => _playingTitle = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 430,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(widget.hotSongs.first.imageUrl),
              ),
              title: Text('iphone'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Text('Add a sound', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    child: Center(child: Text('HOT SONGS', style: TextStyle(fontWeight: FontWeight.bold))),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    child: Center(child: Text('MY FAVOURITES', style: TextStyle(color: Colors.grey))),
                  ),
                ),
              ],
            ),
            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: widget.hotSongs.length,
                itemBuilder: (ctx, i) {
                  final song = widget.hotSongs[i];
                  final isSelected = widget.selectedSound == song.title;
                  final isPlaying = _playingTitle == song.title;
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(song.imageUrl),
                    ),
                    title: Text(song.title),
                    subtitle: Text(song.artist),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(song.duration),
                        _isLoadingAudio && _playingTitle == song.title
                            ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : IconButton(
                                icon: Icon(
                                  isPlaying ? Icons.stop_circle : Icons.play_circle,
                                  color: isPlaying ? Colors.red : Colors.black,
                                ),
                                onPressed: _isLoadingAudio
                                    ? null
                                    : (isPlaying ? _stopSong : () => _playSong(song)),
                              ),
                        IconButton(
                          icon: Icon(
                            isSelected ? Icons.favorite : Icons.favorite_border,
                            color: isSelected ? Colors.red : Colors.grey,
                          ),
                          onPressed: () => widget.onSelect(song),
                        ),
                      ],
                    ),
                    onTap: () => widget.onSelect(song),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}