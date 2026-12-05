import 'package:flutter/foundation.dart';
import '../models/dashboard_stats_model.dart';
import 'api_client.dart';

class DashboardService extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  DashboardStatsModel? _stats;
  bool _isLoading = false;
  String? _lastError;

  // Getters
  DashboardStatsModel? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  /// Fetch dashboard statistics
  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.getDashboardStats();

      if (response['success'] == true && response['data'] != null) {
        _stats = DashboardStatsModel.fromJson(response['data']);
        _lastError = null;
      } else {
        _lastError = response['error'] ?? 'Failed to fetch dashboard stats';
      }
    } catch (e) {
      _lastError = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh dashboard (useful for periodic updates)
  Future<void> refreshDashboard() async {
    await fetchDashboardStats();
  }

  /// Reset stats
  void clearStats() {
    _stats = null;
    _lastError = null;
    notifyListeners();
  }
}
