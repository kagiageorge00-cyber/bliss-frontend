import 'package:flutter/material.dart';
import '../models/admin_models.dart';
import '../../services/admin_service.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminFinanceScreen extends StatefulWidget {
  const AdminFinanceScreen({super.key});

  @override
  State<AdminFinanceScreen> createState() => _AdminFinanceScreenState();
}

class _AdminFinanceScreenState extends State<AdminFinanceScreen> {
  final AdminService _adminService = AdminService();
  bool _loadingPayments = true;
  String? _paymentError;
  List<AdminPaymentItem> _pendingPayments = [];
  final Set<String> _approvingPayments = {};

  bool _loadingDeploymentPayments = true;
  String? _deploymentPaymentError;
  List<Map<String, dynamic>> _pendingDeploymentPayments = [];
  final Set<String> _approvingDeploymentPayments = {};

  bool _loadingMedicalBookings = true;
  String? _medicalBookingsError;
  List<Map<String, dynamic>> _pendingMedicalBookings = [];
  final Set<String> _processingMedicalBookings = {};

  @override
  void initState() {
    super.initState();
    _loadPendingPayments();
    _loadPendingDeploymentPayments();
    _loadMedicalBookings();
  }

  Future<void> _loadPendingPayments() async {
    setState(() {
      _loadingPayments = true;
      _paymentError = null;
    });

    try {
      final result = await _adminService.getPendingPayments();
      final payments = result
          .map((item) => AdminPaymentItem.fromJson(item))
          .toList(growable: false);
      if (!mounted) return;
      setState(() {
        _pendingPayments = payments;
      });
    } catch (err) {
      if (mounted) {
        setState(() {
          _paymentError = err.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _loadingPayments = false;
        });
      }
    }
  }

