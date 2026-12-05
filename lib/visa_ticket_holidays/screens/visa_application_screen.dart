import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/screens/payment_screen.dart';
import 'package:bliss_mobile/visa_ticket_holidays/services/travel_api_service.dart';

class VisaApplicationScreen extends StatefulWidget {
  const VisaApplicationScreen({super.key});

  @override
  State<VisaApplicationScreen> createState() => _VisaApplicationScreenState();
}

class _VisaApplicationScreenState extends State<VisaApplicationScreen> {
  final TravelApiService _api = TravelApiService();
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _passportController = TextEditingController();
  final _nationalityController = TextEditingController();
  final _countryController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _travelPurposeController = TextEditingController();
  final _occupationController = TextEditingController();
  final _employerController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _notesController = TextEditingController();
  final _travelDateController = TextEditingController();
  final _returnDateController = TextEditingController();

  String _selectedVisaType = 'Tourist Visa';
  String _selectedDestination = 'United Arab Emirates';
  bool _loading = false;
  String? _error;

  static const List<String> _visaTypes = [
    'Tourist Visa',
    'Business Visa',
    'Work Visa',
    'Student Visa',
    'Transit Visa',
    'Family Visa',
    'Medical Visa',
    'Permanent Residence',
  ];

  static const List<String> _destinationCountries = [
    'United Arab Emirates',
    'Kenya',
    'Canada',
    'United Kingdom',
    'United States',
    'Australia',
    'Germany',
  ];

  double _calculateVisaFee() {
    final base = {
          'Tourist Visa': 300.0,
          'Business Visa': 420.0,
          'Work Visa': 520.0,
          'Student Visa': 450.0,
          'Transit Visa': 180.0,
          'Family Visa': 380.0,
          'Medical Visa': 550.0,
          'Permanent Residence': 920.0,
        }[_selectedVisaType] ??
        300.0;
    return base;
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

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    final fee = _calculateVisaFee();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await _api.applyVisa(
        fullName: _fullNameController.text.trim(),
        passportNumber: _passportController.text.trim(),
        nationality: _nationalityController.text.trim(),
        countryOfResidence: _countryController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        visaType: _selectedVisaType,
        destinationCountry: _selectedDestination,
        travelPurpose: _travelPurposeController.text.trim(),
        travelDate: _travelDateController.text.trim(),
        returnDate: _returnDateController.text.trim(),
        occupation: _occupationController.text.trim(),
        employer: _employerController.text.trim(),
        emergencyContact: _emergencyContactController.text.trim(),
        notes: _notesController.text.trim(),
        fee: fee,
      );

      final application = response['application'] as Map<String, dynamic>?;
      final bookingId = application?['_id']?.toString() ??
          application?['applicationNumber']?.toString() ??
          'visa-${DateTime.now().millisecondsSinceEpoch}';

      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PaymentScreen(
          bookingId: bookingId,
          bookingType: 'visa',
          amount: fee,
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          title: 'Visa processing fee',
          currency: 'KES',
        ),
      ));
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _passportController.dispose();
    _nationalityController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _travelPurposeController.dispose();
    _occupationController.dispose();
    _employerController.dispose();
    _emergencyContactController.dispose();
    _notesController.dispose();
    _travelDateController.dispose();
    _returnDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Visa application')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Visa application',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
                'Submit your visa application and pay the processing fee securely.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(labelText: 'Full Name'),
              validator: (value) => value?.trim().isEmpty == true
                  ? 'Full name is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passportController,
              decoration: const InputDecoration(labelText: 'Passport Number'),
              validator: (value) => value?.trim().isEmpty == true
                  ? 'Passport number is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nationalityController,
              decoration: const InputDecoration(labelText: 'Nationality'),
              validator: (value) => value?.trim().isEmpty == true
                  ? 'Nationality is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _countryController,
              decoration:
                  const InputDecoration(labelText: 'Country of Residence'),
              validator: (value) => value?.trim().isEmpty == true
                  ? 'Country of residence is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              validator: (value) => value?.trim().isEmpty == true
                  ? 'Phone number is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (value) {
                if (value?.trim().isEmpty == true) return 'Email is required';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+ ')
                    .hasMatch(value!.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedDestination,
              decoration:
                  const InputDecoration(labelText: 'Destination Country'),
              items: _destinationCountries
                  .map((country) =>
                      DropdownMenuItem(value: country, child: Text(country)))
                  .toList(),
              onChanged: (value) => setState(
                  () => _selectedDestination = value ?? _selectedDestination),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedVisaType,
              decoration: const InputDecoration(labelText: 'Visa Type'),
              items: _visaTypes
                  .map((type) =>
                      DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (value) => setState(
                  () => _selectedVisaType = value ?? _selectedVisaType),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _travelPurposeController,
              decoration: const InputDecoration(labelText: 'Travel Purpose'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _travelDateController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Travel Date'),
              onTap: () => _pickDate(_travelDateController),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _returnDateController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Return Date'),
              onTap: () => _pickDate(_returnDateController),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _occupationController,
              decoration: const InputDecoration(labelText: 'Occupation'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _employerController,
              decoration: const InputDecoration(labelText: 'Employer'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyContactController,
              decoration: const InputDecoration(labelText: 'Emergency Contact'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Additional Notes'),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                title: const Text('Processing fee'),
                subtitle: Text('KES ${_calculateVisaFee().toStringAsFixed(2)}'),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _submitApplication,
              child:
                  Text(_loading ? 'Submitting...' : 'Submit application & pay'),
            ),
            const SizedBox(height: 24),
            const Text('Required documents:'),
            const SizedBox(height: 8),
            const Text(
                'Passport, Passport photo, National ID, Bank statements, Insurance, Flight/reservation proofs.'),
          ],
        ),
      ),
    );
  }
}
