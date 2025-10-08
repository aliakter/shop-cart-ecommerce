// models/live_stream.dart
class LiveStream {
  final String streamID; // Add this field
  final String title;
  final String imageUrl;
  final int viewers;
  final String? duration; // Optional, for replays

  LiveStream({
    required this.streamID,
    required this.title,
    required this.imageUrl,
    required this.viewers,
    this.duration,
  });

  // Optional: Add fromJson or toJson if using JSON serialization
  factory LiveStream.fromJson(Map<String, dynamic> json) {
    return LiveStream(
      streamID: json['streamID'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      viewers: json['viewers'] as int,
      duration: json['duration'] as String?,
    );
  }
}
