import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:bliss_mobile/config/app_config.dart';
import 'package:bliss_mobile/services/auth_service.dart';
import 'package:bliss_mobile/theme.dart';

class OfficeAppointmentBookingScreen extends StatefulWidget {
  const OfficeAppointmentBookingScreen({
    super.key,
    this.relatedJobTitle,
    this.initialPurpose,
  });

  final String? relatedJobTitle;
  final String? initialPurpose;

  @override
  State<OfficeAppointmentBookingScreen> createState() =>
      _OfficeAppointmentBookingScreenState();
}

class _OfficeAppointmentBookingScreenState
    extends State<OfficeAppointmentBookingScreen> {
  bool _hasInitializedPurpose = false;
  final _formKey = GlobalKey<FormState>();
  final _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();

  String _department = 'General';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitializedPurpose) {
      final routeArgs =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final purpose = widget.initialPurpose ??
          routeArgs?['purpose']?.toString() ??
          (widget.relatedJobTitle != null
              ? 'Discuss application for ${widget.relatedJobTitle}'
              : null);
      if (purpose != null && _purposeController.text.isEmpty) {
        _purposeController.text = purpose;
      }
      _hasInitializedPurpose = true;
    }
  }

  static const List<String> _departments = [
    'General',
    'Finance',
    'HR',
    'IT',
    'Travel',
    'Support',
    'Marketing',
  ];

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null || _selectedTime == null) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(
            content:
                Text('Please select a date and time for the appointment.')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final messenger = ScaffoldMessenger.of(context);

    try {
      final user = await _authService.getCurrentUserAsync();
      final bookingData = {
        'userId': user?.uid ?? '',
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'department': _department,
        'purpose': _purposeController.text.trim(),
        'appointmentDate': DateFormat('yyyy-MM-dd').format(_selectedDate!),
        'appointmentTime': _selectedTime!.format(context),
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Send booking to backend API (preferred) and fallback to Firestore if backend fails
      final payload = {
        'fullName': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'department': _department,
        'purpose': _purposeController.text.trim(),
        'preferredDate': DateFormat('yyyy-MM-dd').format(_selectedDate!),
        'preferredTime': _selectedTime!.format(context),
      };

      final uri =
          Uri.parse('${AppConfig.backendUrl}/api/office-visit-bookings');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
              content: Text('Office appointment booked successfully.')),
        );
      } else {
        // backend failed — fall back to writing to Firestore so booking isn't lost
        await _firestore.collection('office_appointments').add(bookingData);
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
              content: Text(
                  'Booked locally; backend returned ${response.statusCode}')),
        );
      }

      _formKey.currentState?.reset();
      setState(() {
        _department = 'General';
        _selectedDate = null;
        _selectedTime = null;
      });
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = theme.colorScheme.surface;
    final cardColor = theme.cardColor;
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Office Appointment Booking'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          BrandColors.green.withValues(alpha: 0.18),
                          BrandColors.blue.withValues(alpha: 0.12)
                        ]
                      : [
                          BrandColors.green.withValues(alpha: 0.15),
                          BrandColors.blue.withValues(alpha: 0.08)
                        ],
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Book Office Time',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : BrandColors.darkBackground,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose your department, time slot, and purpose so we can serve you faster.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: cardColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'Full Name',
                        icon: Icons.person,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your email';
                          }
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+')
                              .hasMatch(value.trim())) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _phoneController,
                        label: 'Phone Number',
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: _department,
                        items: _departments
                            .map((department) => DropdownMenuItem(
                                  value: department,
                                  child: Text(department),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _department = value;
                            });
                          }
                        },
                        decoration: const InputDecoration(
                          labelText: 'Department',
                          prefixIcon: Icon(Icons.account_tree),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _purposeController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Meeting Purpose',
                          alignLabelWithHint: true,
                          prefixIcon: Icon(Icons.edit_note),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Describe the meeting purpose';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: BrandColors.green
                                        .withValues(alpha: 0.7)),
                              ),
                              onPressed: _pickDate,
                              child: Text(
                                _selectedDate == null
                                    ? 'Select Date'
                                    : DateFormat('EEE, MMM d, yyyy')
                                        .format(_selectedDate!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                    color: BrandColors.blue
                                        .withValues(alpha: 0.7)),
                              ),
                              onPressed: _pickTime,
                              child: Text(
                                _selectedTime == null
                                    ? 'Select Time'
                                    : _selectedTime!.format(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _isSubmitting
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: BrandColors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                              ),
                              onPressed: _submitBooking,
                              child: const Text('Book Appointment'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      validator: validator,
    );
  }
}
