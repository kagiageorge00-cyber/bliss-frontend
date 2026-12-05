import 'package:flutter/foundation.dart' show kIsWeb;

import '../../../config/app_config.dart';

class MarketplaceBanner {
  const MarketplaceBanner({required this.imageUrl, this.job});

  final String imageUrl;
  final GlobalJob? job;
}

class GlobalJob {
  GlobalJob({
    required this.id,
    required this.title,
    required this.employer,
    required this.country,
    required this.city,
    required this.employmentType,
    required this.jobType,
    required this.isInternational,
    required this.industry,
    required this.salary,
    required this.salaryType,
    required this.currency,
    required this.vacancies,
    required this.experience,
    required this.education,
    required this.skills,
    required this.languages,
    required this.description,
    required this.images,
    required this.shareUrl,
    required this.benefits,
    required this.isFeatured,
    required this.isUrgent,
    required this.deadline,
    required this.posterType,
    required this.posterDisplayName,
    required this.companyLogoUrl,
    required this.recruiterProfileImageUrl,
    required this.requiredDocuments,
    this.position = '',
    this.workLocation = '',
    this.jobSummary = '',
    this.expectedStartDate = '',
    this.requiredSkills = const [],
    this.qualifications = '',
    this.yearsOfExperience = 0,
    this.educationLevel = '',
    this.languagesRequired = const [],
    this.preferredNationalities = const [],
    this.preferredGender = '',
    this.ageRangeMin = 0,
    this.ageRangeMax = 0,
    this.requirements = const {},
    this.otherBenefits = const [],
    this.employerRating = 0.0,
    this.employerVerified = false,
    this.status = '',
    this.viewsCount = 0,
    this.applicationsCount = 0,
    this.shortlistedCount = 0,
    this.interviewedCount = 0,
    this.hiredCount = 0,
    this.qualityScore = 0,
    this.postedDate = '',
    this.publishedAt = '',
    this.expiresAt = '',
    this.createdAt = '',
    this.updatedAt = '',
    this.jobReference = '',
    this.employerId = '',
    required this.jobCategory,
  });

  final String id;
  final String title;
  final String employer;
  final String country;
  final String city;
  final String employmentType;
  final String jobType;
  final bool isInternational;
  final String industry;
  final String salary;
  final String salaryType;
  final String currency;
  final int vacancies;
  final String experience;
  final String education;
  final List<String> skills;
  final List<String> languages;
  final String description;
  final List<String> images;
  final String shareUrl;
  final List<String> benefits;
  final bool isFeatured;
  final bool isUrgent;
  final String deadline;
  final String posterType;
  final String posterDisplayName;
  final String companyLogoUrl;
  final String recruiterProfileImageUrl;
  final List<String> requiredDocuments;
  final String jobCategory;
  final String position;
  final String workLocation;
  final String jobSummary;
  final String expectedStartDate;
  final List<String> requiredSkills;
  final String qualifications;
  final int yearsOfExperience;
  final String educationLevel;
  final List<String> languagesRequired;
  final List<String> preferredNationalities;
  final String preferredGender;
  final int ageRangeMin;
  final int ageRangeMax;
  final Map<String, bool> requirements;
  final List<String> otherBenefits;
  final double employerRating;
  final bool employerVerified;
  final String status;
  final int viewsCount;
  final int applicationsCount;
  final int shortlistedCount;
  final int interviewedCount;
  final int hiredCount;
  final int qualityScore;
  final String postedDate;
  final String publishedAt;
  final String expiresAt;
  final String createdAt;
  final String updatedAt;
  final String jobReference;
  final String employerId;

  bool get isBlissConnectTalentPool => posterType == 'bliss';
  bool get isIndependentRecruiter => posterType == 'recruiter';
  bool get isVerifiedEmployer => posterType == 'employer';
  String get postedByLabel {
    if (isBlissConnectTalentPool) {
      return 'BLISS CONNECT TALENTPOOL';
    }
    if (isIndependentRecruiter) {
      return 'Independent Recruiter';
    }
    return 'Verified Employer';
  }

