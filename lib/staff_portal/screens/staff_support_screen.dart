import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffSupportScreen extends StatefulWidget {
  const StaffSupportScreen({super.key});

  @override
  State<StaffSupportScreen> createState() => _StaffSupportScreenState();
}

class _StaffSupportScreenState extends State<StaffSupportScreen> {
  late Future<List<Map<String, dynamic>>> _ticketsFuture;

  @override
  void initState() {
    super.initState();
    _ticketsFuture = StaffApiService.fetchSupportTickets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _ticketsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final tickets = snapshot.data ?? [];
          if (tickets.isEmpty) {
            return const Center(child: Text('No support tickets found'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.support_agent_outlined,
                      color: BrandColors.green),
                  title: Text(ticket['subject']?.toString() ?? 'Support Ticket'),
                  trailing: Chip(label: Text(ticket['status']?.toString() ?? 'Unknown')),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
