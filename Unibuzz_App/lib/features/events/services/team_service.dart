import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// TeamService — handles team formation (Flow #9).
/// Create teams, add members, link to events and mentors.
class TeamService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Create a new team for an event
  Future<String?> createTeam({
    required String teamName,
    required String eventId,
    String? mentorId,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _supabase.from('teams').insert({
        'team_name': teamName,
        'event_id': eventId,
        'mentor_id': mentorId,
        'created_by': userId,
      }).select('team_id').single();

      final teamId = response['team_id'] as String;

      // Auto-add creator as team leader
      await _supabase.from('team_members').insert({
        'team_id': teamId,
        'user_id': userId,
        'role': 'leader',
      });

      debugPrint('Team created: $teamId');
      return teamId;
    } catch (e) {
      debugPrint('Error creating team: $e');
      return null;
    }
  }

  /// Add a member to a team
  Future<bool> addTeamMember({
    required String teamId,
    required String userId,
    String role = 'member',
  }) async {
    try {
      await _supabase.from('team_members').insert({
        'team_id': teamId,
        'user_id': userId,
        'role': role,
      });

      debugPrint('Member added to team');
      return true;
    } catch (e) {
      debugPrint('Error adding member: $e');
      return false;
    }
  }

  /// Remove a member from a team
  Future<bool> removeTeamMember({
    required String teamId,
    required String userId,
  }) async {
    try {
      await _supabase
          .from('team_members')
          .delete()
          .eq('team_id', teamId)
          .eq('user_id', userId);

      debugPrint('Member removed from team');
      return true;
    } catch (e) {
      debugPrint('Error removing member: $e');
      return false;
    }
  }

  /// Get team details with members
  Future<Map<String, dynamic>?> getTeamDetails(String teamId) async {
    try {
      final response = await _supabase
          .from('teams')
          .select('*, team_members(*, users(name, prn, department))')
          .eq('team_id', teamId)
          .single();

      return response;
    } catch (e) {
      debugPrint('Error fetching team: $e');
      return null;
    }
  }

  /// Get teams for an event
  Future<List<Map<String, dynamic>>> getTeamsForEvent(String eventId) async {
    try {
      final response = await _supabase
          .from('teams')
          .select('*, team_members(*, users(name, prn))')
          .eq('event_id', eventId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching event teams: $e');
      return [];
    }
  }

  /// Get current user's teams
  Future<List<Map<String, dynamic>>> getUserTeams() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('team_members')
          .select('role, teams(*, events(name, event_type))')
          .eq('user_id', userId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching user teams: $e');
      return [];
    }
  }

  /// Search users for team member addition
  Future<List<Map<String, dynamic>>> searchUsersForTeam(String query) async {
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      final response = await _supabase
          .from('users')
          .select('user_id, name, prn, department, college_email')
          .or('name.ilike.%$query%,prn.ilike.%$query%')
          .limit(10);

      // Exclude current user
      return (response as List)
          .where((u) => u['user_id'] != currentUserId)
          .toList()
          .cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }
}