  Future<void> _approvePayment(AdminPaymentItem item) async {
    setState(() {
      _approvingPayments.add(item.id);
    });

    try {
      final response = await _adminService.approvePayment(item.id);
      if (response['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(response['message']?.toString() ?? 'Payment approved'),
          backgroundColor: Colors.green.shade700,
        ));
        await _loadPendingPayments();
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(response['error']?.toString() ?? 'Approval failed'),
        backgroundColor: Colors.red.shade700,
      ));
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Approval failed: $err'),
          backgroundColor: Colors.red.shade700,
        ));
      }
    } finally {
      if (mounted) {
        setState(() {
          _approvingPayments.remove(item.id);
        });
      }
    }
  }

  Future<void> _loadPendingDeploymentPayments() async {
    setState(() {
      _loadingDeploymentPayments = true;
      _deploymentPaymentError = null;
    });

    try {
      final payments = await _adminService.getPendingDeploymentPayments();
      if (!mounted) return;
      setState(() {
        _pendingDeploymentPayments = payments;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _deploymentPaymentError = err.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingDeploymentPayments = false;
        });
      }
    }
  }

  Future<void> _approveDeploymentPayment(Map<String, dynamic> payment) async {
    final paymentId = (payment['paymentId'] ?? '').toString();
    if (paymentId.isEmpty) return;

    setState(() {
      _approvingDeploymentPayments.add(paymentId);
    });

    try {
      final response = await _adminService.approveDeploymentPayment(paymentId);
      if (!mounted) return;
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message']?.toString() ??
                'Deployment payment approved'),
            backgroundColor: Colors.green.shade700,
          ),
        );
        await _loadPendingDeploymentPayments();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error']?.toString() ?? 'Approval failed'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Approval failed: $err'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _approvingDeploymentPayments.remove(paymentId);
        });
      }
    }
  }

  Future<void> _loadMedicalBookings() async {
    setState(() {
      _loadingMedicalBookings = true;
      _medicalBookingsError = null;
    });

    try {
      final bookings = await _adminService.getPendingMedicalBookings();
      if (!mounted) return;
      setState(() {
        _pendingMedicalBookings = bookings;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _medicalBookingsError = err.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingMedicalBookings = false;
        });
      }
    }
  }

  Future<void> _approveMedicalBooking(Map<String, dynamic> booking) async {
    final bookingId = (booking['_id'] ?? booking['id'] ?? '').toString();
    if (bookingId.isEmpty) return;

    setState(() {
      _processingMedicalBookings.add(bookingId);
    });

    try {
      final response = await _adminService.approveMedicalBooking(
        bookingId,
        approvedBy: 'admin_staff',
        notes: 'Approved from admin panel',
      );

      if (!mounted) return;
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medical booking approved')),
        );
        await _loadMedicalBookings();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error']?.toString() ?? 'Approval failed'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Approval failed: $err'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingMedicalBookings.remove(bookingId);
        });
      }
    }
  }

  Future<void> _rejectMedicalBooking(Map<String, dynamic> booking) async {
    final bookingId = (booking['_id'] ?? booking['id'] ?? '').toString();
    if (bookingId.isEmpty) return;

    setState(() {
      _processingMedicalBookings.add(bookingId);
    });

    try {
      final response = await _adminService.rejectMedicalBooking(
        bookingId,
        reason: 'Payment reference requires review by staff before approval',
      );

      if (!mounted) return;
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medical booking marked rejected')),
        );
        await _loadMedicalBookings();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['error']?.toString() ?? 'Rejection failed'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Rejection failed: $err'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingMedicalBookings.remove(bookingId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Finance & Payment Operations',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
              'Manage invoices, candidate payments, approvals, and treasury workflows.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Unapproved candidate payments',
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh unapproved candidate payments',
              onPressed: _loadPendingPayments,
            ),
            children: [
              if (_loadingPayments)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_paymentError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text('Unable to load pending payments: $_paymentError',
                      style: TextStyle(color: Colors.red.shade700)),
                )
              else if (_pendingPayments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No unapproved candidate payments to review.'),
                )
              else
                ..._pendingPayments.map(_buildPaymentTile),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Unapproved employer deployment payments',
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh unapproved deployment payments',
              onPressed: _loadPendingDeploymentPayments,
            ),
            children: [
              if (_loadingDeploymentPayments)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_deploymentPaymentError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Unable to load deployment payments: $_deploymentPaymentError',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                )
              else if (_pendingDeploymentPayments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                      'No unapproved employer deployment payments to review.'),
                )
              else
                ..._pendingDeploymentPayments.map(_buildDeploymentPaymentTile),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Pending medical bookings',
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh medical bookings',
              onPressed: _loadMedicalBookings,
            ),
            children: [
              if (_loadingMedicalBookings)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_medicalBookingsError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Unable to load medical bookings: $_medicalBookingsError',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                )
              else if (_pendingMedicalBookings.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child:
                      Text('No medical bookings currently awaiting approval.'),
                )
              else
                ..._pendingMedicalBookings.map(_buildMedicalBookingTile),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTile(AdminPaymentItem item) {
    final isApproving = _approvingPayments.contains(item.id);
    final isAlreadyApproved = const ['approved', 'paid', 'completed']
        .contains(item.status.toLowerCase());
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.candidateName?.isNotEmpty == true
                        ? item.candidateName!
                        : item.userId,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                AdminStatusPill(
                  label: item.status.toUpperCase(),
                  color: item.status.toLowerCase() == 'approved'
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
                'Amount: KSh ${item.amount.toStringAsFixed(0)} • ${item.method.toUpperCase()}'),
            const SizedBox(height: 4),
            Text('Reference: ${item.transactionReference}'),
            if (item.email != null && item.email!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Email: ${item.email!}'),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (item.createdAt != null)
                  Expanded(
                    child: Text(
                      'Submitted ${item.createdAt!.toLocal()}'.split('.').first,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else
                  const Spacer(),
                ElevatedButton(
                  onPressed: !isAlreadyApproved && !isApproving
                      ? () => _approvePayment(item)
                      : null,
                  child: isApproving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Approve'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalBookingTile(Map<String, dynamic> booking) {
    final bookingId = (booking['_id'] ?? booking['id'] ?? '').toString();
    final fullName = booking['fullName']?.toString() ?? 'Candidate';
    final phone = booking['phoneNumber']?.toString() ?? 'N/A';
    final location = booking['location']?.toString() ?? 'N/A';
    final medicalType = booking['medicalType']?.toString() ?? 'N/A';
    final amount = booking['amount'];
    final mpesaRef = booking['mpesaReference']?.toString() ?? 'N/A';
    final status = booking['status']?.toString() ?? 'pending_approval';
    final isProcessing = _processingMedicalBookings.contains(bookingId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    fullName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                AdminStatusPill(
                  label: status.toUpperCase(),
                  color: status.toLowerCase() == 'approved'
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Phone: $phone'),
            Text('Location: ${location.toUpperCase()}'),
            Text('Type: ${medicalType.replaceAll('_', ' ')}'),
            Text('M-PESA ref: $mpesaRef'),
            if (amount != null)
              Text(
                  'Amount: KSh ${double.tryParse(amount.toString())?.toStringAsFixed(0) ?? amount}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _approveMedicalBooking(booking),
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isProcessing
                        ? null
                        : () => _rejectMedicalBooking(booking),
                    icon: const Icon(Icons.close),
                    label: const Text('Reject'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeploymentPaymentTile(Map<String, dynamic> payment) {
    final paymentId = (payment['paymentId'] ?? '').toString();
    final isApproving = _approvingDeploymentPayments.contains(paymentId);
    final amount = payment['amount'];
    final currency = payment['currency']?.toString() ?? 'KES';
    final status = payment['paymentStatus']?.toString() ?? 'submitted';
    final receiptUrl = payment['receiptUrl']?.toString() ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    payment['candidateName']?.toString().isNotEmpty == true
                        ? payment['candidateName'].toString()
                        : payment['candidateId']?.toString() ?? 'Candidate',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                AdminStatusPill(
                  label: status.toUpperCase(),
                  color: status.toLowerCase() == 'verified'
                      ? Colors.green
                      : Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Employer: ${payment['employerId'] ?? 'N/A'}'),
            Text('Deployment: ${payment['deploymentId'] ?? 'N/A'}'),
            if (payment['jobPosition']?.toString().isNotEmpty == true)
              Text('Position: ${payment['jobPosition']}'),
            Text('Amount: $currency ${amount ?? 'N/A'}'),
            Text('Method: ${payment['paymentMethod'] ?? 'N/A'}'),
            Text('Reference: ${payment['transactionReference'] ?? 'N/A'}'),
            if (receiptUrl.isNotEmpty) ...[
              const SizedBox(height: 4),
              SelectableText('Receipt: $receiptUrl'),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: !isApproving && paymentId.isNotEmpty
                    ? () => _approveDeploymentPayment(payment)
                    : null,
                icon: isApproving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('Approve and release documents'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
