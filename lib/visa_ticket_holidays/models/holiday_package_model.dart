class HolidayPackageModel {
  const HolidayPackageModel({
    required this.id,
    required this.name,
    required this.destination,
    required this.duration,
    required this.price,
    required this.category,
    required this.description,
    required this.rating,
    required this.includedServices,
  });

  final String id;
  final String name;
  final String destination;
  final String duration;
  final double price;
  final String category;
  final String description;
  final double rating;
  final List<String> includedServices;
}
