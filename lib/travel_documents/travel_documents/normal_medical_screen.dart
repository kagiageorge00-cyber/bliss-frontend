import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:bliss_mobile/widgets/logo.dart';
import '../../widgets/payment_helper.dart';
import 'package:bliss_mobile/screens/widgets/file_upload_tile.dart';

class NormalMedicalScreen extends StatefulWidget {
  static const routeName = '/normalMedical';

  const NormalMedicalScreen({super.key});

  @override
  State<NormalMedicalScreen> createState() => _NormalMedicalScreenState();
}

class _NormalMedicalScreenState extends State<NormalMedicalScreen> {
  File? idFile;
  final TextEditingController mobileController = TextEditingController();
  String status = 'Draft';

  String? selectedBranch;
  String? bookingId;
  DateTime? bookedDate;
  TimeOfDay? bookedTime;

  void _onFilePicked(File? f) {
    setState(() => idFile = f);
  }

  Future<void> _payAndBook() async {
    if (idFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please upload your National ID / Passport")),
      );
      return;
    }

    String phone = mobileController.text.trim();
    if (phone.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid mobile number")),
      );
      return;
    }

    // Convert 07XXXXXXXX -> 2547XXXXXXXX
    if (phone.startsWith("0")) phone = "254${phone.substring(1)}";

    setState(() => status = "Waiting for payment...");

    final ok = await showUnifiedPaymentDialog(
      context,
      payerName: 'Applicant',
      payerPhone: mobileController.text.trim(),
      amount: 7500.0,
      title: 'Normal Medical Payment',
    );

    if (ok) {
      _generateBookingSlip();
      _showBranchSelectionDialog();
      setState(() => status = "Payment received • Booking generated");
    } else {
      setState(() => status = "Payment failed or cancelled");
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment not completed.")));
    }
  }

  void _generateBookingSlip() {
    final rand = Random();
    bookingId = "MED${rand.nextInt(99999) + 10000}";
    final now = DateTime.now();
    bookedDate = now.add(const Duration(days: 1));
    bookedTime = const TimeOfDay(hour: 10, minute: 0);
  }

  void _showBranchSelectionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Medical Branch'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              value: 'Nairobi',
              groupValue: selectedBranch,
              title: const Text('Nairobi'),
              onChanged: (v) => setState(() => selectedBranch = v),
            ),
            RadioListTile<String>(
              value: 'Eldoret',
              groupValue: selectedBranch,
              title: const Text('Eldoret'),
              onChanged: (v) => setState(() => selectedBranch = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: selectedBranch == null
                ? null
                : () {
                    Navigator.of(ctx).pop();
                    _showBookingSlip();
                  },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showBookingSlip() {
    final dateStr =
        "${bookedDate!.day}/${bookedDate!.month}/${bookedDate!.year}";
    final timeStr = bookedTime!.format(context);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Medical Booking Slip'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Booking ID: $bookingId'),
            Text('Branch: $selectedBranch'),
            Text('Date: $dateStr'),
            Text('Time: $timeStr'),
            const SizedBox(height: 8),
            const Text(
              'Please bring your ID and this booking slip to the medical branch.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _statusChip() {
    final color = status.contains("Payment") ? Colors.green : Colors.orange;
    return Chip(label: Text(status), backgroundColor: color.withOpacity(0.12));
  }

  @override
  void dispose() {
    mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Logo(height: 56, width: 56),
            SizedBox(width: 8),
            Text('Normal Medical Booking'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _statusChip(),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  FileUploadTile(
                    title: 'National ID / Passport',
                    hint: 'Upload your ID or Passport',
                    onFilePicked: _onFilePicked,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mobileController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Mobile number',
                      hintText: '07XXXXXXXX',
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.white,
                      border: const OutlineInputBorder(),
                    ),
                    style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color ??
                            Colors.black87,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _payAndBook,
                    child: const Text('Pay & Book Medical (KES 7,500)'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
