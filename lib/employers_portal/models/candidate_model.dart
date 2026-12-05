class CandidateModel {
  final String id;
  final String candidateCode;
  final String passportPhoto;
  final String name;
  final String preferredJobPosition;
  final String preferredCountry;
  final String nationality;
  final String religion;
  final String educationLevel;
  final String maritalStatus;
  final String children;
  final double expectedSalary;
  final int age;
  final int yearsOfExperience;
  final String availabilityStatus; // available, interview_scheduled, booked
  final bool isVerified;
  final String professionalSummary;
  final List<String> skills;
  final List<Map<String, dynamic>> experience;
  final List<Map<String, dynamic>> education;
  final List<String> languages;
  final List<String> certificates;
  final String? introductionVideo;
  final List<String> workGallery;
  final double ratings;
  final int profileCompletion; // 0-100
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Hidden fields (never display to employers):
  // - Phone Number
  // - Email Address
  // - Passport Number
  // - Medical Report
  // - National ID
  // - Home Address
  // - Emergency Contact

  CandidateModel({
    required this.id,
    required this.candidateCode,
    required this.passportPhoto,
    required this.name,
    required this.preferredJobPosition,
    required this.preferredCountry,
    this.nationality = '',
    this.religion = '',
    this.educationLevel = '',
    this.maritalStatus = '',
    this.children = '',
    required this.expectedSalary,
    required this.age,
    required this.yearsOfExperience,
    required this.availabilityStatus,
    required this.isVerified,
    required this.professionalSummary,
    required this.skills,
    required this.experience,
    required this.education,
    required this.languages,
    required this.certificates,
    this.introductionVideo,
    required this.workGallery,
    required this.ratings,
    required this.profileCompletion,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'candidateCode': candidateCode,
        'passportPhoto': passportPhoto,
        'name': name,
        'preferredJobPosition': preferredJobPosition,
        'preferredCountry': preferredCountry,
        'nationality': nationality,
        'religion': religion,
        'educationLevel': educationLevel,
        'maritalStatus': maritalStatus,
        'children': children,
        'expectedSalary': expectedSalary,
        'age': age,
        'yearsOfExperience': yearsOfExperience,
        'availabilityStatus': availabilityStatus,
        'isVerified': isVerified,
        'professionalSummary': professionalSummary,
        'skills': skills,
        'experience': experience,
        'education': education,
        'languages': languages,
        'certificates': certificates,
        'introductionVideo': introductionVideo,
        'workGallery': workGallery,
        'ratings': ratings,
        'profileCompletion': profileCompletion,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory CandidateModel.fromJson(Map<String, dynamic> json) => CandidateModel(
        id: (json['id'] ?? json['_id'] ?? '').toString(),
        candidateCode:
            (json['candidateCode'] ?? json['uniqueCode'] ?? '').toString(),
        passportPhoto: (json['passportPhoto'] ??
                json['photoUrl'] ??
                json['profilePhoto'] ??
                json['profilePhotoUrl'] ??
                '')
            .toString(),
        name: (json['name'] ?? json['fullName'] ?? '').toString(),
        preferredJobPosition:
            (json['preferredJobPosition'] ?? json['jobPosition'] ?? '')
                .toString(),
        preferredCountry:
            (json['preferredCountry'] ?? json['destinationCountry'] ?? '')
                .toString(),
        nationality:
            _toDisplayText(json['nationality'] ?? json['nationalityLabel']),
        religion: _toDisplayText(json['religion'] ?? json['faith']),
        educationLevel: _toDisplayText(
            json['educationLevel'] ?? json['educationalLevel']),
        maritalStatus:
            _toDisplayText(json['maritalStatus'] ?? json['marital_status']),
        children: _toDisplayText(json['numberOfChildren'] ??
            json['childrenCount'] ??
            json['children']),
        expectedSalary: _toDouble(json['expectedSalary']),
        age: _toInt(json['age']),
        yearsOfExperience: _toInt(json['yearsOfExperience']),
        availabilityStatus:
            (json['availabilityStatus'] ?? json['availability'] ?? 'available')
                .toString(),
        isVerified: _toBool(json['isVerified'] ?? json['verified']),
        professionalSummary: (json['professionalSummary'] ?? '').toString(),
        skills: List<String>.from(json['skills'] ?? []),
        experience: _toMapList(json['experience'] ?? json['workExperience']),
        education: _toMapList(json['education']),
        languages: List<String>.from(json['languages'] ?? []),
        certificates: List<String>.from(json['certificates'] ?? []),
        introductionVideo: json['introductionVideo'] ??
            json['introductionVideoUrl'] ??
            json['videoUrl'],
        workGallery: List<String>.from(json['workGallery'] ?? []),
        ratings: _toDouble(json['ratings']),
        profileCompletion: _toInt(json['profileCompletion']),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'].toString())
            : null,
      );

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    return value?.toString().toLowerCase() == 'true';
  }

  static String _toDisplayText(dynamic value) {
    if (value is Map) {
      return _toDisplayText(value['name'] ?? value['value'] ?? value['label']);
    }
    return value?.toString().trim() ?? '';
  }

  static List<Map<String, dynamic>> _toMapList(dynamic value) {
    if (value is! List) return [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  CandidateModel copyWith({
    String? id,
    String? candidateCode,
    String? passportPhoto,
    String? name,
    String? preferredJobPosition,
    String? preferredCountry,
    String? nationality,
    String? religion,
    String? educationLevel,
    String? maritalStatus,
    String? children,
    double? expectedSalary,
    int? age,
    int? yearsOfExperience,
    String? availabilityStatus,
    bool? isVerified,
    String? professionalSummary,
    List<String>? skills,
    List<Map<String, dynamic>>? experience,
    List<Map<String, dynamic>>? education,
    List<String>? languages,
    List<String>? certificates,
    String? introductionVideo,
    List<String>? workGallery,
    double? ratings,
    int? profileCompletion,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      CandidateModel(
        id: id ?? this.id,
        candidateCode: candidateCode ?? this.candidateCode,
        passportPhoto: passportPhoto ?? this.passportPhoto,
        name: name ?? this.name,
        preferredJobPosition: preferredJobPosition ?? this.preferredJobPosition,
        preferredCountry: preferredCountry ?? this.preferredCountry,
        nationality: nationality ?? this.nationality,
        religion: religion ?? this.religion,
        educationLevel: educationLevel ?? this.educationLevel,
        maritalStatus: maritalStatus ?? this.maritalStatus,
        children: children ?? this.children,
        expectedSalary: expectedSalary ?? this.expectedSalary,
        age: age ?? this.age,
        yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
        availabilityStatus: availabilityStatus ?? this.availabilityStatus,
        isVerified: isVerified ?? this.isVerified,
        professionalSummary: professionalSummary ?? this.professionalSummary,
        skills: skills ?? this.skills,
        experience: experience ?? this.experience,
        education: education ?? this.education,
        languages: languages ?? this.languages,
        certificates: certificates ?? this.certificates,
        introductionVideo: introductionVideo ?? this.introductionVideo,
        workGallery: workGallery ?? this.workGallery,
        ratings: ratings ?? this.ratings,
        profileCompletion: profileCompletion ?? this.profileCompletion,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  String toString() =>
      'CandidateModel(id: $id, code: $candidateCode, name: $name)';
}
