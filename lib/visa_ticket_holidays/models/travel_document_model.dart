class TravelDocumentModel {
  const TravelDocumentModel({
    required this.id,
    required this.title,
    required this.type,
    required this.uploadedAt,
    required this.status,
  });

  final String id;
  final String title;
  final String type;
  final DateTime uploadedAt;
  final String status;
}
