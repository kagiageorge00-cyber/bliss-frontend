class FlightBookingModel {
  const FlightBookingModel({
    required this.id,
    required this.airline,
    required this.flightNumber,
    required this.departureAirport,
    required this.arrivalAirport,
    required this.departureTime,
    required this.arrivalTime,
    required this.status,
    required this.price,
    required this.cabinClass,
  });

  final String id;
  final String airline;
  final String flightNumber;
  final String departureAirport;
  final String arrivalAirport;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final String status;
  final double price;
  final String cabinClass;
}
