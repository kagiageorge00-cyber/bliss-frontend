import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_client.dart';
import '../models/agent_model.dart';

class AgentService {
  AgentService({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<AgentProfile?> loadStoredProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('agent_profile');
    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      final decoded = jsonDecode(jsonString) as Map<String, dynamic>;
      return AgentProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> persistProfile(AgentProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('agent_profile', jsonEncode(profile.toJson()));
    _client.setAuthToken(await _readToken());
  }

  Future<String?> _readToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('agent_token');
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('agent_token');
    await prefs.remove('agent_profile');
  }

  Future<Map<String, dynamic>> login(
      {required String identifier, required String password}) async {
    final response =
        await _client.loginAgent(identifier: identifier, password: password);
    if (response['success'] == true) {
      final agentJson = response['agent'];
      if (agentJson is Map<String, dynamic>) {
        final profile = AgentProfile.fromJson(agentJson);
        final prefs = await SharedPreferences.getInstance();
        final token = response['token']?.toString();
        if (token != null && token.isNotEmpty) {
          await prefs.setString('agent_token', token);
          _client.setAuthToken(token);
        }
        await prefs.setString('agent_profile', jsonEncode(profile.toJson()));
      }
    }
    return response;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> body) async {
    final response = await _client.registerAgent(body);
    if (response['success'] == true) {
      final agentJson = response['agent'];
      if (agentJson is Map<String, dynamic>) {
        final profile = AgentProfile.fromJson(agentJson);
        final prefs = await SharedPreferences.getInstance();
        final token = response['token']?.toString();
        if (token != null && token.isNotEmpty) {
          await prefs.setString('agent_token', token);
          _client.setAuthToken(token);
        }
        await prefs.setString('agent_profile', jsonEncode(profile.toJson()));
      }
    }
    return response;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    final response = await _client.updateAgentProfile(body);
    if (response['success'] == true) {
      final agentJson = response['agent'];
      if (agentJson is Map<String, dynamic>) {
        final profile = AgentProfile.fromJson(agentJson);
        await persistProfile(profile);
      }
    }
    return response;
  }

  Future<Map<String, dynamic>> loadDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }
    final response = await _client.getAgentDashboard();
    if (response['success'] == true &&
        response['dashboard'] is Map<String, dynamic>) {
      return response['dashboard'] as Map<String, dynamic>;
    }
    return response;
  }

  Future<List<AgentReferral>> loadReferrals() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    try {
      final response = await _client.getAgentReferrals();
      if (response['success'] == true && response['referrals'] is List) {
        final referrals = (response['referrals'] as List)
            .map((e) => AgentReferral.fromJson(e as Map<String, dynamic>))
            .toList();
        await _persistReferrals(referrals);
        return referrals;
      }
    } catch (_) {}

    return _loadStoredReferrals();
  }

  Future<Map<String, dynamic>> registerLead({
    required String leadType,
    required String name,
    required String email,
    required String phone,
    required String country,
    required AgentProfile agent,
    required bool contactPermissionConfirmed,
    String? notes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    final body = {
      'leadType': leadType,
      'name': name,
      'email': email,
      'phone': phone,
      'country': country,
      'notes': notes ?? '',
      'contactPermissionConfirmed': contactPermissionConfirmed,
    };

    final response = await _client.registerAgentLead(body);
    if (response['success'] != true) return response;

    final referral = AgentReferral(
      id: response['referral']?['id']?.toString() ??
          response['referralId']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      type: leadType,
      status: response['success'] == true ? 'Registered' : 'Pending',
      createdAt: response['createdAt']?.toString() ?? 'Just now',
      referralCode: agent.referralCode,
      referredByAgentName: agent.fullName,
      referredByAgentId: agent.id,
      email: email,
      phone: phone,
    );
    final referrals = await _loadStoredReferrals();
    referrals.insert(0, referral);
    await _persistReferrals(referrals);
    return response;
  }

  Future<List<AgentReferral>> _loadStoredReferrals() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList('agent_referrals');
    if (stored == null || stored.isEmpty) return const <AgentReferral>[];

    return stored
        .where((value) => value.isNotEmpty)
        .map((value) {
          try {
            final decoded = jsonDecode(value);
            if (decoded is Map<String, dynamic>) {
              return AgentReferral.fromJson(decoded);
            }
          } catch (_) {}
          return null;
        })
        .whereType<AgentReferral>()
        .toList();
  }

  Future<void> _persistReferrals(List<AgentReferral> referrals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'agent_referrals',
      referrals.map((referral) => jsonEncode(referral.toJson())).toList(),
    );
  }

  Future<List<AgentCommission>> loadCommissions() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    final response = await _client.getAgentCommissions();
    if (response['success'] == true && response['commissions'] is List) {
      return (response['commissions'] as List)
          .map((e) => AgentCommission.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return const <AgentCommission>[];
  }

  Future<List<AgentNotificationItem>> loadNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    final response = await _client.getAgentNotifications();
    if (response['success'] == true && response['notifications'] is List) {
      return (response['notifications'] as List)
          .map((e) => AgentNotificationItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return const <AgentNotificationItem>[];
  }

  Future<List<LeaderboardEntry>> loadLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('agent_token');
    if (token != null && token.isNotEmpty) {
      _client.setAuthToken(token);
    }

    final response = await _client.getAgentDashboard();
    if (response['success'] == true &&
        response['dashboard'] is Map<String, dynamic>) {
      final dashboard = response['dashboard'] as Map<String, dynamic>;
      if (dashboard['leaderboard'] is List) {
        return (dashboard['leaderboard'] as List)
            .map((e) => LeaderboardEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    }

    return const <LeaderboardEntry>[];
  }
}
