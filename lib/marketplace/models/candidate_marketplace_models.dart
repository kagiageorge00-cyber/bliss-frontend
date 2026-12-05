class CandidateMarketplaceItem {
  CandidateMarketplaceItem({
    required this.id,
    required this.candidateCode,
    required this.fullName,
    this.photoUrl,
    required this.preferredJobPosition,
    required this.preferredCountry,
    required this.expectedSalary,
    required this.availabilityStatus,
    required this.verificationBadge,
    required this.matchScore,
    required this.age,
    required this.experienceYears,
    required this.nationality,
    required this.religion,
    required this.skills,
    required this.language,
    this.introductionVideoUrl,
    this.professionalSummary,
    this.passportReady = false,
    this.medicalVerified = false,
    this.readyToRelocate = false,
    this.verified = true,
    this.employmentType,
    this.maritalStatus = 'N/A',
    this.children = 'N/A',
    this.educationLevel = 'N/A',
  });

  final String id;
  final String candidateCode;
  final String fullName;
  final String? photoUrl;
  final String preferredJobPosition;
  final String preferredCountry;
  final String expectedSalary;
  final String availabilityStatus;
  final String verificationBadge;
  final int matchScore;
  final int age;
  final int experienceYears;
  final String nationality;
  final String religion;
  final List<String> skills;
  final List<String> language;
  final String? introductionVideoUrl;
  final String? professionalSummary;
  final bool passportReady;
  final bool medicalVerified;
  final bool readyToRelocate;
  final bool verified;
  final String? employmentType;
  final String maritalStatus;
  final String children;
  final String educationLevel;

  factory CandidateMarketplaceItem.fromJson(Map<String, dynamic> json) {
    final skills = <String>[];
    final languages = <String>[];

    skills.addAll(_toStringList(json['skills']));
    skills.addAll(_toStringList(json['skillSet']));
    skills.addAll(_toStringList(json['professionalSkills']));
    languages.addAll(_toStringList(json['languages']));
    languages.addAll(_toStringList(json['spokenLanguages']));
    languages.addAll(_toStringList(json['language']));

    final documentsVerification = <String, String>{};
    if (json['documentsVerification'] is Map) {
      documentsVerification.addAll((json['documentsVerification'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    } else if (json['documents'] is Map) {
      documentsVerification.addAll((json['documents'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    } else if (json['verification'] is Map) {
      documentsVerification.addAll((json['verification'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    }

    final candidateId = _firstString(
          json,
          [
            'candidateId',
            'id',
            'candidate_id',
          ],
        ) ??
        '';
    final candidateCode = _firstString(
          json,
          ['candidateCode', 'uniqueCode', 'candidate_code', 'unique_code'],
        ) ??
        '';
    return CandidateMarketplaceItem(
      id: candidateId,
      candidateCode: candidateCode,
      fullName: _firstString(
            json,
            [
              'fullName',
              'full_name',
              'name',
              'candidateName',
              'candidate_name'
            ],
          ) ??
          'Candidate',
      photoUrl: _mediaUrl([
        json['fullBodyPhotoUrl'],
        json['fullBodyPhoto'],
        json['full_body_photo'],
        json['fullBodyImageUrl'],
        json['fullBodyImage'],
        json['photoUrl'],
        json['profilePhotoUrl'],
        json['profilePhoto'],
        json['profileImage'],
        json['imageUrl'],
        json['avatarUrl'],
      ]),
      introductionVideoUrl: _mediaUrl([
        json['introductionVideoUrl'],
        json['introductionVideo'],
        json['introduction_video'],
        json['introVideoUrl'],
        json['introVideo'],
        json['videoUrl'],
        json['video'],
      ]),
      preferredJobPosition: _firstString(json, [
            'preferredJobPosition',
            'preferred_job_position',
            'jobPosition',
            'job_position',
            'preferredJob',
            'preferred_job',
          ]) ??
          'Open to opportunities',
      preferredCountry: _extractPreferredCountry(json) ?? 'Global',
      expectedSalary:
          _firstString(json, ['expectedSalary', 'expected_salary', 'salary']) ??
              'Confidential',
      availabilityStatus: _firstString(json, [
            'availabilityStatus',
            'availability_status',
            'availability',
          ]) ??
          'Available Immediately',
      verificationBadge: _firstString(json, [
            'verificationBadge',
            'verification_badge',
            'verificationStatus',
            'verification_status',
          ]) ??
          'Verified Candidate',
      matchScore: _toInt(json['matchScore'] ?? json['match_score']) ?? 0,
      age: _extractAge(json) ?? 0,
      experienceYears: _extractExperienceYears(json) ?? 0,
      nationality: _firstString(json, [
            'nationality',
            'nationalityLabel',
            'nationality_label',
          ]) ??
          'N/A',
      religion: _firstString(json, ['religion', 'faith']) ?? 'N/A',
      skills: skills.isEmpty ? _toStringList(json['skillSet']) : skills,
      language: languages.isEmpty
          ? _toStringList(json['spokenLanguages'])
          : languages,
      professionalSummary: json['professionalSummary']?.toString(),
      passportReady: json['passportReady'] == true ||
          '${json['passportReady']}'.toLowerCase() == 'true',
      medicalVerified: json['medicalVerified'] == true ||
          '${json['medicalVerified']}'.toLowerCase() == 'true',
      readyToRelocate: json['readyToRelocate'] == true ||
          '${json['readyToRelocate']}'.toLowerCase() == 'true',
      verified: json['verified'] != false &&
          '${json['verified']}'.toLowerCase() != 'false',
      employmentType: json['employmentType']?.toString(),
      maritalStatus: _firstString(
            json,
            ['maritalStatus', 'marital_status'],
          ) ??
          'N/A',
      children: _firstString(
            json,
            [
              'numberOfChildren',
              'number_of_children',
              'childrenCount',
              'children_count',
              'children',
            ],
          ) ??
          'N/A',
      educationLevel: _firstString(
            json,
            [
              'educationLevel',
              'education_level',
              'educationalLevel',
              'educational_level',
            ],
          ) ??
          'N/A',
    );
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String && value.trim().isNotEmpty) {
      return int.tryParse(value);
    }
    return null;
  }

  static int? _extractExperienceYears(Map<String, dynamic> json) {
    final keys = [
      'experienceYears',
      'experience_years',
      'yearsOfExperience',
      'years_of_experience',
      'experience',
      'experienceYearsCount',
      'experience_years_count',
      'workingExperience',
      'working_experience',
      'professionalExperience',
      'professional_experience',
    ];

    for (final key in keys) {
      final value = json[key];
      final parsed = _toInt(value) ?? _toIntFromText(value);
      if (parsed != null) return parsed;
    }

    final nestedMaps = [
      json['personalInfo'],
      json['candidateProfile'],
      json['profile'],
      json['candidate'],
      json['details'],
      json['employmentPreferences'],
      json['workPreferences'],
    ];

    for (final nested in nestedMaps) {
      if (nested is Map) {
        final value =
            _extractExperienceYears(Map<String, dynamic>.from(nested));
        if (value != null) return value;
      }
    }

    return null;
  }

  static String? _extractPreferredCountry(Map<String, dynamic> json) {
    final keys = [
      'preferredCountry',
      'preferred_country',
      'preferredDestination',
      'preferred_destination',
      'destinationCountry',
      'destination_country',
      'travelCountry',
      'travel_country',
      'countryOfDestination',
      'country_of_destination',
      'targetCountry',
      'target_country',
      'workCountry',
      'work_country',
      'countryPreference',
      'country_preference',
      'countryToTravel',
      'country_to_travel',
      'country',
    ];

    for (final key in keys) {
      final value = _nonEmptyTextFrom(json[key]);
      if (value != null) return value;
    }

    final nestedMaps = [
      json['employmentPreferences'],
      json['travelPreferences'],
      json['workPreferences'],
      json['candidateProfile'],
      json['profile'],
      json['candidate'],
      json['personalInfo'],
      json['details'],
    ];

    for (final nested in nestedMaps) {
      if (nested is Map) {
        final value =
            _extractPreferredCountry(Map<String, dynamic>.from(nested));
        if (value != null) return value;
      }
    }

    return null;
  }

  static int? _extractAge(Map<String, dynamic> json) {
    final ageKeys = [
      'age',
      'candidateAge',
      'candidate_age',
      'currentAge',
      'current_age',
      'yearsOld',
      'years_old',
    ];

    for (final key in ageKeys) {
      final value = _toInt(json[key]);
      if (value != null) return value;
    }

    final nestedMaps = [
      json['personalInfo'],
      json['candidateProfile'],
      json['profile'],
      json['candidate'],
      json['details'],
    ];

    for (final nested in nestedMaps) {
      if (nested is Map) {
        final value = _extractAge(Map<String, dynamic>.from(nested));
        if (value != null) return value;
      }
    }

    final birthKeys = [
      'dateOfBirth',
      'date_of_birth',
      'dob',
      'birthDate',
      'birth_date',
      'birthday',
    ];

    for (final key in birthKeys) {
      final value = json[key];
      final dateAge = _ageFromDateOfBirth(value);
      if (dateAge != null) return dateAge;
      final textAge = _toIntFromText(value);
      if (textAge != null) return textAge;
    }

    for (final nested in nestedMaps) {
      if (nested is Map) {
        for (final key in birthKeys) {
          final value = nested[key];
          final dateAge = _ageFromDateOfBirth(value);
          if (dateAge != null) return dateAge;
          final textAge = _toIntFromText(value);
          if (textAge != null) return textAge;
        }
      }
    }

    return null;
  }

  static String? _nonEmptyTextFrom(dynamic value) {
    if (value is String) {
      final text = value.trim();
      if (text.isNotEmpty &&
          !{'n/a', 'na', 'nill', 'nil', 'n/l'}.contains(text.toLowerCase())) {
        return text;
      }
    }
    if (value is Map) {
      final nested = value['name'] ?? value['value'] ?? value['label'];
      return _nonEmptyTextFrom(nested);
    }
    return null;
  }

  static int? _toIntFromText(dynamic value) {
    if (value == null) return null;
    final match = RegExp(r'\d+').firstMatch(value.toString());
    return match == null ? null : int.tryParse(match.group(0)!);
  }

  static int? _ageFromDateOfBirth(dynamic value) {
    if (value == null) return null;

    DateTime? birthDate;
    if (value is DateTime) {
      birthDate = value;
    } else {
      final text = value.toString().trim();
      birthDate = DateTime.tryParse(text);
      if (birthDate == null) {
        final parts = text.split('/');
        if (parts.length == 3) {
          final day = int.tryParse(parts[0]);
          final month = int.tryParse(parts[1]);
          final year = int.tryParse(parts[2]);
          if (day != null && month != null && year != null) {
            birthDate = DateTime.tryParse(
                '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}');
          }
        }
      }
    }

    if (birthDate == null) return null;
    final today = DateTime.now();
    var age = today.year - birthDate.year;
    final birthdayThisYear =
        DateTime(today.year, birthDate.month, birthDate.day);
    if (today.isBefore(birthdayThisYear)) age--;
    return age >= 0 ? age : null;
  }

  static String? _firstString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key]?.toString().trim();
      if (value != null &&
          value.isNotEmpty &&
          !{'n/l', 'nill', 'nil', 'n/a', 'na'}.contains(value.toLowerCase())) {
        return value;
      }
    }
    return null;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value
          .whereType<String>()
          .map(_cleanListItem)
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      final normalized = value.trim().replaceAll(RegExp(r'^\[|\]$'), '');
      return normalized
          .split(',')
          .map(_cleanListItem)
          .where((item) => item.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static String _cleanListItem(String item) => item
      .trim()
      .replaceAll(RegExp(r'^[\[\]]+|[\[\]]+$'), '')
      .replaceAll('"', '')
      .replaceAll("'", '')
      .trim();

  static String? _mediaUrl(List<dynamic> values) {
    for (final value in values) {
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
      if (value is Map) {
        final nestedUrl = value['url'] ?? value['src'] ?? value['path'];
        if (nestedUrl is String && nestedUrl.trim().isNotEmpty) {
          return nestedUrl.trim();
        }
      }
    }
    return null;
  }

  static String? _nestedFirstString(
    Map<String, dynamic> json,
    List<String> mapKeys,
    List<String> valueKeys,
  ) {
    for (final mapKey in mapKeys) {
      final nested = json[mapKey];
      if (nested is Map) {
        final value = _firstString(
          Map<String, dynamic>.from(nested),
          valueKeys,
        );
        if (value != null) return value;
      }
    }
    return null;
  }
}

class CandidateProfile {
  CandidateProfile({
    required this.id,
    required this.candidateCode,
    required this.fullName,
    this.photoUrl,
    this.videoUrl,
    required this.preferredJobPosition,
    required this.preferredCountry,
    required this.expectedSalary,
    required this.availabilityStatus,
    required this.verificationBadge,
    this.matchScore = 0,
    this.professionalSummary,
    this.yearsOfExperience = 0,
    this.careerObjective,
    this.age = 0,
    this.nationality,
    this.religion,
    this.maritalStatus,
    this.children,
    this.educationLevel,
    this.skills = const [],
    this.workExperience = const [],
    this.education = const [],
    this.languages = const [],
    this.certificates = const [],
    this.employmentPreferences,
    this.availability,
    this.employmentHistory = const [],
    this.gallery = const [],
    this.verification = const {},
    this.documentsVerification = const {},
    this.contactInfo,
    this.contactReleased = false,
    this.privateAccess = false,
    this.passportReady = false,
    this.readyToRelocate = false,
    this.medicalVerified = false,
    this.verified = true,
  });

  final String id;
  final String candidateCode;
  final String fullName;
  final String? photoUrl;
  final String? videoUrl;
  final String preferredJobPosition;
  final String preferredCountry;
  final String expectedSalary;
  final String availabilityStatus;
  final String verificationBadge;
  final int matchScore;
  final String? professionalSummary;
  final int yearsOfExperience;
  final String? careerObjective;
  final int age;
  final String? nationality;
  final String? religion;
  final String? maritalStatus;
  final String? children;
  final String? educationLevel;
  final List<String> skills;
  final List<Map<String, String>> workExperience;
  final List<Map<String, String>> education;
  final List<String> languages;
  final List<String> certificates;
  final Map<String, dynamic>? employmentPreferences;
  final Map<String, dynamic>? availability;
  final List<Map<String, String>> employmentHistory;
  final List<String> gallery;
  final Map<String, dynamic> verification;
  final Map<String, String> documentsVerification;
  final Map<String, dynamic>? contactInfo;
  final bool contactReleased;
  final bool privateAccess;
  final bool passportReady;
  final bool readyToRelocate;
  final bool medicalVerified;
  final bool verified;

  factory CandidateProfile.fromJson(Map<String, dynamic> json) {
    final skills = <String>[];
    final languages = <String>[];
    final certificates = <String>[];
    final gallery = <String>[];
    final workExperience = <Map<String, String>>[];
    final education = <Map<String, String>>[];
    final employmentHistory = <Map<String, String>>[];

    skills.addAll(CandidateMarketplaceItem._toStringList(json['skills']));
    skills.addAll(CandidateMarketplaceItem._toStringList(json['skillSet']));
    skills.addAll(
        CandidateMarketplaceItem._toStringList(json['professionalSkills']));
    languages.addAll(CandidateMarketplaceItem._toStringList(json['languages']));
    languages.addAll(
        CandidateMarketplaceItem._toStringList(json['spokenLanguages']));
    languages.addAll(CandidateMarketplaceItem._toStringList(json['language']));
    if (json['certificates'] is List) {
      for (final item in json['certificates'] as List) {
        if (item is String && item.trim().isNotEmpty) {
          certificates.add(item.trim());
        }
      }
    }
    if (json['gallery'] is List) {
      for (final item in json['gallery'] as List) {
        if (item is String && item.trim().isNotEmpty) {
          gallery.add(item.trim());
        }
      }
    }
    if (json['photos'] is List) {
      for (final item in json['photos'] as List) {
        if (item is String && item.trim().isNotEmpty) {
          gallery.add(item.trim());
        } else if (item is Map &&
            item['url'] is String &&
            item['url'].trim().isNotEmpty) {
          gallery.add(item['url'].trim());
        }
      }
    }
    if (json['images'] is List) {
      for (final item in json['images'] as List) {
        if (item is String && item.trim().isNotEmpty) {
          gallery.add(item.trim());
        }
      }
    }

    if (json['workExperience'] is List) {
      for (final item in json['workExperience'] as List) {
        if (item is Map) {
          final map = Map<String, String>.from(
              item.map((key, value) => MapEntry('$key', '$value')));
          workExperience.add(map);
        }
      }
    }
    if (json['education'] is List) {
      for (final item in json['education'] as List) {
        if (item is Map) {
          final map = Map<String, String>.from(
              item.map((key, value) => MapEntry('$key', '$value')));
          education.add(map);
        }
      }
    }
    if (json['employmentHistory'] is List) {
      for (final item in json['employmentHistory'] as List) {
        if (item is Map) {
          final map = Map<String, String>.from(
              item.map((key, value) => MapEntry('$key', '$value')));
          employmentHistory.add(map);
        }
      }
    }

    final documentsVerification = <String, String>{};
    if (json['documentsVerification'] is Map) {
      documentsVerification.addAll((json['documentsVerification'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    } else if (json['documents'] is Map) {
      documentsVerification.addAll((json['documents'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    } else if (json['verification'] is Map) {
      documentsVerification.addAll((json['verification'] as Map)
          .map((key, value) => MapEntry('$key', '$value')));
    }

    final profileCandidateId = CandidateMarketplaceItem._firstString(
          json,
          [
            'candidateId',
            'id',
            'candidate_id',
          ],
        ) ??
        '';
    final profileCandidateCode = CandidateMarketplaceItem._firstString(
          json,
          ['candidateCode', 'uniqueCode', 'candidate_code', 'unique_code'],
        ) ??
        '';
    return CandidateProfile(
      id: profileCandidateId,
      candidateCode: profileCandidateCode,
      fullName: CandidateMarketplaceItem._firstString(
            json,
            [
              'fullName',
              'full_name',
              'name',
              'candidateName',
              'candidate_name'
            ],
          ) ??
          'N/A',
      photoUrl: CandidateMarketplaceItem._mediaUrl([
        json['fullBodyPhotoUrl'],
        json['fullBodyPhoto'],
        json['full_body_photo'],
        json['fullBodyImageUrl'],
        json['fullBodyImage'],
        json['photoUrl'],
        json['profilePhotoUrl'],
        json['profilePhoto'],
        json['profileImage'],
        json['imageUrl'],
        json['avatarUrl'],
      ]),
      videoUrl: CandidateMarketplaceItem._mediaUrl([
        json['introductionVideoUrl'],
        json['introductionVideo'],
        json['introduction_video'],
        json['introVideoUrl'],
        json['introVideo'],
        json['videoUrl'],
        json['video'],
      ]),
      preferredJobPosition: CandidateMarketplaceItem._firstString(json, [
            'preferredJobPosition',
            'preferred_job_position',
            'jobPosition',
            'job_position',
          ]) ??
          'N/A',
      preferredCountry:
          CandidateMarketplaceItem._extractPreferredCountry(json) ?? 'N/A',
      expectedSalary: CandidateMarketplaceItem._firstString(
              json, ['expectedSalary', 'expected_salary', 'salary']) ??
          'N/A',
      availabilityStatus: CandidateMarketplaceItem._firstString(json, [
            'availabilityStatus',
            'availability_status',
            'availability',
            'status',
          ]) ??
          'N/A',
      verificationBadge: CandidateMarketplaceItem._firstString(json, [
            'verificationBadge',
            'verification_badge',
            'verificationStatus',
            'verification_status',
          ]) ??
          'N/A',
      matchScore: CandidateMarketplaceItem._toInt(
              json['matchScore'] ?? json['match_score']) ??
          0,
      professionalSummary: json['professionalSummary']?.toString(),
      yearsOfExperience:
          CandidateMarketplaceItem._extractExperienceYears(json) ?? 0,
      careerObjective: json['careerObjective']?.toString(),
      skills: skills,
      workExperience: workExperience,
      education: education,
      languages: languages,
      certificates: certificates,
      employmentPreferences: json['employmentPreferences'] is Map
          ? Map<String, dynamic>.from(json['employmentPreferences'])
          : null,
      availability: json['availability'] is Map
          ? Map<String, dynamic>.from(json['availability'])
          : null,
      employmentHistory: employmentHistory,
      gallery: gallery,
      verification: json['verification'] is Map
          ? Map<String, dynamic>.from(json['verification'])
          : const {},
      documentsVerification: documentsVerification,
      age: CandidateMarketplaceItem._extractAge(json) ?? 0,
      nationality: CandidateMarketplaceItem._firstString(json, [
        'nationality',
        'nationalityLabel',
        'nationality_label',
      ]),
      religion:
          CandidateMarketplaceItem._firstString(json, ['religion', 'faith']),
      maritalStatus: CandidateMarketplaceItem._firstString(
            json,
            ['maritalStatus', 'marital_status'],
          ) ??
          CandidateMarketplaceItem._nestedFirstString(
            json,
            ['personalInfo', 'candidateProfile', 'profile'],
            ['maritalStatus', 'marital_status'],
          ),
      children: CandidateMarketplaceItem._firstString(
            json,
            [
              'children',
              'numberOfChildren',
              'number_of_children',
              'childrenCount',
              'children_count',
            ],
          ) ??
          CandidateMarketplaceItem._nestedFirstString(
            json,
            ['personalInfo', 'candidateProfile', 'profile'],
            [
              'children',
              'numberOfChildren',
              'number_of_children',
              'childrenCount',
              'children_count',
            ],
          ),
      educationLevel: CandidateMarketplaceItem._firstString(
            json,
            [
              'educationLevel',
              'education_level',
              'educationalLevel',
              'educational_level',
              'highestEducation',
              'highest_education',
              'education',
            ],
          ) ??
          CandidateMarketplaceItem._nestedFirstString(
            json,
            ['educationInfo', 'candidateProfile', 'profile'],
            [
              'educationLevel',
              'education_level',
              'educationalLevel',
              'educational_level',
              'highestEducation',
              'highest_education',
            ],
          ),
      contactInfo: json['contactInfo'] is Map
          ? Map<String, dynamic>.from(json['contactInfo'])
          : null,
      contactReleased: json['contactReleased'] == true ||
          '${json['contactReleased']}'.toLowerCase() == 'true',
      privateAccess: json['privateAccess'] == true ||
          '${json['privateAccess']}'.toLowerCase() == 'true',
      passportReady: json['passportReady'] == true ||
          '${json['passportReady']}'.toLowerCase() == 'true',
      readyToRelocate: json['readyToRelocate'] == true ||
          '${json['readyToRelocate']}'.toLowerCase() == 'true',
      medicalVerified: json['medicalVerified'] == true ||
          '${json['medicalVerified']}'.toLowerCase() == 'true',
      verified: json['verified'] != false &&
          '${json['verified']}'.toLowerCase() != 'false',
    );
  }
}

class InterviewRequestPayload {
  InterviewRequestPayload({
    required this.candidateId,
    required this.interviewType,
    required this.interviewDate,
    required this.interviewTime,
    this.meetingLink,
    this.message,
  });

  final String candidateId;
  final String interviewType;
  final String interviewDate;
  final String interviewTime;
  final String? meetingLink;
  final String? message;

  Map<String, dynamic> toJson() => {
        'candidateId': candidateId,
        'interviewType': interviewType,
        'interviewDate': interviewDate,
        'interviewTime': interviewTime,
        if (meetingLink != null && meetingLink!.isNotEmpty)
          'meetingLink': meetingLink,
        if (message != null && message!.isNotEmpty) 'message': message,
      };
}

class BookmarkPayload {
  BookmarkPayload(
      {required this.candidateId,
      required this.candidateCode,
      required this.fullName,
      this.photoUrl});

  final String candidateId;
  final String candidateCode;
  final String fullName;
  final String? photoUrl;

  Map<String, dynamic> toJson() => {
        'candidateId': candidateId,
        'candidateCode': candidateCode,
        'fullName': fullName,
        if (photoUrl != null && photoUrl!.isNotEmpty) 'photoUrl': photoUrl,
      };
}
