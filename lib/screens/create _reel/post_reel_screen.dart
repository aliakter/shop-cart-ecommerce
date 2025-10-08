import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shop_cart/screens/language_screen.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shop_cart/data/category_data.dart';
import 'package:shop_cart/models/category.dart';
import 'package:shop_cart/screens/add_product/category_selection_screen.dart';
import 'package:shop_cart/screens/create _reel/tag_products_screen.dart';
import 'package:shop_cart/models/tagged_product.dart';
import 'package:shop_cart/screens/create _reel/sort_tagged_products_screen.dart';

class PostReelScreen extends StatefulWidget {
  final File videoFile;
  const PostReelScreen({super.key, required this.videoFile});

  @override
  State<PostReelScreen> createState() => _PostReelScreenState();
}

class _PostReelScreenState extends State<PostReelScreen> {
  final TextEditingController _captionController = TextEditingController();
  String? _category;
  bool _allowComments = true;
  bool _allowDownloads = true;
  bool _shareFacebook = false;
  bool _shareInstagram = false;
  File? _thumbnailFile;
  bool _thumbLoading = true;
  int _languageIndex = 0; // 0: English, 1: Hindi
  final List<String> _languages = const ['English', 'हिन्दी'];
  final List<TaggedProduct> _tagged = [];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _generateThumbnail();
  }

  Future<void> _generateThumbnail() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final thumbPath = await VideoThumbnail.thumbnailFile(
        video: widget.videoFile.path,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 200,
        quality: 75,
      );
      if (thumbPath != null) {
        setState(() {
          _thumbnailFile = File(thumbPath);
          _thumbLoading = false;
        });
      } else {
        setState(() => _thumbLoading = false);
      }
    } catch (_) {
      setState(() => _thumbLoading = false);
    }
  }

  void _pickCategory() async {
    // Reuse the Add Product category picker for consistency
    final List<Category> roots = CategoryData.getCategories();
    final List<Category>? path = await Navigator.push<List<Category>>(
      context,
      MaterialPageRoute(
        builder: (_) => CategorySelectionScreen(initialCategories: roots),
      ),
    );
    if (path != null && path.isNotEmpty) {
      setState(() => _category = path.map((c) => c.name).join(' > '));
    }
  }

  void _post() {
    // TODO: integrate upload API
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reel posted')));
    Navigator.pop(context);
  }

  Future<void> _openTagProducts() async {
    final result = await Navigator.push<List<TaggedProduct>>(
      context,
      MaterialPageRoute(builder: (_) => const TagProductsScreen()),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _tagged
          ..clear()
          ..addAll(result);
      });
    }
  }

  void _pickLanguage() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < _languages.length; i++)
                ListTile(
                  title: Text(_languages[i]),
                  trailing: i == _languageIndex
                      ? const Icon(Icons.check, color: Colors.indigo)
                      : null,
                  onTap: () => Navigator.pop(ctx, i),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (picked != null) setState(() => _languageIndex = picked);
  }

  @override
  Widget build(BuildContext context) {
    // Color palette
  final Color dividerColor = Colors.grey.shade200;
  final Color switchInactiveColor = Colors.grey.shade300;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text('New Post', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Top: thumbnail + caption
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Video thumbnail
                Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 5, offset: Offset(0, 2))],
                      ),
                      child: _thumbLoading
                          ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                          : (_thumbnailFile != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(7),
                                  child: Image.file(_thumbnailFile!, fit: BoxFit.cover),
                                )
                              : const Icon(Icons.videocam, color: Colors.black54)),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(4)),
                        child: const Icon(Icons.videocam, size: 14, color: Colors.black87),
                      ),
                    )
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _captionController,
                    maxLines: 3,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                    decoration: const InputDecoration(
                      hintText: 'Write a caption...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.only(top: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8,),

          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: const Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _category == null ? 'Select Category' : _category!,
                        style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: _pickCategory,
                ),
                Divider(height: 1, color: dividerColor),
                SwitchListTile(
                  value: _allowComments,
                  onChanged: (v) => setState(() => _allowComments = v),
                  title: const Text('Allow Comments', style: TextStyle(fontWeight: FontWeight.w500)),
                  activeColor: Colors.white,
                  activeTrackColor: Colors.black87,
                  inactiveTrackColor: switchInactiveColor,
                ),
                SwitchListTile(
                  value: _allowDownloads,
                  onChanged: (v) => setState(() => _allowDownloads = v),
                  title: const Text('Allow Downloads', style: TextStyle(fontWeight: FontWeight.w500)),
                  activeColor: Colors.white,
                  activeTrackColor: Colors.black87,
                  inactiveTrackColor: switchInactiveColor,
                ),
                ListTile(
                  title: const Text('Language', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(_languages[_languageIndex]),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LanguageScreen(
                        
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Tag Products', style: TextStyle(fontWeight: FontWeight.w500)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openTagProducts,
                ),
                if (_tagged.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        const Text('Tagged', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('${_tagged.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () async {
                            final result = await Navigator.push<List<TaggedProduct>>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SortTaggedProductsScreen(initial: _tagged),
                              ),
                            );
                            if (result != null) {
                              setState(() {
                                _tagged
                                  ..clear()
                                  ..addAll(result);
                              });
                            }
                          },
                          child: const Text('Sort'),
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      height: 200,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_tagged.length, (i) {
                            final item = _tagged[i];
                            return Container(
                              width: 140,
                              margin: const EdgeInsets.only(right: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          item.imageAsset,
                                          width: 140,
                                          height: 110,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6)],
                                          ),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(12),
                                            onTap: () => setState(() => _tagged.removeAt(i)),
                                            child: const Padding(
                                              padding: EdgeInsets.all(4.0),
                                              child: Icon(Icons.close, size: 16),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      if (item.oldPrice != null) ...[
                                        Text(
                                          '₹${item.oldPrice}',
                                          style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        '₹${item.price}',
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red),
                                      ),
                                      const SizedBox(width: 6),
                                      if (item.discountPercent != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),

                                          child: Text('-${item.discountPercent}%', style: const TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          
        
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric( vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('Share to', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _ShareChip(
                  label: 'Facebook',
                  icon: Icons.facebook,
                  selected: _shareFacebook,
                  onChanged: (v) => setState(() => _shareFacebook = v),
                ),
                const SizedBox(width: 16),
                _ShareChip(
                  label: 'Instagram',
                  icon: Icons.camera_alt,
                  selected: _shareInstagram,
                  onChanged: (v) => setState(() => _shareInstagram = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 50),
          Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _post,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: const StadiumBorder(),
              ),
              child: const Text('Post', style: TextStyle(fontSize: 17,color: Colors.white)),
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

class _ShareChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onChanged;
  const _ShareChip({required this.label, required this.icon, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!selected),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6)],
              border: selected ? Border.all(color: Colors.indigo, width: 2) : null,
            ),
            child: Icon(icon, color: Colors.black87),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.black87)),
        ],
      ),
    );
  }
}