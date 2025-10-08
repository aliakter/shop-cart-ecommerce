class Upcoming {
  final String title;
  final String imageUrl;
  final String scheduledTime; // human-friendly time label, e.g., 'Today 7:30 PM'

  Upcoming({required this.title, required this.imageUrl, required this.scheduledTime});

  factory Upcoming.fromJson(Map<String, dynamic> json) {
    return Upcoming(
      title: json['title'] as String,
      imageUrl: json['image_url'] as String,
      scheduledTime: json['scheduled_time'] as String,
    );
  }
}