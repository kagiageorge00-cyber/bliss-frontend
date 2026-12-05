class CandidateAuthService {
  CandidateAuthService._();

  static final CandidateAuthService instance = CandidateAuthService._();

  String? currentCandidateId;
  String? currentPassword;

  bool get isAuthenticated => currentCandidateId != null;

  void signIn({required String uniqueId, required String password}) {
    currentCandidateId = uniqueId.trim();
    currentPassword = password;
  }

  void signOut() {
    currentCandidateId = null;
    currentPassword = null;
  }
}
