import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

/// UserService — handles all user profile operations.
/// Covers Flow #16 (Profile View) and profile management.
class UserService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ─── Profile Operations ────────────────────────────────────────

  /// Get current user's full profile data
  Future<UserModel?> getCurrentUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        debugPrint('No authenticated user found');
        return null;
      }

      final response = await _supabase
          .from('users')
          .select()
          .eq('user_id', userId)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      return null;
    }
  }

  /// Get any user's profile by ID (for team search, etc.)
  Future<UserModel?> getUserById(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('user_id', userId)
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching user by id: $e');
      return null;
    }
  }

  /// Search users by name or PRN (for team formation)
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .or('name.ilike.%$query%,prn.ilike.%$query%')
          .limit(20);

      return (response as List)
          .map((json) => UserModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }

  /// Update current user's profile
  Future<bool> updateUserProfile(Map<String, dynamic> updates) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      // Remove fields that shouldn't be updated directly
      updates.remove('user_id');
      updates.remove('created_at');
      updates.remove('current_year'); // auto-calculated by trigger

      await _supabase
          .from('users')
          .update(updates)
          .eq('user_id', userId);

      debugPrint('User profile updated');
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  // ─── Event Statistics (Flow #16) ───────────────────────────────

  /// Get user's event participation statistics
  Future<Map<String, int>> getUserEventStats() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        return {'Registered': 0, 'Attended': 0, 'Upcoming': 0, 'Missed': 0};
      }

      final participations = await _supabase
          .from('participate')
          .select('status')
          .eq('user_id', userId);

      int registered = participations.length;
      int attended = participations.where((p) => p['status'] == 'attended').length;
      int upcoming = participations.where((p) => p['status'] == 'upcoming').length;
      int missed = participations.where((p) => p['status'] == 'missed').length;

      return {
        'Registered': registered,
        'Attended': attended,
        'Upcoming': upcoming,
        'Missed': missed,
      };
    } catch (e) {
      debugPrint('Error fetching event stats: $e');
      return {'Registered': 0, 'Attended': 0, 'Upcoming': 0, 'Missed': 0};
    }
  }

  // ─── Event History (Flow #16) ──────────────────────────────────

  /// Get full participation history for current user
  Future<List<Map<String, dynamic>>> getEventHistory() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('participate')
          .select('*, events(*)')
          .eq('user_id', userId)
          .order('registered_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching event history: $e');
      return [];
    }
  }

  // ─── Certificates (Flow #15, #16) ─────────────────────────────

  /// Get all certificates for current user
  Future<List<Map<String, dynamic>>> getUserCertificates() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('certificates')
          .select('*, events(name, event_type, poster_url)')
          .eq('user_id', userId)
          .order('issued_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching certificates: $e');
      return [];
    }
  }
}
