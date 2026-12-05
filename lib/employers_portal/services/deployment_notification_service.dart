/// Deployment stage notifications that go to staff, candidate, and employer
/// Each notification includes context, who receives it, and what action they should take
library;

class DeploymentNotification {
  final String deploymentId;
  final String
      stage; // payment_received, payment_approved, contract_requested, etc.
  final String? staffId;
  final String candidateId;
  final String employerId;

  DeploymentNotification({
    required this.deploymentId,
    required this.stage,
    this.staffId,
    required this.candidateId,
    required this.employerId,
  });
}

class DeploymentNotificationService {
  /// Stage: PAYMENT_RECEIVED
  /// Action: Staff verifies payment manually
  /// Recipient: STAFF
  static Map<String, dynamic> paymentReceivedForStaff({
    required String deploymentId,
    required String candidateName,
    required String jobPosition,
    required double amount,
  }) {
    return {
      'title': 'Payment Received - Manual Verification Required',
      'message':
          'Payment received for $candidateName ($jobPosition). Amount: \$$amount. Please verify and approve.',
      'notificationType': 'action_required',
      'category': 'payment_verification',
      'priority': 'high',
      'actionUrl': '/staff/deployments/$deploymentId/verify-payment',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: PAYMENT_APPROVED
  /// Action: Employer proceeds to contract generation
  /// Recipient: EMPLOYER & CANDIDATE
  static Map<String, dynamic> paymentApprovedForEmployer({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Payment Approved ✓',
      'message':
          'Your payment has been verified and approved. You can now proceed to generate the employment contract with $candidateName.',
      'notificationType': 'success',
      'category': 'payment_approved',
      'priority': 'high',
      'actionUrl': '/employer/deployments/$deploymentId/generate-contract',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> paymentApprovedForCandidate({
    required String deploymentId,
    required String employerName,
  }) {
    return {
      'title': 'Deployment Payment Confirmed',
      'message':
          'Great news! Your deployment payment has been confirmed by $employerName. Contract generation will begin shortly.',
      'notificationType': 'info',
      'category': 'payment_approved',
      'priority': 'high',
      'actionUrl': '/candidate/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: CONTRACT_UPLOADED
  /// Action: Staff reviews, other party uploads theirs
  /// Recipient: STAFF, OTHER PARTY (Candidate if Employer uploaded, Employer if Candidate uploaded)
  static Map<String, dynamic> contractUploadedForStaff({
    required String deploymentId,
    required String uploaderName,
    required String uploaderType, // 'employer' or 'candidate'
  }) {
    return {
      'title': 'Contract Uploaded by $uploaderName',
      'message':
          '$uploaderType has uploaded their version of the employment contract. Awaiting other party...',
      'notificationType': 'info',
      'category': 'contract_uploaded',
      'priority': 'medium',
      'actionUrl': '/staff/deployments/$deploymentId/review-contract',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> contractUploadedForOtherParty({
    required String deploymentId,
    required String uploaderName,
    required String partyType, // 'employer' or 'candidate'
  }) {
    return {
      'title': '$uploaderName Uploaded Contract',
      'message':
          '$uploaderName has uploaded the employment contract. Please review and upload your version.',
      'notificationType': 'action_required',
      'category': 'contract_upload_required',
      'priority': 'high',
      'actionUrl': '/shared/deployments/$deploymentId/contract-review',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: CONTRACT_WITNESSED
  /// Action: Documents unlock, proceed to visa upload
  /// Recipient: ALL THREE PARTIES (Staff, Employer, Candidate)
  static Map<String, dynamic> contractWitnessedForStaff({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Contract Witnessed & Approved',
      'message':
          'Employment contract for $candidateName has been witnessed and is now approved. Documents will unlock shortly.',
      'notificationType': 'success',
      'category': 'contract_witnessed',
      'priority': 'high',
      'actionUrl': '/staff/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> contractWitnessedForEmployer({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Contract Approved ✓',
      'message':
          'The employment contract for $candidateName has been approved. You can now upload visa documents.',
      'notificationType': 'action_required',
      'category': 'documents_upload_required',
      'priority': 'high',
      'actionUrl': '/employer/deployments/$deploymentId/upload-documents',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> contractWitnessedForCandidate({
    required String deploymentId,
  }) {
    return {
      'title': 'Employment Contract Approved',
      'message':
          'Your employment contract has been reviewed and approved. Your visa documents will soon be available.',
      'notificationType': 'success',
      'category': 'contract_witnessed',
      'priority': 'medium',
      'actionUrl': '/candidate/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: DOCUMENTS_UNLOCKED
  /// Action: Employer begins visa document upload
  /// Recipient: EMPLOYER
  static Map<String, dynamic> documentsUnlockedForEmployer({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Candidate Documents Available',
      'message':
          'Documents for $candidateName are now available. Please download and use them for visa application.',
      'notificationType': 'action_required',
      'category': 'visa_documents_available',
      'priority': 'high',
      'actionUrl': '/employer/deployments/$deploymentId/documents',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: VISA_DOCUMENTS_UPLOADED
  /// Action: Candidate confirms, Staff reviews
  /// Recipient: CANDIDATE, STAFF
  static Map<String, dynamic> visaDocumentsUploadedForCandidate({
    required String deploymentId,
    required String employerName,
  }) {
    return {
      'title': 'Visa Documents Uploaded',
      'message':
          '$employerName has uploaded your visa documents. Please review and confirm they are correct.',
      'notificationType': 'action_required',
      'category': 'visa_documents_confirm_required',
      'priority': 'high',
      'actionUrl': '/candidate/deployments/$deploymentId/confirm-documents',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> visaDocumentsUploadedForStaff({
    required String deploymentId,
    required String candidateName,
    required String employerName,
  }) {
    return {
      'title': 'Visa Documents Submitted',
      'message':
          '$employerName has uploaded visa documents for $candidateName. Awaiting candidate confirmation.',
      'notificationType': 'info',
      'category': 'visa_documents_submitted',
      'priority': 'medium',
      'actionUrl': '/staff/deployments/$deploymentId/review-documents',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> visaDocumentsUploadedForEmployer({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Visa Documents Submitted',
      'message':
          'Your visa documents for $candidateName have been uploaded. Awaiting candidate and staff confirmation.',
      'notificationType': 'info',
      'category': 'visa_documents_submitted',
      'priority': 'medium',
      'actionUrl': '/employer/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: VISA_DOCUMENTS_CONFIRMED
  /// Action: Staff proceeds with visa application
  /// Recipient: STAFF, EMPLOYER, CANDIDATE
  static Map<String, dynamic> visaDocumentsConfirmedForStaff({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Visa Documents Confirmed',
      'message':
          '$candidateName has confirmed all visa documents. Ready to proceed with visa application.',
      'notificationType': 'action_required',
      'category': 'visa_application_ready',
      'priority': 'high',
      'actionUrl': '/staff/deployments/$deploymentId/submit-visa',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> visaDocumentsConfirmedForEmployer({
    required String deploymentId,
    required String candidateName,
  }) {
    return {
      'title': 'Visa Documents Confirmed',
      'message':
          '$candidateName has confirmed all visa documents. Staff will proceed with visa application.',
      'notificationType': 'success',
      'category': 'visa_documents_confirmed',
      'priority': 'medium',
      'actionUrl': '/employer/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  static Map<String, dynamic> visaDocumentsConfirmedForCandidate({
    required String deploymentId,
  }) {
    return {
      'title': 'Documents Confirmed',
      'message':
          'You have successfully confirmed your visa documents. Staff will now proceed with the visa application.',
      'notificationType': 'success',
      'category': 'visa_documents_confirmed',
      'priority': 'medium',
      'actionUrl': '/candidate/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Stage: TICKET_UPLOADED
  /// Action: Deployment ready
  /// Recipient: ALL THREE PARTIES
  static Map<String, dynamic> ticketUploadedForAll({
    required String deploymentId,
    required String candidateName,
    required String flightDate,
  }) {
    return {
      'title': 'Flight Ticket Ready - Deployment Approved ✓',
      'message':
          'Flight ticket for $candidateName has been uploaded. Departure: $flightDate. Deployment is approved!',
      'notificationType': 'success',
      'category': 'deployment_ready',
      'priority': 'high',
      'actionUrl': '/shared/deployments/$deploymentId',
      'entityType': 'deployment',
      'entityId': deploymentId,
    };
  }

  /// Helper to send to multiple recipients
  static Future<void> notifyAllParties({
    required String deploymentId,
    required String staffId,
    required String candidateId,
    required String employerId,
    required List<Map<String, dynamic>> notifications,
  }) async {
    // TODO: Implement backend call to send notifications to:
    // - Staff via admin notification
    // - Candidate via candidate notification
    // - Employer via employer notification
  }
}
