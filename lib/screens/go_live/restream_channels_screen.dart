/*import 'package:flutter/material.dart';

class RestreamChannelsScreen extends StatefulWidget {
  @override
  _RestreamChannelsScreenState createState() => _RestreamChannelsScreenState();
}

class _RestreamChannelsScreenState extends State<RestreamChannelsScreen> {
  bool _youtubeEnabled = false;
  bool _twitchEnabled = false;
  bool _instagramEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Restream Channels'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // YouTube Option
            _buildPlatformTile(
              platform: 'YouTube',
              enabled: _youtubeEnabled,
              onChanged: (value) => setState(() => _youtubeEnabled = value!),
            ),
            
            // Twitch Option
            _buildPlatformTile(
              platform: 'Twitch',
              enabled: _twitchEnabled,
              onChanged: (value) => setState(() => _twitchEnabled = value!),
            ),
            
            // Instagram Option
            _buildPlatformTile(
              platform: 'Instagram',
              enabled: _instagramEnabled,
              onChanged: (value) => setState(() => _instagramEnabled = value!),
            ),
            
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Confirm'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformTile({
    required String platform,
    required bool enabled,
    required Function(bool?) onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Switch Button
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: enabled,
              onChanged: onChanged,
              activeColor: Colors.black,
            ),
          ),
          SizedBox(width: 12),
          // Platform Name
          Expanded(
            child: Opacity(
              opacity: enabled ? 1.0 : 0.5,
              child: Text(
                'Stream on $platform',
                style: TextStyle(
                  fontSize: 16,
                  color: enabled ? Colors.black : Colors.grey[600],
                ),
              ),
            ),
          ),
          // Forward Icon (always visible but with opacity)
          Opacity(
            opacity: enabled ? 1.0 : 0.5,
            child: Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: enabled ? Colors.black : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}*/import 'package:flutter/material.dart';

class ReStreamChannelsScreen extends StatefulWidget {
  const ReStreamChannelsScreen({super.key});

  @override
  ReStreamChannelsScreenState createState() => ReStreamChannelsScreenState();
}

class ReStreamChannelsScreenState extends State<ReStreamChannelsScreen> {
  bool _youtubeEnabled = false;
  bool _twitchEnabled = false;
  bool _instagramEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Restream Channels'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlatformTile(
              platform: 'YouTube',
              enabled: _youtubeEnabled,
              onChanged: (value) => setState(() => _youtubeEnabled = value!),
              onForwardTap: _youtubeEnabled ? () => _navigateToPlatformScreen(context, 'YouTube') : null,
            ),
            
            _buildPlatformTile(
              platform: 'Twitch',
              enabled: _twitchEnabled,
              onChanged: (value) => setState(() => _twitchEnabled = value!),
              onForwardTap: _twitchEnabled ? () => _navigateToPlatformScreen(context, 'Twitch') : null,
            ),
            
            _buildPlatformTile(
              platform: 'Instagram',
              enabled: _instagramEnabled,
              onChanged: (value) => setState(() => _instagramEnabled = value!),
              onForwardTap: _instagramEnabled ? () => _navigateToPlatformScreen(context, 'Instagram') : null,
            ),
            
            Spacer(),
            Center(
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: Text('Confirm'),
              ),
            ),
            SizedBox(height: 20),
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

  Widget _buildPlatformTile({
    required String platform,
    required bool enabled,
    required Function(bool?) onChanged,
    required VoidCallback? onForwardTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Transform.scale(
                scale: 0.8,
                child: Switch(
                  value: enabled,
                  onChanged: onChanged,
                  activeColor: Colors.black,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Opacity(
                  opacity: enabled ? 1.0 : 0.5,
                  child: Text(
                    'Stream on $platform',
                    style: TextStyle(
                      fontSize: 16,
                      color: enabled ? Colors.black : Colors.grey[600],
                    ),
                  ),
                ),
              ),
              Opacity(
                opacity: enabled ? 1.0 : 0.5,
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios, size: 16),
                  color: enabled ? Colors.black : Colors.grey[600],
                  onPressed: onForwardTap,
                ),
              ),
            ],
          ),
          if (enabled) Divider(height: 1, thickness: 1),
        ],
      ),
    );
  }
}

class PlatformStreamScreen extends StatefulWidget {
  final String platform;

  const PlatformStreamScreen({super.key, required this.platform});

  @override
  PlatformStreamScreenState createState() => PlatformStreamScreenState();
}

class PlatformStreamScreenState extends State<PlatformStreamScreen> {
  bool _streamEnabled = false;
  String _rtmpUrl = '';
  String _streamKey = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.platform} Stream'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text('www.${widget.platform.toLowerCase()}.com/', style: TextStyle(fontSize: 16)),
            SizedBox(height: 8),
            Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Switch(
                    value: _streamEnabled,
                    onChanged: (value) => setState(() => _streamEnabled = value!),
                    activeColor: Colors.black,
                  ),
                ),
                SizedBox(width: 8),
                Text('Enable stream on ${widget.platform}'),
              ],
            ),
            if (_streamEnabled) ...[
              SizedBox(height: 16),
              Text('RTMP URL', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(
                decoration: InputDecoration(hintText: 'Enter RTMP url'),
                onChanged: (value) => _rtmpUrl = value,
              ),
              SizedBox(height: 16),
              Text('Stream Key', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(
                decoration: InputDecoration(hintText: 'Enter Stream key'),
                onChanged: (value) => _streamKey = value,
              ),
              SizedBox(height: 8),
              Text('You have to enter the ${widget.platform} strc. "Click here to know more"',
                  style: TextStyle(color: Colors.blue)),
              Spacer(),

              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                      onPressed: () {
                        // Save the stream configuration
                        Navigator.pop(context);
                      },
                      child: Text('Save'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      ),
                    ),
              ),
             ],
          ],
        ),
      ),
    );
  }
}