class TicketModel {
  final String id;
  final String employerId;
  final String candidateId;
  final String airline;
  final String flightNumber;
  final String departureAirport;
  final String arrivalAirport;
  final DateTime departureDate;
  final String departureTime;
  final String ticketPdfUrl;
  final String boardingPassUrl;
  final String status; // uploaded, confirmed, boarded, travelled
  final DateTime uploadedAt;
  final DateTime? confirmedAt;

  TicketModel({
    required this.id,
    required this.employerId,
    required this.candidateId,
    required this.airline,
    required this.flightNumber,
    required this.departureAirport,
    required this.arrivalAirport,
    required this.departureDate,
    required this.departureTime,
    required this.ticketPdfUrl,
    required this.boardingPassUrl,
    required this.status,
    required this.uploadedAt,
    this.confirmedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerId': employerId,
        'candidateId': candidateId,
        'airline': airline,
        'flightNumber': flightNumber,
        'departureAirport': departureAirport,
        'arrivalAirport': arrivalAirport,
        'departureDate': departureDate.toIso8601String(),
        'departureTime': departureTime,
        'ticketPdfUrl': ticketPdfUrl,
        'boardingPassUrl': boardingPassUrl,
        'status': status,
        'uploadedAt': uploadedAt.toIso8601String(),
        'confirmedAt': confirmedAt?.toIso8601String(),
      };

  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
        id: json['id'] ?? json['_id'] ?? '',
        employerId: json['employerId'] ?? '',
        candidateId: json['candidateId'] ?? '',
        airline: json['airline'] ?? '',
        flightNumber: json['flightNumber'] ?? '',
        departureAirport: json['departureAirport'] ?? '',
        arrivalAirport: json['arrivalAirport'] ?? '',
        departureDate: json['departureDate'] != null
            ? DateTime.parse(json['departureDate'] as String)
            : DateTime.now(),
        departureTime: json['departureTime'] ?? '',
        ticketPdfUrl: json['ticketPdfUrl'] ?? '',
        boardingPassUrl: json['boardingPassUrl'] ?? '',
        status: json['status'] ?? 'uploaded',
        uploadedAt: json['uploadedAt'] != null
            ? DateTime.parse(json['uploadedAt'] as String)
            : DateTime.now(),
        confirmedAt: json['confirmedAt'] != null
            ? DateTime.parse(json['confirmedAt'] as String)
            : null,
      );

  TicketModel copyWith({
    String? id,
    String? employerId,
    String? candidateId,
    String? airline,
    String? flightNumber,
    String? departureAirport,
    String? arrivalAirport,
    DateTime? departureDate,
    String? departureTime,
    String? ticketPdfUrl,
    String? boardingPassUrl,
    String? status,
    DateTime? uploadedAt,
    DateTime? confirmedAt,
  }) =>
      TicketModel(
        id: id ?? this.id,
        employerId: employerId ?? this.employerId,
        candidateId: candidateId ?? this.candidateId,
        airline: airline ?? this.airline,
        flightNumber: flightNumber ?? this.flightNumber,
        departureAirport: departureAirport ?? this.departureAirport,
        arrivalAirport: arrivalAirport ?? this.arrivalAirport,
        departureDate: departureDate ?? this.departureDate,
        departureTime: departureTime ?? this.departureTime,
        ticketPdfUrl: ticketPdfUrl ?? this.ticketPdfUrl,
        boardingPassUrl: boardingPassUrl ?? this.boardingPassUrl,
        status: status ?? this.status,
        uploadedAt: uploadedAt ?? this.uploadedAt,
        confirmedAt: confirmedAt ?? this.confirmedAt,
      );

  @override
  String toString() => 'TicketModel(id: $id, status: $status)';
}
