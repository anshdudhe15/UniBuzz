import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/club_model.dart';

class ClubService {
  final _supabase = Supabase.instance.client;

  /// Get all approved clubs with mentor name joined
  Future<List<ClubModel>> getAllClubs() async {
    try {
      final response = await _supabase
          .from('clubs')
          .select('''
            *,
            mentor:admins!clubs_mentor_id_fkey(name)
          ''')
          .eq('approved_by_mentor', true)
          .order('name', ascending: true);

      return (response as List).map((item) => ClubModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint('Error fetching clubs: $e');
      // Fallback: query without join in case FK name differs
      try {
        final fallback = await _supabase
            .from('clubs')
            .select('*')
            .eq('approved_by_mentor', true)
            .order('name', ascending: true);

        return (fallback as List).map((item) => ClubModel.fromJson(item)).toList();
      } catch (e2) {
        debugPrint('Error fetching clubs (fallback): $e2');
        rethrow;
      }
    }
  }

  /// Get a single club by ID
  Future<ClubModel?> getClubById(String clubId) async {
    try {
      final response = await _supabase
          .from('clubs')
          .select('''
            *,
            mentor:admins!clubs_mentor_id_fkey(name)
          ''')
          .eq('club_id', clubId)
          .single();

      return ClubModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching club by ID: $e');
      return null;
    }
  }

  /// Search clubs by name or department
  Future<List<ClubModel>> searchClubs(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      final response = await _supabase
          .from('clubs')
          .select('''
            *,
            mentor:admins!clubs_mentor_id_fkey(name)
          ''')
          .eq('approved_by_mentor', true)
          .or('name.ilike.%$lowerQuery%,about_club.ilike.%$lowerQuery%')
          .order('name', ascending: true);

      return (response as List).map((item) => ClubModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint('Error searching clubs: $e');
      rethrow;
    }
  }

  /// Get clubs filtered by department
  Future<List<ClubModel>> getClubsByDepartment(String department) async {
    try {
      final response = await _supabase
          .from('clubs')
          .select('''
            *,
            mentor:admins!clubs_mentor_id_fkey(name)
          ''')
          .eq('approved_by_mentor', true)
          .eq('department', department)
          .order('name', ascending: true);

      return (response as List).map((item) => ClubModel.fromJson(item)).toList();
    } catch (e) {
      debugPrint('Error fetching clubs by department: $e');
      rethrow;
    }
  }
}
