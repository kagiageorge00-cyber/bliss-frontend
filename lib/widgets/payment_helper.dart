import 'package:flutter/material.dart';
import 'dart:math';
import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';

/// Shows a unified payment dialog (MPESA / Flutterwave / PayPal) for generic payments.
Future<bool> showUnifiedPaymentDialog(
  BuildContext context, {
  required String payerName,
  required String payerPhone,
  required double amount,
  required String title,
  String? associatedId,
}) async {
  final TextEditingController fullNameCtrl = TextEditingController(text: payerName);
  final TextEditingController phoneCtrl = TextEditingController(text: payerPhone);
  final TextEditingController mpesaCodeCtrl = TextEditingController();

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      bool processing = false;
      String? error;
      return StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pay to M-PESA number 0798242350',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextField(
                  controller: fullNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile number',
                    hintText: '07XXXXXXXX',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: mpesaCodeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'M-PESA code',
                    hintText: 'Enter the transaction code',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please send KES ${amount.toStringAsFixed(0)} to 0798242350, then enter the confirmation details above.',
                  style: const TextStyle(fontSize: 13),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: Colors.red))
                ]
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: processing
                  ? null
                  : () async {
                      setState(() {
                        processing = true;
                        error = null;
                      });

                      final fullName = fullNameCtrl.text.trim();
                      final phone = phoneCtrl.text.trim();
                      final mpesaCode = mpesaCodeCtrl.text.trim();

                      if (fullName.isEmpty || phone.isEmpty || mpesaCode.isEmpty) {
                        setState(() {
                          processing = false;
                          error = 'Please enter full name, mobile number and M-PESA code.';
                        });
                        return;
                      }

                      final id = associatedId ??
                          'P${100000 + Random().nextInt(899999)}';

                      await FirebaseFirestore.instance
                          .collection('payments')
                          .add({
                        'payerId': id,
                        'payerName': fullName,
                        'amount': amount,
                        'paymentMethod': 'mpesa',
                        'transactionId': mpesaCode,
                        'confirmationMessage': 'M-PESA code: $mpesaCode | Phone: $phone',
                        'status': 'verified',
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      Navigator.of(context).pop(true);
                      return;
                    },
              child: processing
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator())
                  : const Text('Proceed'),
            )
          ],
        );
      });
    },
  );

  return result ?? false;
}
