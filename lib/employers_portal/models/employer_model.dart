class EmployerModel {
  final String id;
  final String employerCode;
  final String employerType; // 'company' or 'individual'
  final String email;
  final String phone;
  final String password;
  final bool isVerified;
  final String kycStatus;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Company specific
  final String? companyName;
  final String? companyRegistrationNumber;
  final String? businessType;
  final String? website;
  final String? companyLogo;

  // Individual specific
  final String? fullName;
  final String? nationality;
  final String? nationalIdPassport;
  final String? occupation;

  // Common
  final String contactPerson;
  final String position;
  final String country;
  final String city;
  final String address;
  final bool termsAccepted;

  EmployerModel({
    required this.id,
    required this.employerCode,
    required this.employerType,
    required this.email,
    required this.phone,
    required this.password,
    required this.isVerified,
    this.kycStatus = 'pending',
    required this.createdAt,
    this.updatedAt,
    this.companyName,
    this.companyRegistrationNumber,
    this.businessType,
    this.website,
    this.companyLogo,
    this.fullName,
    this.nationality,
    this.nationalIdPassport,
    this.occupation,
    required this.contactPerson,
    required this.position,
    required this.country,
    required this.city,
    required this.address,
    required this.termsAccepted,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'employerCode': employerCode,
        'employerType': employerType,
        'email': email,
        'phone': phone,
        'password': password,
        'isVerified': isVerified,
        'kycStatus': kycStatus,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
        'companyName': companyName,
        'companyRegistrationNumber': companyRegistrationNumber,
        'businessType': businessType,
        'website': website,
        'companyLogo': companyLogo,
        'fullName': fullName,
        'nationality': nationality,
        'nationalIdPassport': nationalIdPassport,
        'occupation': occupation,
        'contactPerson': contactPerson,
        'position': position,
        'country': country,
        'city': city,
        'address': address,
        'termsAccepted': termsAccepted,
      };

  factory EmployerModel.fromJson(Map<String, dynamic> json) {
    final kycStatus = json['kycStatus']?.toString().trim();
    final verificationStatus = json['verificationStatus']?.toString().trim();
    final isKycVerified =
        json['isKycVerified'] == true || json['kycVerified'] == true;
    final resolvedKycStatus = isKycVerified
        ? 'completed'
        : (kycStatus != null && kycStatus.isNotEmpty
            ? kycStatus
            : (verificationStatus != null && verificationStatus.isNotEmpty
                ? verificationStatus
                : (json['isVerified'] == true ? 'completed' : 'pending')));

    return EmployerModel(
      id: json['id'] ?? json['_id'] ?? '',
      employerCode: json['employerCode'] ?? json['employerId'] ?? '',
      employerType: json['employerType'] ?? 'company',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      password: json['password'] ?? '',
      isVerified: json['isVerified'] ?? false,
      kycStatus: resolvedKycStatus,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      companyName: json['companyName'],
      companyRegistrationNumber: json['companyRegistrationNumber'],
      businessType: json['businessType'],
      website: json['website'],
      companyLogo: json['companyLogo'],
      fullName: json['fullName'],
      nationality: json['nationality'],
      nationalIdPassport: json['nationalIdPassport'],
      occupation: json['occupation'],
      contactPerson: json['contactPerson'] ?? '',
      position: json['position'] ?? '',
      country: json['country'] ?? '',
      city: json['city'] ?? '',
      address: json['address'] ?? '',
      termsAccepted: json['termsAccepted'] ?? false,
    );
  }

  String getDisplayName() => companyName ?? fullName ?? 'Employer';

  bool get isKycApproved {
    final status = kycStatus.trim().toLowerCase();
    return status == 'approved' ||
        status == 'verified' ||
        status == 'completed' ||
        status == 'verified_employer';
  }

  EmployerModel copyWith({
    String? id,
    String? employerCode,
    String? employerType,
    String? email,
    String? phone,
    String? password,
    bool? isVerified,
    String? kycStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? companyName,
    String? companyRegistrationNumber,
    String? businessType,
    String? website,
    String? companyLogo,
    String? fullName,
    String? nationality,
    String? nationalIdPassport,
    String? occupation,
    String? contactPerson,
    String? position,
    String? country,
    String? city,
    String? address,
    bool? termsAccepted,
  }) =>
      EmployerModel(
        id: id ?? this.id,
        employerCode: employerCode ?? this.employerCode,
        employerType: employerType ?? this.employerType,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        password: password ?? this.password,
        isVerified: isVerified ?? this.isVerified,
        kycStatus: kycStatus ?? this.kycStatus,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        companyName: companyName ?? this.companyName,
        companyRegistrationNumber:
            companyRegistrationNumber ?? this.companyRegistrationNumber,
        businessType: businessType ?? this.businessType,
        website: website ?? this.website,
        companyLogo: companyLogo ?? this.companyLogo,
        fullName: fullName ?? this.fullName,
        nationality: nationality ?? this.nationality,
        nationalIdPassport: nationalIdPassport ?? this.nationalIdPassport,
        occupation: occupation ?? this.occupation,
        contactPerson: contactPerson ?? this.contactPerson,
        position: position ?? this.position,
        country: country ?? this.country,
        city: city ?? this.city,
        address: address ?? this.address,
        termsAccepted: termsAccepted ?? this.termsAccepted,
      );

  @override
  String toString() =>
      'EmployerModel(id: $id, code: $employerCode, type: $employerType)';
}
