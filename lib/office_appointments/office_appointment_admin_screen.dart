import 'package:flutter/material.dart';
import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';
import 'package:intl/intl.dart';
import 'package:bliss_mobile/theme.dart';

class OfficeAppointmentAdminScreen extends StatefulWidget {
  const OfficeAppointmentAdminScreen({super.key});

  @override
  State<OfficeAppointmentAdminScreen> createState() =>
      _OfficeAppointmentAdminScreenState();
}

class _OfficeAppointmentAdminScreenState
    extends State<OfficeAppointmentAdminScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Office Appointments'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('office_appointments')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final appointments = snapshot.data!.docs;
          if (appointments.isEmpty) {
            return Center(
              child: Text(
                'No office appointments found.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final doc = appointments[index];
              final data = doc.data() as Map<String, dynamic>;
              final status =
                  (data['status'] as String?)?.toLowerCase() ?? 'pending';
              final date = data['appointmentDate'] as String? ?? '';
              final time = data['appointmentTime'] as String? ?? '';

              return Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: theme.cardColor,
                  border: Border.all(
                    color: isDark
                        ? BrandColors.green.withValues(alpha: 0.18)
                        : BrandColors.blue.withValues(alpha: 0.16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? Colors.black.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'] ?? 'Unknown',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  data['department'] ?? 'General',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? Colors.white70
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            label: Text(status.toUpperCase()),
                            backgroundColor:
                                _getStatusColor(status).withValues(alpha: 0.18),
                            labelStyle: TextStyle(
                                color: _getStatusColor(status),
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildInfoRow(
                          icon: Icons.calendar_today,
                          label: '${_formatDate(date)} • $time',
                          theme: theme,
                          isDark: isDark),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                          icon: Icons.email,
                          label: data['email'] ?? '-',
                          theme: theme,
                          isDark: isDark),
                      const SizedBox(height: 8),
                      _buildInfoRow(
                          icon: Icons.phone,
                          label: data['phone'] ?? '-',
                          theme: theme,
                          isDark: isDark),
                      const SizedBox(height: 16),
                      Text(
                        data['purpose'] ?? 'No purpose provided',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (status != 'confirmed')
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: BrandColors.green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () =>
                                  _updateStatus(doc.id, 'confirmed'),
                              child: const Text('Confirm'),
                            ),
                          if (status == 'pending') const SizedBox(width: 10),
                          if (status != 'cancelled')
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: BrandColors.blue,
                                side: BorderSide(
                                    color: BrandColors.blue.withValues(alpha: 0.75)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () =>
                                  _updateStatus(doc.id, 'cancelled'),
                              child: const Text('Cancel'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required ThemeData theme,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(icon,
            size: 16, color: isDark ? Colors.white70 : Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? Colors.white70 : Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _updateStatus(String appointmentId, String newStatus) async {
    try {
      await _firestore
          .collection('office_appointments')
          .doc(appointmentId)
          .update({
        'status': newStatus,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment status updated to $newStatus.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: $e')),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (_) {
      return dateString;
    }
  }
}
