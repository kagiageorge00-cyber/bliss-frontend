import 'package:bliss_mobile/shims/cloud_firestore_shim.dart';
import 'package:intl/intl.dart';

class PaymentMetadata {
  final String id;
  final String bookingId;
  final String bookingType; // 'flight' or 'hotel'
  final double totalAmount;
  final double basePrice;
  final double platformFee;
  final double insurancePrice;
  final double upsellsPrice;
  final String currency;
  final String status; // pending, paid, refunded, failed
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? transactionId;
  final bool amadeusSettled;
  final DateTime? amadeusSettledAt;

  PaymentMetadata({
    required this.id,
    required this.bookingId,
    required this.bookingType,
    required this.totalAmount,
    required this.basePrice,
    required this.platformFee,
    required this.insurancePrice,
    required this.upsellsPrice,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.transactionId,
    required this.amadeusSettled,
    this.amadeusSettledAt,
  });

  double get yourProfit =>
      platformFee + (insurancePrice * 0.60) + (upsellsPrice * 0.40);

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'bookingType': bookingType,
      'totalAmount': totalAmount,
      'basePrice': basePrice,
      'platformFee': platformFee,
      'insurancePrice': insurancePrice,
      'upsellsPrice': upsellsPrice,
      'currency': currency,
      'status': status,
      'createdAt': createdAt,
      'paidAt': paidAt,
      'transactionId': transactionId,
      'amadeusSettled': amadeusSettled,
      'amadeusSettledAt': amadeusSettledAt,
      'yourProfit': yourProfit,
    };
  }

  factory PaymentMetadata.fromMap(Map<String, dynamic> map, String id) {
    return PaymentMetadata(
      id: id,
      bookingId: map['bookingId'] ?? '',
      bookingType: map['bookingType'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      basePrice: (map['basePrice'] ?? 0).toDouble(),
      platformFee: (map['platformFee'] ?? 0).toDouble(),
      insurancePrice: (map['insurancePrice'] ?? 0).toDouble(),
      upsellsPrice: (map['upsellsPrice'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'USD',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paidAt: (map['paidAt'] as Timestamp?)?.toDate(),
      transactionId: map['transactionId'],
      amadeusSettled: map['amadeusSettled'] ?? false,
      amadeusSettledAt: (map['amadeusSettledAt'] as Timestamp?)?.toDate(),
    );
  }
}

class Settlement {
  final String id;
  final List<String> bookingIds;
  final List<String> paymentIds;
  final double totalPlatformFee;
  final double totalInsuranceProfit;
  final double totalUpsellsProfit;
  final double totalYourProfit;
  final double totalAmadeusCost;
  final String currency;
  final String settlementPeriod;
  final String status;
  final DateTime createdAt;
  final DateTime? submittedAt;
  final DateTime? paidAt;
  final String? invoiceId;

  Settlement({
    required this.id,
    required this.bookingIds,
    required this.paymentIds,
    required this.totalPlatformFee,
    required this.totalInsuranceProfit,
    required this.totalUpsellsProfit,
    required this.totalYourProfit,
    required this.totalAmadeusCost,
    required this.currency,
    required this.settlementPeriod,
    required this.status,
    required this.createdAt,
    this.submittedAt,
    this.paidAt,
    this.invoiceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'bookingIds': bookingIds,
      'paymentIds': paymentIds,
      'totalPlatformFee': totalPlatformFee,
      'totalInsuranceProfit': totalInsuranceProfit,
      'totalUpsellsProfit': totalUpsellsProfit,
      'totalYourProfit': totalYourProfit,
      'totalAmadeusCost': totalAmadeusCost,
      'currency': currency,
      'settlementPeriod': settlementPeriod,
      'status': status,
      'createdAt': createdAt,
      'submittedAt': submittedAt,
      'paidAt': paidAt,
      'invoiceId': invoiceId,
    };
  }

  factory Settlement.fromMap(Map<String, dynamic> map, String id) {
    return Settlement(
      id: id,
      bookingIds: List<String>.from(map['bookingIds'] ?? []),
      paymentIds: List<String>.from(map['paymentIds'] ?? []),
      totalPlatformFee: (map['totalPlatformFee'] ?? 0).toDouble(),
      totalInsuranceProfit: (map['totalInsuranceProfit'] ?? 0).toDouble(),
      totalUpsellsProfit: (map['totalUpsellsProfit'] ?? 0).toDouble(),
      totalYourProfit: (map['totalYourProfit'] ?? 0).toDouble(),
      totalAmadeusCost: (map['totalAmadeusCost'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'USD',
      settlementPeriod: map['settlementPeriod'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      submittedAt: (map['submittedAt'] as Timestamp?)?.toDate(),
      paidAt: (map['paidAt'] as Timestamp?)?.toDate(),
      invoiceId: map['invoiceId'],
    );
  }
}

class FinancialSummary {
  final double totalCustomerPayments;
  final double totalYourProfit;
  final double totalAmadeusOwed;
  final double totalUnsettled;
  final int totalBookings;
  final int paidBookings;
  final int settledBookings;
  final String currency;

  FinancialSummary({
    required this.totalCustomerPayments,
    required this.totalYourProfit,
    required this.totalAmadeusOwed,
    required this.totalUnsettled,
    required this.totalBookings,
    required this.paidBookings,
    required this.settledBookings,
    required this.currency,
  });

  double get profitMargin => totalCustomerPayments > 0
      ? (totalYourProfit / totalCustomerPayments * 100)
      : 0;
}

class FinancialReconciliationService {
  static const String paymentMetadataCollection = 'payment_metadata';
  static const String settlementsCollection = 'settlements';
  static const String amadeusPayablesCollection = 'amadeus_payables';

  // ==================== CREATE PAYMENT METADATA ====================
  static Future<PaymentMetadata> recordPaymentMetadata({
    required String bookingId,
    required String bookingType,
    required double totalAmount,
    required double basePrice,
    required double platformFee,
    required double insurancePrice,
    required double upsellsPrice,
    required String currency,
  }) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection(paymentMetadataCollection)
          .doc();

      final record = PaymentMetadata(
        id: docRef.id,
        bookingId: bookingId,
        bookingType: bookingType,
        totalAmount: totalAmount,
        basePrice: basePrice,
        platformFee: platformFee,
        insurancePrice: insurancePrice,
        upsellsPrice: upsellsPrice,
        currency: currency,
        status: 'pending',
        createdAt: DateTime.now(),
        amadeusSettled: false,
      );

      await docRef.set(record.toMap());
      return record;
    } catch (e) {
      throw Exception('Failed to record payment metadata: $e');
    }
  }

  // ==================== MARK PAYMENT AS PAID ====================
  static Future<void> markPaymentPaid({
    required String metadataId,
    required String transactionId,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection(paymentMetadataCollection)
          .doc(metadataId)
          .update({
        'status': 'paid',
        'paidAt': DateTime.now(),
        'transactionId': transactionId,
      });

      // Create Amadeus payable record
      await _createAmadeusPayable(metadataId);
    } catch (e) {
      throw Exception('Failed to mark payment as paid: $e');
    }
  }

  // ==================== CREATE AMADEUS PAYABLE ====================
  static Future<void> _createAmadeusPayable(String metadataId) async {
    try {
      final metadataDoc = await FirebaseFirestore.instance
          .collection(paymentMetadataCollection)
          .doc(metadataId)
          .get();

      if (!metadataDoc.exists) return;

      final metadata = metadataDoc.data() as Map<String, dynamic>;
      final basePrice = metadata['basePrice'] as double;
      final periodKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

      final payableRef = FirebaseFirestore.instance
          .collection(amadeusPayablesCollection)
          .doc(periodKey);

      final payableDoc = await payableRef.get();

      if (payableDoc.exists) {
        await payableRef.update({
          'metadataIds': FieldValue.arrayUnion([metadataId]),
          'totalOwed': FieldValue.increment(basePrice),
          'lastUpdated': DateTime.now(),
        });
      } else {
        await payableRef.set({
          'metadataIds': [metadataId],
          'period': periodKey,
          'totalOwed': basePrice,
          'currency': metadata['currency'],
          'status': 'unpaid',
          'createdAt': DateTime.now(),
          'lastUpdated': DateTime.now(),
          'invoiceId': null,
        });
      }
    } catch (e) {
      throw Exception('Failed to create Amadeus payable: $e');
    }
  }

  // ==================== CREATE WEEKLY SETTLEMENT ====================
  static Future<Settlement> createWeeklySettlement() async {
    try {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final dateFormat = DateFormat('yyyy-MM-dd');

      final payments = await FirebaseFirestore.instance
          .collection(paymentMetadataCollection)
          .where('status', isEqualTo: 'paid')
          .where('amadeusSettled', isEqualTo: false)
          .where('paidAt', isGreaterThan: weekAgo)
          .get();

      if (payments.docs.isEmpty) {
        throw Exception('No payments to settle this week');
      }

      double totalPlatformFee = 0;
      double totalInsuranceProfit = 0;
      double totalUpsellsProfit = 0;
      double totalAmadeusCost = 0;
      List<String> metadataIds = [];
      List<String> bookingIds = [];
      String currency = 'USD';

      for (var doc in payments.docs) {
        final payment = doc.data();
        final platformFee = payment['platformFee'] as double;
        final insurancePrice = payment['insurancePrice'] as double;
        final upsellsPrice = payment['upsellsPrice'] as double;
        final basePrice = payment['basePrice'] as double;

        totalPlatformFee += platformFee;
        totalInsuranceProfit += insurancePrice * 0.60;
        totalUpsellsProfit += upsellsPrice * 0.40;
        totalAmadeusCost += basePrice;
        metadataIds.add(doc.id);
        bookingIds.add(payment['bookingId'] as String);
        currency = payment['currency'] as String;
      }

      final settlementRef =
          FirebaseFirestore.instance.collection(settlementsCollection).doc();

      final settlement = Settlement(
        id: settlementRef.id,
        bookingIds: bookingIds,
        paymentIds: metadataIds,
        totalPlatformFee: totalPlatformFee,
        totalInsuranceProfit: totalInsuranceProfit,
        totalUpsellsProfit: totalUpsellsProfit,
        totalYourProfit:
            totalPlatformFee + totalInsuranceProfit + totalUpsellsProfit,
        totalAmadeusCost: totalAmadeusCost,
        currency: currency,
        settlementPeriod:
            '${dateFormat.format(weekAgo)} to ${dateFormat.format(DateTime.now())}',
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await settlementRef.set(settlement.toMap());

      // Mark as settled
      final batch = FirebaseFirestore.instance.batch();
      for (var metadataId in metadataIds) {
        batch.update(
          FirebaseFirestore.instance
              .collection(paymentMetadataCollection)
              .doc(metadataId),
          {
            'amadeusSettled': true,
            'amadeusSettledAt': DateTime.now(),
          },
        );
      }
      await batch.commit();

      return settlement;
    } catch (e) {
      throw Exception('Failed to create settlement: $e');
    }
  }

  // ==================== SUBMIT SETTLEMENT ====================
  static Future<void> submitSettlement({
    required String settlementId,
    required String invoiceId,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection(settlementsCollection)
          .doc(settlementId)
          .update({
        'status': 'submitted',
        'submittedAt': DateTime.now(),
        'invoiceId': invoiceId,
      });
    } catch (e) {
      throw Exception('Failed to submit settlement: $e');
    }
  }

  // ==================== MARK SETTLEMENT PAID ====================
  static Future<void> markSettlementPaid({
    required String settlementId,
    required DateTime paidDate,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection(settlementsCollection)
          .doc(settlementId)
          .update({
        'status': 'reconciled',
        'paidAt': paidDate,
      });
    } catch (e) {
      throw Exception('Failed to mark settlement as paid: $e');
    }
  }

  // ==================== GET FINANCIAL SUMMARY ====================
  static Future<FinancialSummary> getFinancialSummary() async {
    try {
      final allPayments = await FirebaseFirestore.instance
          .collection(paymentMetadataCollection)
          .get();

      double totalCustomerPayments = 0;
      double totalYourProfit = 0;
      double totalAmadeusOwed = 0;
      double totalUnsettled = 0;
      int totalBookings = 0;
      int paidBookings = 0;
      int settledBookings = 0;
      String currency = 'USD';

      for (var doc in allPayments.docs) {
        final payment = doc.data();
        totalBookings++;

        if (payment['status'] == 'paid') {
          paidBookings++;
          totalCustomerPayments += (payment['totalAmount'] as double?) ?? 0;
          totalYourProfit += (payment['yourProfit'] as double?) ?? 0;
          totalAmadeusOwed += (payment['basePrice'] as double?) ?? 0;

          if (payment['amadeusSettled'] != true) {
            totalUnsettled += (payment['basePrice'] as double?) ?? 0;
          } else {
            settledBookings++;
          }
        }

        currency = payment['currency'] as String? ?? 'USD';
      }

      return FinancialSummary(
        totalCustomerPayments: totalCustomerPayments,
        totalYourProfit: totalYourProfit,
        totalAmadeusOwed: totalAmadeusOwed,
        totalUnsettled: totalUnsettled,
        totalBookings: totalBookings,
        paidBookings: paidBookings,
        settledBookings: settledBookings,
        currency: currency,
      );
    } catch (e) {
      throw Exception('Failed to get financial summary: $e');
    }
  }

  // ==================== GET PENDING SETTLEMENTS ====================
  static Future<List<Settlement>> getPendingSettlements() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(settlementsCollection)
          .where('status', isEqualTo: 'pending')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Settlement.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pending settlements: $e');
    }
  }

  // ==================== GENERATE SETTLEMENT REPORT ====================
  static Map<String, dynamic> generateSettlementReport(Settlement settlement) {
    final totalCustomerPayments =
        settlement.totalAmadeusCost + settlement.totalYourProfit;

    return {
      'invoiceId': 'INV-${settlement.id.substring(0, 8).toUpperCase()}',
      'invoiceDate': DateTime.now().toString(),
      'settlementPeriod': settlement.settlementPeriod,
      'totalBookings': settlement.bookingIds.length,
      'breakdown': {
        'customerPaymentsReceived': totalCustomerPayments,
        'platformCommissionFees': settlement.totalPlatformFee,
        'insuranceProfits': settlement.totalInsuranceProfit,
        'upsellsProfits': settlement.totalUpsellsProfit,
        'totalYourEarnings': settlement.totalYourProfit,
      },
      'amadeusPaymentDue': {
        'amount': settlement.totalAmadeusCost,
        'currency': settlement.currency,
        'reason': '${settlement.bookingIds.length} flight/hotel bookings',
      },
      'profitAnalysis': {
        'yourProfit': settlement.totalYourProfit,
        'profitMargin':
            ((settlement.totalYourProfit / totalCustomerPayments) * 100)
                .toStringAsFixed(1),
        'currency': settlement.currency,
      },
    };
  }
}
