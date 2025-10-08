class VendorShow {
  final String id;
  final String title;
  final String description;
  final DateTime scheduledTime;
  final String thumbnailUrl;
  final String status; // 'live', 'upcoming', 'replay'

  VendorShow({
    required this.id,
    required this.title,
    required this.description,
    required this.scheduledTime,
    required this.thumbnailUrl,
    required this.status,
  });

  factory VendorShow.fromJson(Map<String, dynamic> json) {
    return VendorShow(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      thumbnailUrl: json['thumbnailUrl'] as String,
      status: json['status'] as String,
    );
  }
}