  String get salaryLabel =>
      currency.trim().isNotEmpty ? '$currency $salary' : salary;
  String get location => '$city, $country';
  String get firstImage => images.isNotEmpty ? images.first : '';
  String get secondImage => images.length > 1 ? images[1] : '';
  String get thirdImage => images.length > 2 ? images[2] : '';

  static String buildFrontendShareUrl(String jobId, String title) {
    final frontendBase = kIsWeb ? Uri.base.origin : AppConfig.frontendBaseUrl;
    final cleanedBase = frontendBase.trim();
    final cleanedBase2 = cleanedBase.replaceAll(RegExp(r'/+$'), '');
    final slug = title
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final safeSlug = slug.isNotEmpty ? slug : 'job';
    final safeId = jobId.trim().isEmpty ? 'job' : jobId.trim();
    return '$cleanedBase2/jobs/$safeSlug/$safeId';
  }

  factory GlobalJob.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> unwrapJobPayload(dynamic value) {
      if (value is! Map) return Map<String, dynamic>.from(json);

      final candidate = Map<String, dynamic>.from(value);

      final nestedJob = candidate['job'];
      if (nestedJob is Map) {
        return Map<String, dynamic>.from(nestedJob);
      }

      final nestedData = candidate['data'];
      if (nestedData is Map) {
        final nestedJobFromData = nestedData['job'];
        if (nestedJobFromData is Map) {
          return Map<String, dynamic>.from(nestedJobFromData);
        }
        return Map<String, dynamic>.from(nestedData);
      }

      final nestedResult = candidate['result'];
      if (nestedResult is Map) {
        final nestedJobFromResult = nestedResult['job'];
        if (nestedJobFromResult is Map) {
          return Map<String, dynamic>.from(nestedJobFromResult);
        }
        return Map<String, dynamic>.from(nestedResult);
      }

      return candidate;
    }

    final payload = unwrapJobPayload(json);

    final rawPosterType =
        '${payload['postedByType'] ?? payload['posterType'] ?? payload['sourceType'] ?? payload['employerType'] ?? payload['poster'] ?? ''}'
            .toLowerCase();
    final employerName =
        '${payload['employer'] ?? payload['companyName'] ?? payload['company'] ?? 'Bliss Connect'}';
    final posterName =
        '${payload['posterName'] ?? payload['posterDisplayName'] ?? payload['companyName'] ?? payload['employer'] ?? employerName}';

    String posterType;
    if (rawPosterType.contains('bliss') ||
        rawPosterType.contains('talentpool') ||
        employerName.toLowerCase().contains('bliss connect')) {
      posterType = 'bliss';
    } else if (rawPosterType.contains('recruiter') ||
        rawPosterType.contains('agent') ||
        rawPosterType.contains('individual') ||
        rawPosterType.contains('consultant')) {
      posterType = 'recruiter';
    } else {
      posterType = 'employer';
    }

    final companyLogoUrl =
        '${payload['companyLogo'] ?? payload['logoUrl'] ?? payload['employerLogo'] ?? payload['brandImage'] ?? ''}'
            .trim();
    final recruiterProfileImageUrl =
        '${payload['recruiterPhoto'] ?? payload['profileImage'] ?? payload['posterImage'] ?? payload['recruiterImage'] ?? ''}'
            .trim();
    final jobCategory =
        '${payload['jobCategory'] ?? payload['category'] ?? payload['industry'] ?? 'General'}';
    String normalizeUrl(String url) => url.trim().replaceAll(' ', '%20');
    String resolveMediaUrl(String value) {
      final normalized = normalizeUrl(value);
      if (normalized.isEmpty) return '';

      final parsed = Uri.tryParse(normalized);
      if (parsed?.hasScheme == true) return normalized;

      final backendUri = Uri.parse(AppConfig.backendUrl);
      if (normalized.startsWith('//')) {
        return '${backendUri.scheme}:$normalized';
      }
      if (normalized.startsWith('/')) {
        return backendUri.resolve(normalized).toString();
      }
      return backendUri.resolve('/$normalized').toString();
    }

