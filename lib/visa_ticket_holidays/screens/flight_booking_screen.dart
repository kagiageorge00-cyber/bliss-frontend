import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/payment_screen.dart';
import 'package:bliss_mobile/visa_ticket_holidays/services/travel_api_service.dart';

class FlightBookingScreen extends StatefulWidget {
  const FlightBookingScreen({super.key});

  @override
  State<FlightBookingScreen> createState() => _FlightBookingScreenState();
}

class _FlightBookingScreenState extends State<FlightBookingScreen> {
  final TravelApiService _api = TravelApiService();
  final originController = TextEditingController(text: 'NBO');
  final destinationController = TextEditingController(text: 'DXB');
  final departureController = TextEditingController();
  final returnController = TextEditingController();
  final adultsController = TextEditingController(text: '1');

  bool _loading = false;
  List<dynamic> _results = [];
  String? _error;

  @override
  void dispose() {
    originController.dispose();
    destinationController.dispose();
    departureController.dispose();
    returnController.dispose();
    adultsController.dispose();
    super.dispose();
  }

  Future<void> _searchFlights() async {
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
    });

    try {
      final response = await _api.searchFlights(
        origin: originController.text.trim(),
        destination: destinationController.text.trim(),
        departureDate: departureController.text.trim(),
        adults: int.tryParse(adultsController.text.trim()) ?? 1,
        travelClass: 'ECONOMY',
        returnDate: returnController.text.trim().isEmpty
            ? null
            : returnController.text.trim(),
      );
      setState(() {
        _results = List<dynamic>.from(response['flights'] ?? []);
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _bookOffer(Map<String, dynamic> offer) async {
    final bookingReference = 'FLT-${DateTime.now().millisecondsSinceEpoch}';
    final basePrice = double.tryParse(offer['price']?.toString() ?? '0') ?? 0;
    try {
      final booking = await _api.createFlightBooking(
        bookingReference: bookingReference,
        airline: offer['airline']?.toString() ?? 'Unknown',
        userId: 'demo-user',
        amount: basePrice,
        currency: offer['currency']?.toString() ?? 'USD',
        bookingType: 'flight',
        metadata: {'offer': offer},
      );

      final bookingData = booking['booking'] as Map<String, dynamic>?;
      if (bookingData == null) {
        throw Exception('Invalid booking response');
      }

      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PaymentScreen(
          bookingId: bookingData['_id']?.toString() ?? bookingReference,
          bookingType: 'flight',
          amount: double.tryParse(bookingData['amount']?.toString() ?? '0') ??
              basePrice,
          email: 'traveller@blissconnect.com',
          phoneNumber: '+254700000000',
          title: 'Flight booking payment',
          currency: bookingData['currency']?.toString() ??
              offer['currency']?.toString() ??
              'KES',
        ),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      controller.text = selected.toIso8601String().split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flight booking')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Text('Search flights',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: originController,
                    decoration:
                        const InputDecoration(labelText: 'Origin airport code'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: destinationController,
                    decoration: const InputDecoration(
                        labelText: 'Destination airport code'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: departureController,
                    readOnly: true,
                    decoration:
                        const InputDecoration(labelText: 'Departure date'),
                    onTap: () => _pickDate(departureController),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: returnController,
                    readOnly: true,
                    decoration: const InputDecoration(
                        labelText: 'Return date (optional)'),
                    onTap: () => _pickDate(returnController),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: adultsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Passengers'),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : _searchFlights,
                    icon: const Icon(Icons.search),
                    label: Text(_loading ? 'Searching...' : 'Search flights'),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!,
                          style: const TextStyle(color: Colors.red)),
                    ),
                  if (_results.isEmpty && !_loading)
                    const Text(
                        'Search for flights and book directly from the results.'),
                  if (_results.isNotEmpty)
                    ..._results.map((offer) {
                      final margin = offer['margin'] ?? {};
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${offer['airline']} • ${offer['flightNumber']}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(
                                  '${offer['origin']} → ${offer['destination']}'),
                              const SizedBox(height: 4),
                              Text(
                                  'Base price: ${offer['currency']} ${offer['price']}'),
                              Text(
                                  'Final price: ${offer['currency']} ${margin['finalAmount'] ?? offer['price']}'),
                              Text(
                                  'Includes ${margin['marginPercentage']}% margin'),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  ElevatedButton(
                                    onPressed: () => _bookOffer(
                                        Map<String, dynamic>.from(offer)),
                                    child: const Text('Book flight'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
