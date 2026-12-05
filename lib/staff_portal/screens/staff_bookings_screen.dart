import 'package:flutter/material.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffBookingsScreen extends StatefulWidget {
  const StaffBookingsScreen({super.key});

  @override
  State<StaffBookingsScreen> createState() => _StaffBookingsScreenState();
}

class _StaffBookingsScreenState extends State<StaffBookingsScreen> {
  late Future<List<Map<String, dynamic>>> _bookingsFuture;
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _bookingsFuture = StaffApiService.fetchBookings();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Rescheduled':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Future<void> _updateStatus(String bookingId, String status) async {
    setState(() => _loading = true);
    try {
      final updated = await StaffApiService.updateBookingStatus(
        bookingId: bookingId,
        status: status,
      );
      setState(() {
        _bookings = _bookings.map((item) {
          if (item['bookingId'] == bookingId) {
            return {...item, 'status': updated['status'] ?? status};
          }
          return item;
        }).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking status updated')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update booking: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking Management')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bookingsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          _bookings = snapshot.data ?? [];
          if (_bookings.isEmpty) {
            return const Center(child: Text('No bookings available.'));
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Booking management',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review booking requests, confirm appointments, and keep the operations team aligned.',
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.separated(
                    itemCount: _bookings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final booking = _bookings[index];
                      final status = booking['status']?.toString() ?? 'Unknown';
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: const CircleAvatar(
                                child: Icon(Icons.event_available)),
                            title:
                                Text(booking['client']?.toString() ?? 'Client'),
                            subtitle: Text(
                                '${booking['service']?.toString() ?? ''}\n${booking['schedule']?.toString() ?? ''}'),
                            isThreeLine: true,
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Chip(
                                  label: Text(status),
                                  backgroundColor:
                                      _statusColor(status).withOpacity(0.16),
                                  labelStyle:
                                      TextStyle(color: _statusColor(status)),
                                ),
                                const SizedBox(height: 8),
                                PopupMenuButton<String>(
                                  onSelected: (newStatus) {
                                    if (!_loading) {
                                      _updateStatus(
                                          booking['bookingId']?.toString() ??
                                              '',
                                          newStatus);
                                    }
                                  },
                                  itemBuilder: (context) {
                                    return [
                                      'Confirmed',
                                      'Pending',
                                      'Rescheduled'
                                    ]
                                        .map((option) => PopupMenuItem(
                                              value: option,
                                              child: Text(option),
                                            ))
                                        .toList();
                                  },
                                  icon: const Icon(Icons.more_vert),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
