class Replay {
  final String title;
  final String duration;
  final String imageUrl;

  Replay({required this.title, required this.duration, required this.imageUrl});

  factory Replay.fromJson(Map<String, dynamic> json) {
    return Replay(
      title: json['title'] as String,
      duration: json['duration'] as String,
      imageUrl: json['image_url'] as String,
    );
  }
}