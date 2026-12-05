import 'package:flutter/foundation.dart';
import '../models/candidate_model.dart';
import 'api_client.dart';

class CandidateService extends ChangeNotifier {
  CandidateService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  List<CandidateModel> _candidates = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalCandidates = 0;
  String? _lastError;

  // Getters
  List<CandidateModel> get candidates => _candidates;
  bool get isLoading => _isLoading;
  int get totalCandidates => _totalCandidates;
  String? get lastError => _lastError;
  bool get hasMorePages => _currentPage * 20 < _totalCandidates;

  /// Fetch candidates with filters
  Future<void> fetchCandidates({
    int page = 1,
    int limit = 20,
    String? searchQuery,
    String? country,
    String? position,
    String? status,
    bool refresh = false,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final list = await _apiClient.getMarketplaceCandidates(
        page: page,
        limit: limit,
        searchQuery: searchQuery,
        country: country,
        position: position,
        status: status,
      );

      if (list.isNotEmpty) {
        if (refresh || page == 1) {
          _candidates = [];
        }
        final newCandidates = list
            .whereType<Map<String, dynamic>>()
            .map((c) => CandidateModel.fromJson(c))
            .toList();
        _candidates.addAll(newCandidates);
        _currentPage = page;
        _totalCandidates = list.length;
        _lastError = null;
      } else {
        if (refresh || page == 1) {
          _candidates = [];
        }
        _lastError = null;
      }
    } catch (e) {
      _lastError = e.toString().replaceFirst('Bad state: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get single candidate profile
  Future<Map<String, dynamic>> getCandidateProfile(String candidateId) async {
    try {
      final response =
          await _apiClient.getMarketplaceCandidateProfile(candidateId);

      final candidate = response['data'] ?? response['candidate'];
      if (response['success'] == true && candidate is Map) {
        return {
          'success': true,
          'candidate': Map<String, dynamic>.from(candidate),
        };
      } else {
        return {
          'success': false,
          'error': response['error'] ?? 'Failed to fetch candidate profile',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Error: $e',
      };
    }
  }

  /// Save candidate as favorite
  Future<bool> saveCandidateAsFavorite(String candidateId) async {
    try {
      final response = await _apiClient.saveCandidateAsFavorite(candidateId);
      return response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error saving candidate: $e');
      }
      return false;
    }
  }

  /// Remove candidate from favorites
  Future<bool> removeCandidateFromFavorites(String candidateId) async {
    try {
      final response =
          await _apiClient.removeCandidateFromFavorites(candidateId);
      return response['success'] == true;
    } catch (e) {
      if (kDebugMode) {
        print('Error removing candidate: $e');
      }
      return false;
    }
  }

  /// Load more candidates
  Future<void> loadMoreCandidates() async {
    if (hasMorePages && !_isLoading) {
      await fetchCandidates(page: _currentPage + 1);
    }
  }

  /// Clear candidates
  void clearCandidates() {
    _candidates.clear();
    _currentPage = 1;
    notifyListeners();
  }
}
