import 'package:flutter/material.dart';
import '../services/ticket_service.dart';

class FlightTicketsScreen extends StatefulWidget {
  const FlightTicketsScreen({super.key});

  @override
  State<FlightTicketsScreen> createState() => _FlightTicketsScreenState();
}

class _FlightTicketsScreenState extends State<FlightTicketsScreen> {
  final TicketService _ticketService = TicketService();
  final List<Map<String, dynamic>> _tickets = [];
  bool _loading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    setState(() => _loading = true);
    final result = await _ticketService.getTicketRecords();
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() {
        _tickets.clear();
        for (final ticket in result['tickets'] as List) {
          _tickets.add({
            'route': '${ticket.departureAirport} → ${ticket.arrivalAirport}',
            'airline': ticket.airline,
            'status': ticket.status,
          });
        }
      });
    } else {
      setState(() => _message = result['error'] ?? 'Unable to load tickets');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flight Tickets')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Travel Coordination',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                        'Track airline bookings, ticket confirmation, and travel readiness.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child:
                    Text(_message, style: const TextStyle(color: Colors.blue)),
              ),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else
              ..._tickets.map((ticket) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(ticket['route'] as String),
                      subtitle: Text(ticket['airline'] as String),
                      trailing: Chip(label: Text(ticket['status'] as String)),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
