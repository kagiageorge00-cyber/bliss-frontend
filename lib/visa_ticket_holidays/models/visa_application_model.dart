class VisaApplicationModel {
  const VisaApplicationModel({
    required this.id,
    required this.applicantName,
    required this.destinationCountry,
    required this.visaType,
    required this.submittedAt,
    required this.status,
    required this.assignedStaff,
    required this.applicationNumber,
    required this.expectedCompletionDate,
  });

  final String id;
  final String applicantName;
  final String destinationCountry;
  final String visaType;
  final DateTime submittedAt;
  final String status;
  final String assignedStaff;
  final String applicationNumber;
  final DateTime expectedCompletionDate;
}
