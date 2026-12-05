import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/payment_screen.dart';
import 'package:bliss_mobile/visa_ticket_holidays/services/travel_api_service.dart';

class HolidayPackageScreen extends StatefulWidget {
  const HolidayPackageScreen({super.key});

  @override
  State<HolidayPackageScreen> createState() => _HolidayPackageScreenState();
}

class _HolidayPackageScreenState extends State<HolidayPackageScreen> {
  final TravelApiService _api = TravelApiService();
  bool _loading = true;
  bool _booking = false;
  List<dynamic> _packages = [];
  String? _selectedDate;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _api.fetchHolidayPackages();
      setState(() {
        _packages = response['holidays'] as List<dynamic>? ?? [];
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _bookPackage(Map<String, dynamic> holiday) async {
    if (_selectedDate == null || _selectedDate!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select a travel date before booking.')),
      );
      return;
    }

    setState(() => _booking = true);
    try {
      final booking = await _api.createHolidayBooking(
        userId: 'demo-user',
        packageName: holiday['name']?.toString() ?? 'Holiday package',
        destination: holiday['destination']?.toString() ?? 'Unknown',
        travelDate: _selectedDate!,
        amount: double.tryParse(holiday['price']?.toString() ?? '0') ?? 0,
        currency: 'KES',
      );

      final bookingData = booking['booking'] as Map<String, dynamic>?;
      if (bookingData == null) throw Exception('Invalid booking response');

      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PaymentScreen(
          bookingId: bookingData['_id']?.toString() ??
              holiday['id']?.toString() ??
              'holiday-booking',
          bookingType: 'holiday',
          amount:
              double.tryParse(bookingData['amount']?.toString() ?? '0') ?? 0,
          email: 'traveller@blissconnect.com',
          phoneNumber: '+254700000000',
          title: '${holiday['name']} booking payment',
          currency: bookingData['currency']?.toString() ?? 'KES',
        ),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        _selectedDate = selected.toIso8601String().split('T').first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Holiday packages')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.date_range),
                    label: Text(_selectedDate == null
                        ? 'Select travel date'
                        : 'Date: $_selectedDate'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Expanded(
                  child: Center(
                      child: Text(_error!,
                          style: const TextStyle(color: Colors.red))))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _packages.length,
                  itemBuilder: (context, index) {
                    final holiday =
                        Map<String, dynamic>.from(_packages[index] ?? {});
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                holiday['name']?.toString() ??
                                    'Holiday package',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(
                                '${holiday['destination'] ?? ''} • ${holiday['price'] != null ? 'KES ${holiday['price']}' : ''}'),
                            const SizedBox(height: 6),
                            Text(holiday['description']?.toString() ??
                                'Vacation package details'),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: _booking
                                      ? null
                                      : () => _bookPackage(holiday),
                                  child: Text(
                                      _booking ? 'Booking...' : 'Book package'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