    String firstNonEmpty(String? value, String fallback) {
      final trimmed = (value ?? '').trim();
      return trimmed.isNotEmpty ? trimmed : fallback;
    }

    String parseSalary(List<dynamic> values) {
      String? firstPresent;
      for (final value in values) {
        if (value == null) continue;
        final salaryValue = '$value'.trim();
        if (salaryValue.isEmpty) continue;
        firstPresent ??= salaryValue;
        final numericValue =
            num.tryParse(salaryValue.replaceAll(',', '').replaceAll(' ', ''));
        if (numericValue == null || numericValue != 0) {
          return salaryValue;
        }
      }
      if (firstPresent == null) return 'Negotiable';
      final fallbackNumeric =
          num.tryParse(firstPresent.replaceAll(',', '').replaceAll(' ', ''));
      return fallbackNumeric == 0 ? 'Negotiable' : firstPresent;
    }

    bool parseBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      final normalized = '$value'.trim().toLowerCase();
      return normalized == 'true' ||
          normalized == '1' ||
          normalized == 'yes' ||
          normalized == 'y';
    }

    final isInternational = payload.containsKey('isInternational')
        ? parseBool(payload['isInternational'])
        : '${payload['jobType'] ?? payload['employmentScope'] ?? 'International'}'
            .toLowerCase()
            .contains('international');

    void addValueCandidates(dynamic value, List<String> target) {
      if (value == null) return;

      if (value is String) {
        final normalized = resolveMediaUrl(value);
        if (normalized.isNotEmpty) target.add(normalized);
        return;
      }

      if (value is List) {
        for (final item in value) {
          addValueCandidates(item, target);
        }
        return;
      }

      if (value is Map) {
        for (final key in [
          'url',
          'secure_url',
          'src',
          'imageUrl',
          'imageUrls',
          'coverImage',
          'bannerImage',
          'heroImage',
          'fileUrl',
          'path',
          'image',
          'thumbnail',
        ]) {
          if (value.containsKey(key)) {
            addValueCandidates(value[key], target);
          }
        }
      }
    }

    List<String> collectImageUrls(Map<String, dynamic> jsonMap) {
      final candidates = <String>[];
      final preferredKeys = [
        'coverImage',
        'bannerImage',
        'heroImage',
        'image',
        'imageUrl',
        'cover_url',
        'banner_url',
        'previewImage',
        'mainImage',
        'thumbnail',
        'featuredImage',
        'jobImage',
        'imageUrls',
        'jobImages',
        'photos',
      ];

      for (final key in preferredKeys) {
        addValueCandidates(jsonMap[key], candidates);
      }

      addValueCandidates(jsonMap['images'], candidates);
      addValueCandidates(jsonMap['media'], candidates);
      addValueCandidates(jsonMap['gallery'], candidates);
      addValueCandidates(jsonMap['mediaFiles'], candidates);
      addValueCandidates(jsonMap['attachments'], candidates);

      final uniqueImages = <String>[];
      for (final image in candidates) {
        if (image.isEmpty) continue;
        final trimmed = resolveMediaUrl(image);
        if (trimmed.isEmpty) continue;
        if (!uniqueImages.contains(trimmed)) {
          uniqueImages.add(trimmed);
        }
      }
      return uniqueImages;
    }

    final rawJobId = firstNonEmpty(
      payload['jobId']?.toString(),
      firstNonEmpty(
          payload['id']?.toString(), payload['_id']?.toString() ?? ''),
    );
    final jobReference = firstNonEmpty(
      payload['jobReference']?.toString(),
      firstNonEmpty(payload['jobRef']?.toString(), rawJobId),
    );
    final employerId = firstNonEmpty(
      payload['employerId']?.toString(),
      firstNonEmpty(payload['employer_id']?.toString(), ''),
    );
    final images = collectImageUrls(payload);

    return GlobalJob(
      id: rawJobId,
      jobReference: jobReference,
      employerId: employerId,
      title: '${payload['title'] ?? payload['jobTitle'] ?? 'Open Position'}',
      employer: employerName,
      country: '${payload['country'] ?? payload['location'] ?? 'Global'}',
      city: '${payload['city'] ?? payload['locationCity'] ?? 'Remote'}',
      employmentType: '${payload['employmentType'] ?? 'Full Time'}',
      jobType:
          '${payload['jobType'] ?? payload['employmentScope'] ?? 'International'}',
      isInternational: isInternational,
      industry: '${payload['industry'] ?? payload['category'] ?? 'General'}',
      salary: parseSalary([
        payload['salary'],
        payload['salaryAmount'],
        payload['expectedSalary'],
        payload['compensation'],
      ]),
      salaryType: '${payload['salaryType'] ?? ''}',
      currency: '${payload['currency'] ?? 'USD'}',
      vacancies: int.tryParse('${payload['vacancies'] ?? 1}') ?? 1,
      experience: '${payload['experience'] ?? '2+ years'}',
      education: '${payload['education'] ?? 'Any'}',
      skills: (payload['skills'] is List)
          ? List<String>.from(payload['skills'].map((item) => '$item'))
          : const [],
      languages: (payload['languages'] is List)
          ? List<String>.from(payload['languages'].map((item) => '$item'))
          : const [],
      description:
          '${payload['description'] ?? payload['jobDescription'] ?? 'Join our growing team.'}',
      images: images,
      position: '${payload['position'] ?? payload['jobPosition'] ?? ''}',
      workLocation: '${payload['workLocation'] ?? ''}',
      jobSummary: '${payload['jobSummary'] ?? ''}',
      expectedStartDate: '${payload['expectedStartDate'] ?? ''}',
      shareUrl: buildFrontendShareUrl(
        rawJobId.isNotEmpty ? rawJobId : 'job',
        '${payload['title'] ?? payload['jobTitle'] ?? 'Job Opportunity'}',
      ),
      benefits: (payload['benefits'] is List)
          ? List<String>.from(payload['benefits'].map((item) => '$item'))
          : const [],
      isFeatured: parseBool(payload['isFeatured']),
      isUrgent: parseBool(payload['isUrgent']),
      deadline:
          '${payload['deadline'] ?? payload['applicationDeadline'] ?? 'Open'}',
      requiredSkills: (payload['requiredSkills'] is List)
          ? List<String>.from(payload['requiredSkills'].map((item) => '$item'))
          : const [],
      qualifications: '${payload['qualifications'] ?? ''}',
      yearsOfExperience:
          int.tryParse('${payload['yearsOfExperience'] ?? 0}') ?? 0,
      educationLevel: '${payload['educationLevel'] ?? ''}',
      languagesRequired: (payload['languagesRequired'] is List)
          ? List<String>.from(
              payload['languagesRequired'].map((item) => '$item'))
          : const [],
      preferredNationalities: (payload['preferredNationalities'] is List)
          ? List<String>.from(
              payload['preferredNationalities'].map((item) => '$item'))
          : const [],
      preferredGender: '${payload['preferredGender'] ?? ''}',
      ageRangeMin: payload['ageRange'] is Map
          ? int.tryParse('${payload['ageRange']['min'] ?? 0}') ?? 0
          : 0,
      ageRangeMax: payload['ageRange'] is Map
          ? int.tryParse('${payload['ageRange']['max'] ?? 0}') ?? 0
          : 0,
      requirements: payload['requirements'] is Map
          ? Map<String, bool>.from(
              (payload['requirements'] as Map).map((key, value) => MapEntry(
                    '$key',
                    parseBool(value),
                  )))
          : const {},
      otherBenefits: (payload['otherBenefits'] is List)
          ? List<String>.from(payload['otherBenefits'].map((item) => '$item'))
          : const [],
      employerRating:
          double.tryParse('${payload['employerRating'] ?? 0}') ?? 0.0,
      employerVerified: parseBool(payload['employerVerified']),
      status: '${payload['status'] ?? ''}',
      viewsCount: int.tryParse('${payload['viewsCount'] ?? 0}') ?? 0,
      applicationsCount:
          int.tryParse('${payload['applicationsCount'] ?? 0}') ?? 0,
      shortlistedCount:
          int.tryParse('${payload['shortlistedCount'] ?? 0}') ?? 0,
      interviewedCount:
          int.tryParse('${payload['interviewedCount'] ?? 0}') ?? 0,
      hiredCount: int.tryParse('${payload['hiredCount'] ?? 0}') ?? 0,
      qualityScore: int.tryParse('${payload['qualityScore'] ?? 0}') ?? 0,
      postedDate: '${payload['postedDate'] ?? ''}',
      publishedAt: '${payload['publishedAt'] ?? ''}',
      expiresAt: '${payload['expiresAt'] ?? ''}',
      createdAt: '${payload['createdAt'] ?? ''}',
      updatedAt: '${payload['updatedAt'] ?? ''}',
      posterType: posterType,
      posterDisplayName: posterName,
      companyLogoUrl: companyLogoUrl,
      recruiterProfileImageUrl: recruiterProfileImageUrl,
      requiredDocuments: (payload['requiredDocuments'] is List)
          ? List<String>.from(
              payload['requiredDocuments'].map((item) => '$item'))
          : const [],
      jobCategory: jobCategory,
    );
  }
}

