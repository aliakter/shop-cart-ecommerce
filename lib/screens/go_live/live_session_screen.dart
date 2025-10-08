import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart' as ui;
import 'package:flutter/material.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/utils/zego_config.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shop_cart/widgets/price_pattern_live_pin_item.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_cropper/image_cropper.dart';

// Live session UI approximating images 5-12: cover preview, vendor bar, viewers, product strip,
// live chat placeholder, moderators, and end-session flow.
class LiveSessionScreen extends StatefulWidget {
  final File? coverImage;
  final String description;
  final List<Deal> initialProducts;
  final DateTime? scheduledAt;

  const LiveSessionScreen({
    super.key,
    this.coverImage,
    required this.description,
    required this.initialProducts,
    this.scheduledAt,
  });

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> {
  late List<Deal> _products;
  int _viewers = 0;
  Timer? _timer;
  late DateTime _startedAt;
  // Popups and countdown
  bool _showFirstPopup = false; // "You're LIVE" (second)
  bool _showSecondPopup = true; // Policy warning (first)
  int _countdown = 0; // 0 => hidden, 3..1 visible
  Timer? _countdownTimer;
  // Pinned product overlay
  Deal? _pinned;
  int _pinnedIndex = -1;
  // ZEGO camera preview integration
  late ZegoExpressEngine _engine;
  bool _isEngineActive = false;
  bool _isPreviewing = false;
  bool _useFrontCamera = true;
  int _previewViewID = -1;
  Widget? _previewViewWidget;
  // Fixed debug streamID so Home's Live card can play the same stream across devices
  final String _streamID = 'live_shop_001';
  bool _isPublishing = false;
  late final String _roomID = 'LiveRoom_${DateTime.now().millisecondsSinceEpoch}';
  late final String _userID = 'User_${DateTime.now().millisecondsSinceEpoch}';
  // Moderators state (mock data to match reference)
  final List<_User> _moderators = [
    const _User(name: 'Mitesh G', subtitle: 'Mitesh G'),
  ];
  final List<_User> _allUsers = const [
    _User(name: 'Max Andrew', subtitle: 'Max Andrew'),
    _User(name: 'Max Andrew', subtitle: 'Max Andrew'),
    _User(name: 'Test Usert', subtitle: 'Test Usert'),
    _User(name: 'Test Usert', subtitle: 'Test Usert'),
    _User(name: 'Test User', subtitle: 'Test User'),
    _User(name: 'Test User', subtitle: 'Test User'),
  ];
  final GlobalKey _screenKey = GlobalKey();
  Uint8List? _capturedImage;

  final TextEditingController _rtmpUrlController = TextEditingController(text: "rtmp://live.restream.io/live");
  final TextEditingController _streamKeyController = TextEditingController(text: "re_10500841_4a3affa0bff2f049efb4");

  @override
  void initState() {
    super.initState();
    _products = List<Deal>.from(widget.initialProducts);
    _viewers = 0;
    _startedAt = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
    });
    // Show Policy first and start countdown immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _showSecondPopup = true; // Policy
      });
      _startCountdown();
    });
  // Initialize ZEGO engine and open camera preview immediately
  _initializeZego();
  }

  // ===== ZEGO init helpers =====
  Future<void> _initializeZego() async {
    try {
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();
      if (!cameraStatus.isGranted || !micStatus.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Camera and microphone permissions are required')));
        return;
      }

      final profile = ZegoEngineProfile(
        ZegoConfig.instance.appID,
        ZegoConfig.instance.scenario,
        appSign: ZegoConfig.instance.appSign,
        enablePlatformView: ZegoConfig.instance.enablePlatformView,
      );
      await ZegoExpressEngine.createEngineWithProfile(profile);
      _engine = ZegoExpressEngine.instance;
      _isEngineActive = true;
      // default to front camera
      await _engine.useFrontCamera(_useFrontCamera);

      await ZegoExpressEngine.instance.setVideoConfig(
        ZegoVideoConfig.preset(ZegoVideoConfigPreset.Preset720P),
      );

      // Optional: login to a room so you can later publish if needed
      final user = ZegoUser(ZegoConfig.instance.userID, 'Vendor_${ZegoConfig.instance.userName}');
      try {
        if (ZegoConfig.instance.token.isNotEmpty) {
          final config = ZegoRoomConfig.defaultConfig();
          config.token = ZegoConfig.instance.token;
          await _engine.loginRoom(_roomID, user, config: config);

        } else {
          await _engine.loginRoom(_roomID, user);
        }
      } catch (_) {
        print("UserId:  ${_userID}  RoomID: ${_roomID}");
      }

      await _startPreview();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ZEGO init failed: $e')));
    }
  }

  Future<void> _startPreview() async {
    if (!_isEngineActive || _isPreviewing) return;
    try {
      await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _previewViewID = viewID;
        final canvas = ZegoCanvas(viewID, viewMode: ZegoViewMode.AspectFill, backgroundColor: 0x000000);
        ZegoExpressEngine.instance.startPreview(canvas: canvas);
      }).then((widget) {
        if (!mounted) return;
        setState(() {
          _previewViewWidget = widget;
          _isPreviewing = true;
        });
        // Start publishing once preview is ready
        _startPublishing();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Preview failed: $e')));
    }
  }

  Future<void> _stopPreview({bool updateState = true}) async {
    if (!_isPreviewing) return;
    try {
      await ZegoExpressEngine.instance.stopPreview();
      if (_previewViewID != -1) {
        await ZegoExpressEngine.instance.destroyCanvasView(_previewViewID);
      }
    } catch (_) {}
    if (updateState && mounted) {
      setState(() {
        _previewViewWidget = null;
        _isPreviewing = false;
      });
    } else {
      _previewViewWidget = null;
      _isPreviewing = false;
    }
  }

  // Future<void> _startPublishing() async {
  //   if (!_isEngineActive || _isPublishing || _streamID.isEmpty) return;
  //   try {
  //     await _engine.startPublishingStream(_streamID);
  //     print("StreamId: ${_streamID}");
  //     _isPublishing = true;
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Start publishing failed: $e')));
  //     }
  //   }
  // }

  Future<void> _startPublishing() async {
    if (!_isEngineActive || _isPublishing || _streamID.isEmpty) return;
    try {
      await _engine.startPublishingStream(_streamID);
///Important file for stream RTMP
      // final url = _rtmpUrlController.text.trim();
      // final key = _streamKeyController.text.trim();
      // if (url.isEmpty || key.isEmpty) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(content: Text("Please enter RTMP URL and Stream Key")),
      //   );
      //   return;
      // }

      // final fullTarget = "$url/$key";
      //
      // // Enable direct push to CDN (optional, but ভালো কাজ করতে পারে)
      // await ZegoExpressEngine.instance.enablePublishDirectToCDN(true);
      //
      // // Add the RTMP / CDN target
      // await ZegoExpressEngine.instance.addPublishCdnUrl(_streamID, fullTarget);
      //
      // print("✅ Streaming to RTMP/CDN: $fullTarget");
      _isPublishing = true;
    } catch (e) {
      print("❌ Error in startPublishing with RTMP: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('RTMP stream failed: $e')),
        );
      }
    }
  }


  Future<void> _stopPublishing() async {
    if (!_isEngineActive || !_isPublishing) return;
    try {
      await _engine.stopPublishingStream();
    } catch (_) {}
    _isPublishing = false;
  }

  void _endSession() async {
    // Stop publishing
    await _stopPublishing();

    // Stop preview
    await _stopPreview();

    // // Stop Record
    // await _stopRecording();

    // Logout from room
    try {
      await _engine.logoutRoom(_roomID);
    } catch (_) {}

    // Close engine (optional, if you don’t plan to reuse it)
    // await ZegoExpressEngine.destroyEngine();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  String _elapsed() {
    final d = DateTime.now().difference(_startedAt);
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _openTagProductsSheet() async {
    final result = await showModalBottomSheet<_TagProductsResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _TagProductsSheet(initial: List<Deal>.from(_products)),
    );
    if (result != null) {
      setState(() {
        _products = result.items;
        if (result.pinned != null) {
          _pinnedIndex = _products.indexWhere((e) => e.id == result.pinned!.id);
          _pinned = result.pinned;
        }
      });
    }
  }

  void _pinNext() {
    if (_products.isEmpty) return;
    setState(() {
      if (_pinnedIndex < 0) {
        _pinnedIndex = 0;
      } else {
        _pinnedIndex = (_pinnedIndex + 1) % _products.length;
      }
      _pinned = _products[_pinnedIndex];
    });
  }

  double _earnAmount(Deal d) {
    // Simple 10% commission demo; adjust if business rule differs
  final raw = d.price ?? '';
  final price = double.tryParse(raw.replaceAll(RegExp(r'[^0-9\\.]'), '')) ?? 0.0;
    return (price * 0.10);
  }

  // ===== Moderators sheets openers =====
  Future<void> _openModeratorsIntroSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ModeratorsIntroSheet(
        onManage: () {
          Navigator.of(context).pop();
          _openModeratorsListSheet();
        },
      ),
    );
  }

  Future<void> _openModeratorsListSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ModeratorsListSheet(
        moderators: List<_User>.from(_moderators),
        onAddPressed: () {
          Navigator.of(context).pop();
          _openAddModeratorsSheet();
        },
      ),
    );
  }

  Future<void> _openAddModeratorsSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddModeratorsSheet(
        allUsers: _allUsers,
        alreadyAdded: _moderators,
        onAdd: (u) {
          if (!_moderators.any((m) => m.name == u.name && m.subtitle == u.subtitle)) {
            setState(() => _moderators.add(u));
          }
        },
      ),
    );
  }

  Future<void> _toggleCameraFacing() async {
    if (!_isEngineActive) return;
    _useFrontCamera = !_useFrontCamera;
    try {
      await _engine.useFrontCamera(_useFrontCamera);
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Switch camera failed: $e')));
      }
    }
  }

  Future<void> _openLiveNowSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _LiveNowSheet(
        initials: 'MG',
        hearts: 0,
        orders: 0,
        viewers: _viewers,
        salesValue: 0.0,
        startedAt: _startedAt,
      ),
    );
  }

  Future<void> _openViewersSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ViewersSheet(count: _viewers),
    );
  }

  void _startCountdown() {
    setState(() => _countdown = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_countdown <= 1) {
          _countdown = 0;
          // Auto-switch: hide Policy, show You're LIVE
          _showSecondPopup = false;
          _showFirstPopup = true;
          t.cancel();
        } else {
          _countdown--;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdownTimer?.cancel();
    // Stop publishing and preview before destroying engine
    _stopPublishing();
    // Stop preview without triggering setState to avoid setState-after-dispose
    _stopPreview(updateState: false);
    if (_isEngineActive) {
      ZegoExpressEngine.destroyEngine();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Background video/cover
            Positioned.fill(
              child: RepaintBoundary(
                key: _screenKey,
                child: _previewViewWidget != null
                    ? _previewViewWidget!
                    : (widget.coverImage != null
                    ? Image.file(widget.coverImage!, fit: BoxFit.cover)
                    : Container(color: Colors.black87, child: const Center(child: Icon(Icons.videocam, color: Colors.white24, size: 72)))),
              ),
            ),

            // Top-left user pill
            Positioned(
              left: 12,
              top: 12,
              child: InkWell(
                onTap: _openLiveNowSheet,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircleAvatar(radius: 12, backgroundColor: Colors.white, child: Text('MG', style: TextStyle(fontSize: 10, color: Colors.black))),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mitesh G', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                        Text('miteshg978', style: TextStyle(color: Colors.white70, fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              ),
            ),

            // Live badge + timer + shield under the pill
            Positioned(
              left: 12,
              top: 65,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, ),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                    child: Text('LIVE', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                   const SizedBox(width: 8),
                  Text(_elapsed(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _openModeratorsIntroSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4,vertical: 2),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.shield_outlined, size: 16, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),

            // Top-right viewers bubble and close
            Positioned(
              right: 48,
              top: 18,
              child: InkWell(
                onTap: _openViewersSheet,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    const Icon(Icons.remove_red_eye, size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text('$_viewers', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                onPressed: _endSession,
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),

            // Right-side vertical action buttons
            Positioned(
              right: 8,
              top: 160,
              child: Column(
                children: [
                  _actionButton(Icons.bar_chart, null),
                  const SizedBox(height: 10),
                  _actionButton(Icons.share, null),
                  const SizedBox(height: 10),
                  _actionButton(Icons.cameraswitch, _toggleCameraFacing),
                  const SizedBox(height: 10),
                  _actionButton(Icons.view_in_ar, _openTagProductsSheet),
                  const SizedBox(height: 10),
                  _actionButton(Icons.add_circle_outline_rounded, _openQuickOptionSheet),
                  const SizedBox(height: 10),
                  _actionButton(Icons.more_horiz, null),
                ],
              ),
            ),

            // Bottom bar: Say Something.. + Pin Product
            Positioned(
              left: 12,
              right: 12,
              bottom: 20,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(22)),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.centerLeft,
                      child: const Text('Say Something..', style: TextStyle(color: Colors.white, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_pinned != null) {
                        _pinNext();
                      } else {
                        _openTagProductsSheet();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: const StadiumBorder(),
                    ),
                    child: Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () {
                      if (_pinned != null) {
                        _pinNext();
                      } else {
                        _openTagProductsSheet();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: const StadiumBorder(),
                    ),
                    child: Icon(Icons.arrow_forward_ios_rounded),
                  ),
                ],
              ),
            ),

            // Pinned product card overlay (bottom-right)
            if (_pinned != null)
              Positioned(
                right: 16,
                bottom: 90,
                child: _PinnedProductCard(
                  deal: _pinned!,
                  earnText: 'You\'ll earn: ${_earnAmount(_pinned!).toStringAsFixed(2)} ',
                  onMinimize: () {},
                ),
              ),

            // Countdown overlay (large numbers 3 -> 2 -> 1), slightly above bottom popups
            Positioned(
              left: 0,
              right: 0,
              bottom: 320, // sits a bit above the bottom popups
              child: Visibility(
                visible: _countdown > 0,
                child: Text(
                  '$_countdown',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 160,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -4,
                  ),
                ),
              ),
            ),

            // Second bottom popup: You're LIVE
            Positioned(
              left: 16,
              right: 16,
              bottom: 90,
              child: Visibility(
                visible: _showFirstPopup,
                child: _FirstBottomPopup(
                  onOk: () {
                    setState(() {
                      _showFirstPopup = false; // dismiss You're LIVE
                    });
                  },
                ),
              ),
            ),

            // First bottom popup: Policy warning with Got it!
            Positioned(
              left: 16,
              right: 16,
              bottom: 90,
              child: Visibility(
                visible: _showSecondPopup,
                child: _SecondBottomPopup(
                  onGotIt: () {
                    setState(() {
                      _showSecondPopup = false; // user can hide Policy early
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List> _captureScreen() async {
    try {
      final boundary = _screenKey.currentContext!.findRenderObject() as ui.RenderRepaintBoundary;
      double scale = 1.0;
      ui.Image image = await boundary.toImage(pixelRatio: scale * ui.window.devicePixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception("Failed to capture image");
      return byteData.buffer.asUint8List();
    } catch (e) {
      throw Exception("Screenshot failed: $e");
    }
  }

  Future<void> _openQuickOptionSheet() async {
    try {
      // 1️⃣ Clean screenshot capture
      Uint8List snapshotBytes = await _captureScreen();

      // 2️⃣ Save temporarily
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/screenshot.png';
      final file = await File(tempPath).writeAsBytes(snapshotBytes);

      // 3️⃣ Immediately open cropper
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: file.path,
        aspectRatio: const CropAspectRatio(ratioX: 3, ratioY: 4),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Screenshot',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.ratio4x3,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: 'Crop Screenshot',
            aspectRatioLockEnabled: false,
          ),
        ],
      );

      Uint8List finalImageBytes = snapshotBytes; // default to original

      // 4️⃣ Update image if cropped
      if (croppedFile != null) {
        finalImageBytes = await File(croppedFile.path).readAsBytes();
      }

      // 5️⃣ Show modal bottom sheet with the cropped/clean image
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.80,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                    left: 12,
                    right: 12,
                    top: 12,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.memory(
                            finalImageBytes,
                            height: 450,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: Colors.grey.shade500, width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: TextFormField(
                                          decoration: buildInputDecoration("Title"),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 8.0),
                                        child: TextFormField(
                                          decoration: buildInputDecoration("Quantity"),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 8.0),
                                        child: TextFormField(
                                          decoration: buildInputDecoration("₹ Price"),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 8.0),
                                        child: TextFormField(
                                          decoration: buildInputDecoration("₹ Discount Price"),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 200,
                                      child: ElevatedButton(
                                        onPressed: () {},
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black,
                                          foregroundColor: Colors.white,
                                          shape: const StadiumBorder(),
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                        ),
                                        child: const Text('Submit'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      print("Error capturing/cropping image: $e");
    }
  }

}

// ===== Moderators Flow =====

class _User {
  final String name;
  final String subtitle;
  const _User({required this.name, required this.subtitle});
  String get initials {
    final parts = name.trim().split(RegExp(r"\s+"));
    if (parts.isEmpty) return '';
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }
}

class _ModeratorsIntroSheet extends StatelessWidget {
  final VoidCallback onManage;
  const _ModeratorsIntroSheet({required this.onManage});

  @override
  Widget build(BuildContext context) {
    return _BottomSheetBase(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          const Text(
            "You're currently moderating the broadcast",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'Being a moderator you can kickout members and viewers, reply to and delete messages.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Color(0xFFE5E5E5)),
                    backgroundColor: const Color(0xFFF2F2F2),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Got It'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: onManage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Manage Moderators'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeratorsListSheet extends StatelessWidget {
  final List<_User> moderators;
  final VoidCallback onAddPressed;
  const _ModeratorsListSheet({required this.moderators, required this.onAddPressed});

  @override
  Widget build(BuildContext context) {
    return _BottomSheetBase(
      heightFactor: 0.70,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Moderators (${moderators.length})',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: onAddPressed,
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('+Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: moderators.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (_, i) => _UserTile(user: moderators[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddModeratorsSheet extends StatefulWidget {
  final List<_User> allUsers;
  final List<_User> alreadyAdded;
  final void Function(_User) onAdd;
  const _AddModeratorsSheet({required this.allUsers, required this.alreadyAdded, required this.onAdd});

  @override
  State<_AddModeratorsSheet> createState() => _AddModeratorsSheetState();
}

class _AddModeratorsSheetState extends State<_AddModeratorsSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final added = widget.alreadyAdded.map((e) => e.name).toSet();
    final results = widget.allUsers.where((u) => u.name.toLowerCase().contains(_query.toLowerCase())).toList();

    return _BottomSheetBase(
      heightFactor: 0.70,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.center,
              child: const Text(
                'Add Moderators',
                textAlign: TextAlign.left,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add moderator to a broadcast who can kickout members, or viewers, remove messages and reply to a message.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.black45),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search Users',
                        border: InputBorder.none,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, i) {
                  final u = results[i];
                  final isAdded = added.contains(u.name);
                  return _UserTile(
                    user: u,
                    trailing: _AddButton(
                      added: isAdded,
                      onPressed: isAdded
                          ? null
                          : () {
                              widget.onAdd(u);
                              setState(() {});
                            },
                    ),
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

class _UserTile extends StatelessWidget {
  final _User user;
  final Widget? trailing;
  const _UserTile({required this.user, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE5E5E5),
            child: Text(user.initials, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(user.subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          trailing ?? const SizedBox.shrink(),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool added;
  final VoidCallback? onPressed;
  const _AddButton({required this.added, this.onPressed});

  @override
  Widget build(BuildContext context) {
    if (added) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: ShapeDecoration(
          color: const Color(0xFFE5E5E5),
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check, size: 16, color: Colors.black87),
            SizedBox(width: 6),
            Text('Added', style: TextStyle(color: Colors.black87)),
          ],
        ),
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      ),
      child: const Text('Add'),
    );
  }
}

class _BottomSheetBase extends StatelessWidget {
  final Widget child;
  final double? heightFactor; // when provided, fixes the height to factor of screen height
  const _BottomSheetBase({required this.child, this.heightFactor});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
         constraints: heightFactor == null
            ? BoxConstraints(maxHeight: mq.size.height * 0.90)
            : BoxConstraints(
                minHeight: mq.size.height * heightFactor!,
                maxHeight: mq.size.height * heightFactor!,
              ),
        child: child,
      ),
    );
  }
}

Widget _actionButton(IconData icon, VoidCallback? onTap) {
  final child = Container(
    width: 44,
    height: 44,
    decoration: const BoxDecoration(color: Color(0x33000000), shape: BoxShape.circle),
    child: Icon(icon, color: Colors.white, size: 22),
  );
  if (onTap == null) return child;
  return InkWell(
    onTap: onTap,
    customBorder: const CircleBorder(),
    child: child,
  );
}

// First bottom popup: "You're LIVE" with camera icon and OK button
class _FirstBottomPopup extends StatelessWidget {
  final VoidCallback onOk;
  const _FirstBottomPopup({required this.onOk});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: const Color(0xFFFFD54F), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.videocam, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 12),
            const Text(
              "You're LIVE",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              "We've sent a notification to your followers. Your fans will start to join soon",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87, height: 1.3),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onOk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: const StadiumBorder(),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Second bottom popup: Policy text with "Got it!"
class _SecondBottomPopup extends StatelessWidget {
  final VoidCallback onGotIt;
  const _SecondBottomPopup({required this.onGotIt});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'We moderate Live Broadcasts. Smoking Vulgarity, porn,indecent exposure, child Pornograpy is NOT Allowed and will be Banned. Live broadcasts are monitored 24 Hours a day.',
              style: TextStyle(color: Colors.black87, height: 1.3),
            ),
            const SizedBox(height: 8),
            const Text(
              'Warning: Third-party Top-up or recharge is subject to account closure, suspension, or permanent ban.',
              style: TextStyle(color: Colors.black87, height: 1.3),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
                onPressed: onGotIt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: const StadiumBorder(),
                ),
                child: const Text('Got it!'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagProductsResult {
  final List<Deal> items;
  final Deal? pinned;
  _TagProductsResult({required this.items, this.pinned});
}

// Bottom sheet 1: Tag Products (shows currently selected products with +Add)
class _TagProductsSheet extends StatefulWidget {
  final List<Deal> initial;
  const _TagProductsSheet({required this.initial});

  @override
  State<_TagProductsSheet> createState() => _TagProductsSheetState();
}

class _TagProductsSheetState extends State<_TagProductsSheet> {
  late List<Deal> _items;

  @override
  void initState() {
    super.initState();
    _items = List<Deal>.from(widget.initial);
  }

  Future<void> _openAddProducts() async {
    final added = await showModalBottomSheet<List<Deal>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddProductsSheet(initialSelected: _items),
    );
    if (added != null) {
      final map = {for (final d in _items) d.id: d};
      for (final d in added) {
        map[d.id] = d;
      }
      setState(() => _items = map.values.toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.70),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context, _TagProductsResult(items: _items)),
                    icon: const Icon(Icons.close),
                  ),
                  const Expanded(
                    child: Text(
                      'Tag Products',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: _openAddProducts,
                    child: const Text('+Add'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: Colors.black45),
                    SizedBox(width: 6),
                    Expanded(child: Text('Search', style: TextStyle(color: Colors.black54))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final d = _items[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(d.imageUrl, width: 56, height: 56, fit: BoxFit.cover),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              PricePattern(
                                priceText: d.price,
                                oldPriceText: d.oldPrice,
                                discountText: d.discount,
                              ),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(context, _TagProductsResult(items: _items, pinned: d));
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: const Text('Pin Item'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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

// Bottom sheet 2: Add Products (selection list similar to SelectProductsScreen)
class _AddProductsSheet extends StatefulWidget {
  final List<Deal> initialSelected;
  const _AddProductsSheet({required this.initialSelected});

  @override
  State<_AddProductsSheet> createState() => _AddProductsSheetState();
}

// Pinned product overlay card
class _PinnedProductCard extends StatelessWidget {
  final Deal deal;
  final String earnText;
  final VoidCallback onMinimize;
  const _PinnedProductCard({required this.deal, required this.earnText, required this.onMinimize});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 260,
        width: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: AspectRatio(
          aspectRatio: 3 / 4,
          child: Stack(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                    child: Image.asset(deal.imageUrl, height: 200, width: 150, fit: BoxFit.cover),
                  ),
                  // Container(
                  //   width: double.infinity,
                  //   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  //   decoration: BoxDecoration(
                  //     color: Colors.black,
                  //     borderRadius: BorderRadius.circular(12),
                  //   ),
                  //   margin: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  //   child: Text(earnText, style: const TextStyle(color: Colors.white, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                  // ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        PricePatternLivePinItem(priceText: deal.price, oldPriceText: "1985", discountText: deal.discount),
                        const SizedBox(height: 2),
                        Text(
                          "Product ID: 00000",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              Positioned(
                top: 2,
                left: 6,
                child: GestureDetector(
                  onTap: onMinimize,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(7),
                    child: Align(
                      alignment: Alignment.center,
                      child: Text("6", style: TextStyle(fontSize: 16, color: Colors.white),),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 6,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onMinimize,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.only(bottom: 8, left: 4, right: 4),
                        child: Align(
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.minimize,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 4),
                    GestureDetector(
                      onTap: onMinimize,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Align(
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddProductsSheetState extends State<_AddProductsSheet> {
  final _repo = HomeRepository();
  final Map<String, Deal> _selected = {};
  late Future<List<Deal>> _future;

  @override
  void initState() {
    super.initState();
    for (final d in widget.initialSelected) {
      _selected[d.id] = d;
    }
    _future = _load();
  }

  Future<List<Deal>> _load() async {
    final a = await _repo.fetchTopDeals();
    final b = await _repo.fetchNewArrivals();
    return [...a, ...b];
  }

  void _toggle(Deal d) {
    setState(() {
      if (_selected.containsKey(d.id)) {
        _selected.remove(d.id);
      } else {
        _selected[d.id] = d;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.70),
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<Deal>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final data = snap.data!;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: const [
                      BackButton(),
                      Expanded(
                        child: Text(
                          'Products in Opolium',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                      SizedBox(width: 48),
                    ],
                  ),
                ),
                if (_selected.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.grey[100],
                    child: Text('Selected: ${_selected.length}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: data.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final d = data[i];
                      final selected = _selected.containsKey(d.id);
                      final brand = (d.seller?.isNotEmpty == true)
                          ? d.seller!
                          : (d.category?.toString() ?? 'Brand');
                      return InkWell(
                        onTap: () => _toggle(d),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(d.imageUrl, width: 64, height: 64, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(brand.toUpperCase(), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    const SizedBox(height: 2),
                                    Text(d.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 6),
                                    PricePattern(priceText: d.price, oldPriceText: d.oldPrice, discountText: d.discount),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: selected ? Colors.black : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.black, width: 1.5),
                                ),
                                child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, _selected.values.toList()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Add Products', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Live Now metrics bottom sheet shown when tapping the user pill
class _LiveNowSheet extends StatelessWidget {
  final String initials;
  final int hearts;
  final int orders;
  final int viewers;
  final double salesValue;
  final DateTime startedAt;

  const _LiveNowSheet({
    required this.initials,
    required this.hearts,
    required this.orders,
    required this.viewers,
    required this.salesValue,
    required this.startedAt,
  });

  String _elapsed() {
    final d = DateTime.now().difference(startedAt);
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.70),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 42,
              backgroundColor: Colors.grey.shade400,
              child: Text(initials, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            ),
            const SizedBox(height: 12),
            const Text('Live Now!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _metric(Icons.favorite_border, 'Hearts', hearts.toString()),
                      _metric(Icons.inventory_2_outlined, 'Orders', orders.toString()),
                      _metric(Icons.visibility_outlined, 'Viewers', viewers.toString()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _metric(Icons.attach_money, 'Sales Value', salesValue.toStringAsFixed(1)),
                      _metric(Icons.access_time, 'Duration', _elapsed()),
                      const SizedBox(width: 72),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.black54),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// Viewers list bottom sheet
class _ViewersSheet extends StatelessWidget {
  final int count;
  const _ViewersSheet({required this.count});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(maxHeight: mq.size.height * 0.70),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  const BackButton(),
                  const Expanded(
                    child: Text(
                      'Viewers',
                      textAlign: TextAlign.left,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.remove_red_eye, size: 18),
                      const SizedBox(width: 4),
                      Text('$count'),
                      const SizedBox(width: 8),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    // Placeholder illustration area
                    Icon(Icons.mobile_off, size: 96, color: Colors.black26),
                    SizedBox(height: 12),
                    Text('No Viewers Found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration buildInputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.grey),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.grey),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.grey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.grey, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );
}