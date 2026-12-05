class BankAccountDetails {
  final String accountName;
  final String accountNumber;
  final String bankName;
  final String swiftBic;
  final String bankAddress;
  final String? mpesaPaybill;
  final String? mpesaAccountNumber;

  const BankAccountDetails({
    required this.accountName,
    required this.accountNumber,
    required this.bankName,
    required this.swiftBic,
    required this.bankAddress,
    this.mpesaPaybill,
    this.mpesaAccountNumber,
  });

  /// Get formatted bank details for display
  String getFormattedBankDetails() {
    return '''
Account Name: $accountName
Account Number: $accountNumber
Bank: $bankName
SWIFT/BIC: $swiftBic
Address: $bankAddress
    '''
        .trim();
  }

  /// Get formatted M-PESA details for display
  String getFormattedMpesaDetails() {
    if (mpesaPaybill == null || mpesaAccountNumber == null) {
      return 'M-PESA details not available';
    }
    return '''
Paybill: $mpesaPaybill
Account Number: $mpesaAccountNumber
    '''
        .trim();
  }
}

/// Bliss Connect's Primary Account Details
class PaymentConstants {
  static const BankAccountDetails blissAccount = BankAccountDetails(
    accountName: 'GEORGE MBURU KAGIA',
    accountNumber: '0100011879308',
    bankName: 'STANBIC BANK KENYA LIMITED',
    swiftBic: 'SBICKENX',
    bankAddress: 'JOMO KENYATTA BRANCH NAIROBI',
    mpesaPaybill: '600100',
    mpesaAccountNumber: '0100011879308',
  );

  // Deployment cost constants
  static const double INTERNATIONAL_DEPLOYMENT_FEE_USD = 1500.0;
  static const double LOCAL_DEPLOYMENT_FEE_PERCENTAGE = 0.60; // 60% of salary
  static const String CURRENCY_USD = 'USD';
  static const String CURRENCY_KES = 'KES';
}
