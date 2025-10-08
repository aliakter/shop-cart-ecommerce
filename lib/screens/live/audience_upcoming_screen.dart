import 'package:flutter/material.dart';

class AudienceUpcomingScreen extends StatelessWidget {
  const AudienceUpcomingScreen({super.key, required this.title, required this.imageUrl, this.scheduledLabel = 'Scheduled', this.storeName, this.storeAvatarAsset = 'assets/images/cloth_logo.webp'});

  final String title;
  final String imageUrl;
  final String scheduledLabel;
  final String? storeName;
  final String storeAvatarAsset;

  String _normalized(String p) => p.startsWith('assets/') ? p : 'assets/' + p;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              _normalized(imageUrl),
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: Colors.black54, alignment: Alignment.center, child: const Icon(Icons.image, color: Colors.white38, size: 48)),
            ),
          ),
          // Dark scrim
          Positioned.fill(child: Container(color: Colors.black26)),

          // Header
          Positioned(
            left: 12,
            right: 12,
            top: top + 8,
            child: Row(
              children: [
                _roundIconButton(context, Icons.arrow_back, () => Navigator.pop(context)),
                const SizedBox(width: 8),
                CircleAvatar(radius: 14, backgroundImage: AssetImage(storeAvatarAsset)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    storeName ?? title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                ),
                 const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: Colors.yellow.shade700, borderRadius: BorderRadius.circular(16)),
                  child: const Text('Follow', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
          ),

          // Center clock icon (upcoming)
          const Positioned.fill(
            child: Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                child: Icon(Icons.schedule, color: Colors.black, size: 28),
              ),
            ),
          ),
          // Time tag bottom-left
          Positioned(
            left: 12,
            bottom: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(16)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(scheduledLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}
