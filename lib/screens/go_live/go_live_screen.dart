import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:shop_cart/screens/go_live/restream_channels_screen.dart';
import 'package:shop_cart/models/deal.dart';
import 'package:shop_cart/screens/go_live/select_products_screen.dart';
import 'package:shop_cart/screens/go_live/live_session_screen.dart';
import 'package:shop_cart/widgets/price_pattern.dart';
import 'package:shop_cart/screens/go_live/sort_selected_products_screen.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  GoLiveScreenState createState() => GoLiveScreenState();
}

class GoLiveScreenState extends State<GoLiveScreen> {
  File? _coverImage;
  final TextEditingController _descriptionController = TextEditingController();
  bool _restreamBroadcast = false;
  bool _scheduleLive = false;
  DateTime? _scheduledDateTime;
  bool _hasStreamKey = false; // demo flag
  bool _showStreamKeySection = false; // show inline RTMP/Key section when needed
  bool _rtmpDetailsOn = false; // controls showing full RTMP fields inside the section
  bool _usePersistentKey = false;
  final TextEditingController _rtmpUrlController = TextEditingController(text: 'rtmp://rtmp.isometrik.io');
  final TextEditingController _streamKeyController = TextEditingController();
  final List<Deal> _selectedProducts = [];
  bool _youtubeEnabled = false;
  bool _facebookEnabled = false;
  bool _instagramEnabled = false;
  String _streamUrl = '';
  String _streamKey = '';

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _coverImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _scheduledDateTime ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.black,       // 🔹 Header background & active day color
              onPrimary: Colors.white,     // 🔹 Header text color
              onSurface: Colors.black,     // 🔹 Default text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black, // 🔹 Button text color ("OK", "CANCEL")
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: _scheduledDateTime != null
            ? TimeOfDay.fromDateTime(_scheduledDateTime!)
            : TimeOfDay.now(),
      );

      if (pickedTime != null) {
        setState(() {
          _scheduledDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _openProductSelector() async {
    final result = await Navigator.push<List<Deal>>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectProductsScreen(initialSelected: _selectedProducts),
      ),
    );
    if (result != null) {
      setState(() {
        _selectedProducts
          ..clear()
          ..addAll(result);
      });
    }
  }

  Future<void> _onGoLive() async {
   if (!_hasStreamKey) {
      // First press: reveal inline RTMP/Stream Key section with toggle ON
      if (!_showStreamKeySection) {
        setState(() {
          _showStreamKeySection = true;
          _rtmpDetailsOn = true; // toggle ON when revealed
        });
        return;
      }
      // If section visible
      if (_rtmpDetailsOn) {
        // validate details only when toggle is ON
        final urlOk = _rtmpUrlController.text.trim().isNotEmpty;
        final keyOk = _streamKeyController.text.trim().isNotEmpty;
        if (!urlOk || !keyOk) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please enter RTMP URL and Stream Key')),
          );
          return;
        }
        setState(() => _hasStreamKey = true);
      } else {
        // Toggle OFF: proceed without validation
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LiveSessionScreen(
          coverImage: _coverImage,
          description: _descriptionController.text.trim(),
          initialProducts: List<Deal>.from(_selectedProducts),
          scheduledAt: _scheduledDateTime,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Go Live'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover + Description
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _coverImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(_coverImage!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add, size: 30, color: Colors.grey),
                              Text('Add Cover', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 100,
                    child: TextField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        hintText: 'My Stream description...',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(12),
                      ),
                      maxLines: 4,
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          // Restream Broadcast Section
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _restreamBroadcast,
                          onChanged: (value) => setState(() => _restreamBroadcast = value),
                          activeColor: Colors.black,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Restream Broadcast',
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    ],
                  ),
                ),
                if (_restreamBroadcast) ...[
                  const Divider(height: 1, thickness: 1),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _youtubeEnabled,
                          onChanged: (value) => setState(() => _youtubeEnabled = value),
                          activeColor: Colors.black,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Opacity(
                          opacity: _youtubeEnabled ? 1.0 : 0.5,
                          child: Text(
                            'Stream on YouTube',
                            style: TextStyle(
                              fontSize: 16,
                              color: _youtubeEnabled ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade800,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Linked',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _facebookEnabled,
                          onChanged: (value) => setState(() => _facebookEnabled = value),
                          activeColor: Colors.black,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Opacity(
                          opacity: _facebookEnabled ? 1.0 : 0.5,
                          child: Text(
                            'Stream on Facebook',
                            style: TextStyle(
                              fontSize: 16,
                              color: _facebookEnabled ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade800,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Disconnected',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Transform.scale(
                        scale: 0.8,
                        child: Switch(
                          value: _instagramEnabled,
                          onChanged: (value) {
                            setState(() => _instagramEnabled = value);
                            if (value) {
                              showModalBottomSheet(
                                context: context,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                ),
                                builder: (context) {
                                  return Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 16),
                                        Text('Stream URL', style: TextStyle(fontWeight: FontWeight.bold)),
                                        TextField(
                                          decoration: InputDecoration(hintText: 'Enter stream url'),
                                          onChanged: (value) => _streamUrl = value,
                                        ),
                                        SizedBox(height: 16),
                                        Text('Stream Key', style: TextStyle(fontWeight: FontWeight.bold)),
                                        TextField(
                                          decoration: InputDecoration(hintText: 'Enter Stream key'),
                                          onChanged: (value) => _streamKey = value,
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.black,
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: Text("Continue", style: TextStyle(color: Colors.white)),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                      ],
                                    ),
                                  );
                                },
                              );
                            }
                          },
                          activeColor: Colors.black,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Opacity(
                          opacity: _instagramEnabled ? 1.0 : 0.5,
                          child: Text(
                            'Stream on Instagram',
                            style: TextStyle(
                              fontSize: 16,
                              color: _instagramEnabled ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade800,
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Disconnected',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1, thickness: 1),
                ],
              ],
            ),
            // RTMP/Stream Key section (inline) when required
            if (_showStreamKeySection) ...[
            
            
              // Persistent key toggle (always show inside this section)
              Row(
                children: [
                  Transform.scale(
                    scale: 0.8,
                    child:  Switch(
                      value: _rtmpDetailsOn,
                      onChanged: (v) => setState(() => _rtmpDetailsOn = v),
                      activeColor: Colors.black,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Use Persistent RTMP Stream Key',
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                  ),
                ],
              ),
              if (_rtmpDetailsOn) ...[
                const SizedBox(height: 8),
                const Text('RTMP URL', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _rtmpUrlController,
                  decoration: InputDecoration(
                    hintText: 'rtmp://rtmp.isometrik.io',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        final txt = _rtmpUrlController.text;
                        Clipboard.setData(ClipboardData(text: txt));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('RTMP URL copied')));
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Stream Key', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextField(
                  controller: _streamKeyController,
                  readOnly: !_usePersistentKey, // editable if using persistent key
                  decoration: InputDecoration(
                    hintText: 'Key will be generated after you start a new stream',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        final txt = _streamKeyController.text;
                        if (txt.isEmpty) return;
                        Clipboard.setData(ClipboardData(text: txt));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stream key copied')));
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please copy paste the STREAM KEY and the STREAM URL into your RTMP streaming device.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 4),
                const Text(
                  'If you want to create a new stream key in case you think your key is compromised, click here.',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
              const SizedBox(height: 16),
            ],
             const SizedBox(height: 16),
            // Add Products
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Text('Add Products*', style: TextStyle(fontWeight: FontWeight.bold)),
               Spacer(),
                if (_selectedProducts.isNotEmpty)...[
                   TextButton(
                    onPressed: () async {
                      if (_selectedProducts.isEmpty) return;
                      final reordered = await Navigator.push<List<Deal>>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SortSelectedProductsScreen(initial: List<Deal>.from(_selectedProducts)),
                        ),
                      );
                      if (reordered != null) {
                        setState(() {
                          _selectedProducts
                            ..clear()
                            ..addAll(reordered);
                        });
                      }
                    },
                    child: const Text('Sort'),
                  ),
                    const SizedBox(width: 8),
                  TextButton(
                    onPressed: _openProductSelector,
                    child: const Text('Add'),
                  ),]
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _openProductSelector,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                constraints: const BoxConstraints(minHeight: 100),
                decoration: _selectedProducts.isNotEmpty
                    ? null
                    : BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                child: _selectedProducts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add, size: 30),
                            Text('Add Products'),
                          ],
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SizedBox(
                          height: 225,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedProducts.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final p = _selectedProducts[i];
                              return Container(
                                width: 140,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),

                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.asset(
                                            p.imageUrl,
                                            width: double.infinity,
                                            height: 130,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        Positioned(
                                          right: 6,
                                          top: 6,
                                          child: GestureDetector(
                                            onTap: () => setState(() => _selectedProducts.removeAt(i)),
                                            child: Container(
                                              width: 22,
                                              height: 22,
                                              decoration: const BoxDecoration(
                                                color: Colors.black,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(Icons.close, color: Colors.white, size: 14),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                   
                                    const SizedBox(height: 8),
                                    Text(
                                      (p.seller?.isNotEmpty == true ? p.seller! : (p.category ?? 'BRAND')).toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      p.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                   
                                    PricePattern(
                                      priceText: p.price,
                                      oldPriceText: p.oldPrice,
                                      discountText: p.discount,
                                    ),
                                   
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 30),
            // Schedule Live
            Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: _scheduleLive,
                    onChanged: (value) {
                      setState(() => _scheduleLive = value);
                      if (value && _scheduledDateTime == null) {
                        _scheduledDateTime = DateTime.now();
                      }
                    },
                    activeColor: Colors.black,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Schedule Live'),
              ],
            ),
            // Date/Time picker
            if (_scheduleLive)
              Column(
                children: [
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _selectDateTime(context),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _scheduledDateTime != null
                                ? DateFormat('d MMM y, h:mm a').format(_scheduledDateTime!)
                                : 'Select date and time',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_today, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            const SizedBox(height: 8),
            const Text('Broadcasters under 18 are not permitted.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 50),
            Center(
              child: ElevatedButton(
                onPressed: _onGoLive,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('GO LIVE', style: TextStyle(fontSize: 18,color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _navigateToPlatformScreen(BuildContext context, String platform) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlatformStreamScreen(platform: platform),
      ),
    );
  }
}