class GlobalCandidate {
  GlobalCandidate({
    required this.id,
    required this.name,
    required this.candidateCode,
    required this.preferredJob,
    required this.preferredCountry,
    required this.expectedSalary,
    required this.nationality,
    required this.age,
    required this.skills,
    required this.languages,
    required this.photoUrl,
    required this.verificationBadge,
    required this.matchScore,
  });

  final String id;
  final String name;
  final String candidateCode;
  final String preferredJob;
  final String preferredCountry;
  final String expectedSalary;
  final String nationality;
  final int age;
  final List<String> skills;
  final List<String> languages;
  final String? photoUrl;
  final String verificationBadge;
  final int matchScore;

  factory GlobalCandidate.fromJson(Map<String, dynamic> json) {
    return GlobalCandidate(
      id: '${json['id'] ?? json['_id'] ?? json['candidateId'] ?? ''}',
      name: '${json['name'] ?? json['fullName'] ?? 'Candidate'}',
      candidateCode:
          '${json['candidateCode'] ?? json['candidate_id'] ?? 'BC-000000'}',
      preferredJob:
          '${json['preferredJob'] ?? json['preferredJobPosition'] ?? 'Open to opportunities'}',
      preferredCountry:
          '${json['preferredCountry'] ?? json['country'] ?? 'Global'}',
      expectedSalary:
          '${json['expectedSalary'] ?? json['salary'] ?? 'Negotiable'}',
      nationality: '${json['nationality'] ?? json['country'] ?? 'Global'}',
      age: int.tryParse('${json['age'] ?? 0}') ?? 0,
      skills: (json['skills'] is List)
          ? List<String>.from(json['skills'].map((item) => '$item'))
          : const [],
      languages: (json['languages'] is List)
          ? List<String>.from(json['languages'].map((item) => '$item'))
          : const [],
      photoUrl:
          json['photoUrl']?.toString() ?? json['profilePhoto']?.toString(),
      verificationBadge:
          '${json['verificationBadge'] ?? json['verificationStatus'] ?? 'Verified'}',
      matchScore: int.tryParse('${json['matchScore'] ?? 0}') ?? 0,
    );
  }
}
