import 'package:flutter/material.dart';
import 'package:bliss_mobile/visa_ticket_holidays/services/travel_api_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen(
      {super.key,
      required this.bookingId,
      required this.bookingType,
      required this.amount,
      required this.email,
      required this.phoneNumber,
      required this.title,
      required this.currency});

  final String bookingId;
  final String bookingType;
  final double amount;
  final String email;
  final String phoneNumber;
  final String title;
  final String currency;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TravelApiService _apiService = TravelApiService();
  bool _isLoading = false;
  bool _bookingConditionsReviewed = false;

  Future<void> _payWithCard() async {
    setState(() => _isLoading = true);
    try {
      final result = await _apiService.startPayment(
        amount: widget.amount,
        currency: widget.currency,
        email: widget.email,
        phoneNumber: widget.phoneNumber,
        bookingId: widget.bookingId,
        bookingType: widget.bookingType,
        title: widget.title,
        bookingConditionsReviewed: _bookingConditionsReviewed,
      );

      final checkoutUrl = result['checkout']?['checkoutUrl']?.toString();
      if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
        await launchUrl(Uri.parse(checkoutUrl));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Secure payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(
                'Pay securely with card, Mastercard, or debit card through IntaSend.'),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                title: const Text('Amount due'),
                subtitle: Text(
                    '${widget.currency} ${widget.amount.toStringAsFixed(2)}'),
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _bookingConditionsReviewed,
              onChanged: _isLoading
                  ? null
                  : (value) => setState(
                        () => _bookingConditionsReviewed = value == true,
                      ),
              title: const Text(
                'I have reviewed the cancellation and refund conditions in my written quote and understand this payment does not confirm the booking. Written supplier confirmation is still required.',
              ),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const Text(
              'If you have not received a written quote with those conditions, contact Bliss before paying.',
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                title: const Text('Accepted methods'),
                subtitle:
                    const Text('Mastercard • Debit card • International cards'),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading || !_bookingConditionsReviewed
                    ? null
                    : _payWithCard,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.payment),
                label: Text(_isLoading ? 'Redirecting...' : 'Pay now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
