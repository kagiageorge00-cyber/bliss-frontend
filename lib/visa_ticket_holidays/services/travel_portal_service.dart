import 'package:bliss_mobile/visa_ticket_holidays/models/flight_booking_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/holiday_package_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/travel_document_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/visa_application_model.dart';

class TravelPortalService {
  Future<List<VisaApplicationModel>> fetchVisaApplications() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      VisaApplicationModel(
        id: 'VISA-1001',
        applicantName: 'Amina Hassan',
        destinationCountry: 'United Arab Emirates',
        visaType: 'Tourist Visa',
        submittedAt: DateTime(2026, 7, 18),
        status: 'Under Review',
        assignedStaff: 'Grace M.',
        applicationNumber: 'BL-1001',
        expectedCompletionDate: DateTime(2026, 7, 25),
      ),
      VisaApplicationModel(
        id: 'VISA-1002',
        applicantName: 'Daniel Otieno',
        destinationCountry: 'Canada',
        visaType: 'Business Visa',
        submittedAt: DateTime(2026, 7, 20),
        status: 'Documents Pending',
        assignedStaff: 'Seth N.',
        applicationNumber: 'BL-1002',
        expectedCompletionDate: DateTime(2026, 7, 29),
      ),
    ];
  }

  Future<List<FlightBookingModel>> fetchUpcomingFlights() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return [
      FlightBookingModel(
        id: 'FLT-2001',
        airline: 'Emirates',
        flightNumber: 'EK 784',
        departureAirport: 'NBO',
        arrivalAirport: 'DXB',
        departureTime: DateTime(2026, 8, 10, 8, 30),
        arrivalTime: DateTime(2026, 8, 10, 14, 45),
        status: 'Confirmed',
        price: 980.0,
        cabinClass: 'Economy',
      ),
      FlightBookingModel(
        id: 'FLT-2002',
        airline: 'Kenya Airways',
        flightNumber: 'KQ 301',
        departureAirport: 'NBO',
        arrivalAirport: 'LHR',
        departureTime: DateTime(2026, 9, 2, 7, 10),
        arrivalTime: DateTime(2026, 9, 2, 13, 40),
        status: 'Reserved',
        price: 1320.0,
        cabinClass: 'Business',
      ),
    ];
  }

  Future<List<HolidayPackageModel>> fetchHolidayPackages() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      HolidayPackageModel(
        id: 'PKG-3001',
        name: 'Dubai Escape',
        destination: 'Dubai, UAE',
        duration: '6 Nights',
        price: 2480.0,
        category: 'Dubai Tours',
        description: 'Luxury city break with desert safari and premium stays.',
        rating: 4.8,
        includedServices: ['Flights', 'Hotel', 'Airport Transfer', 'Meals'],
      ),
      HolidayPackageModel(
        id: 'PKG-3002',
        name: 'Maasai Mara Adventure',
        destination: 'Kenya',
        duration: '7 Nights',
        price: 1860.0,
        category: 'Kenya Holidays',
        description: 'Private game drives, luxury camp and cultural visits.',
        rating: 4.9,
        includedServices: ['Flights', 'Safari', 'Guide', 'Meals'],
      ),
    ];
  }

  Future<List<TravelDocumentModel>> fetchDocuments() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return [
      TravelDocumentModel(
        id: 'DOC-4001',
        title: 'Passport Copy',
        type: 'Passport',
        uploadedAt: DateTime(2026, 7, 16),
        status: 'Verified',
      ),
      TravelDocumentModel(
        id: 'DOC-4002',
        title: 'E-ticket',
        type: 'Ticket',
        uploadedAt: DateTime(2026, 7, 18),
        status: 'Ready',
      ),
      TravelDocumentModel(
        id: 'DOC-4003',
        title: 'Visa Approval Letter',
        type: 'Visa',
        uploadedAt: DateTime(2026, 7, 19),
        status: 'Pending',
      ),
    ];
  }
}
