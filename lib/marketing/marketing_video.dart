class MarketingVideo {
  const MarketingVideo({
    required this.id,
    required this.audience,
    required this.title,
    required this.videoUrl,
    required this.order,
    this.isActive = true,
  });

  final String id;
  final String audience;
  final String title;
  final String videoUrl;
  final int order;
  final bool isActive;

  factory MarketingVideo.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final audience = json['audience']?.toString();
    final title = json['title']?.toString();
    final videoUrl = json['videoUrl']?.toString();
    if (id == null ||
        audience == null ||
        title == null ||
        videoUrl == null ||
        id.isEmpty ||
        videoUrl.isEmpty) {
      throw const FormatException('Marketing video response is incomplete.');
    }

    return MarketingVideo(
      id: id,
      audience: audience,
      title: title,
      videoUrl: videoUrl,
      order: (json['order'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
