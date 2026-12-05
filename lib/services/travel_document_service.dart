import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';

/// Service to manage travel document bookings and payments
class TravelDocumentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Create a travel document booking with payment
  Future<String> createTravelDocumentBooking({
    required String candidateId,
    required String candidateName,
    required String phoneNumber,
    required String
        documentType, // 'passport', 'medical', 'invitation', 'work_permit', 'birth_certificate'
    required double amount,
    required String paymentMethod, // 'mpesa', 'flutterwave', 'paypal'
    required String transactionId,
    String? country,
  }) async {
    final bookingRef = _db.collection('travel_document_bookings').doc();

    final bookingData = {
      'id': bookingRef.id,
      'candidateId': candidateId,
      'candidateName': candidateName,
      'phoneNumber': phoneNumber,
      'documentType': documentType,
      'country': country,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'status':
          'payment_verified', // 'payment_verified', 'processing', 'completed', 'rejected'
      'bookingDate': FieldValue.serverTimestamp(),
      'expectedCompletionDate': DateTime.now().add(
        Duration(
          days: documentType == 'passport'
              ? 7
              : documentType == 'medical'
                  ? 1
                  : documentType == 'invitation'
                      ? 7
                      : documentType == 'work_permit'
                          ? 14
                          : 3,
        ),
      ),
    };

    await bookingRef.set(bookingData);
    return bookingRef.id;
  }

  /// Get travel document bookings for a candidate
  Future<List<Map<String, dynamic>>> getBookingsForCandidate(
      String candidateId) async {
    final snapshot = await _db
        .collection('travel_document_bookings')
        .where('candidateId', isEqualTo: candidateId)
        .orderBy('bookingDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  /// Update booking status
  Future<void> updateBookingStatus(String bookingId, String newStatus) async {
    await _db.collection('travel_document_bookings').doc(bookingId).update({
      'status': newStatus,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  /// Get booking details
  Future<Map<String, dynamic>?> getBookingDetails(String bookingId) async {
    final doc =
        await _db.collection('travel_document_bookings').doc(bookingId).get();
    return doc.data();
  }

  /// Generate booking slip/receipt
  Future<Map<String, dynamic>> generateBookingReceipt(String bookingId) async {
    final booking = await getBookingDetails(bookingId);

    if (booking == null) {
      throw Exception('Booking not found');
    }

    return {
      'bookingId': bookingId,
      'candidateName': booking['candidateName'],
      'documentType': booking['documentType'],
      'amount': booking['amount'],
      'paymentMethod': booking['paymentMethod'],
      'transactionId': booking['transactionId'],
      'bookingDate': booking['bookingDate'],
      'status': booking['status'],
      'expectedCompletion': booking['expectedCompletionDate'],
    };
  }

  /// Listen to booking updates (real-time)
  Stream<List<Map<String, dynamic>>> streamCandidateBookings(
      String candidateId) {
    return _db
        .collection('travel_document_bookings')
        .where('candidateId', isEqualTo: candidateId)
        .orderBy('bookingDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  /// Get booking statistics for candidate
  Future<Map<String, int>> getBookingStats(String candidateId) async {
    final snapshot = await _db
        .collection('travel_document_bookings')
        .where('candidateId', isEqualTo: candidateId)
        .get();

    final stats = {
      'total': snapshot.docs.length,
      'completed': 0,
      'processing': 0,
      'payment_verified': 0,
    };

    for (var doc in snapshot.docs) {
      final status = doc['status'];
      if (status == 'completed') {
        stats['completed'] = (stats['completed'] ?? 0) + 1;
      }
      if (status == 'processing') {
        stats['processing'] = (stats['processing'] ?? 0) + 1;
      }
      if (status == 'payment_verified') {
        stats['payment_verified'] = (stats['payment_verified'] ?? 0) + 1;
      }
    }

    return stats;
  }
}
