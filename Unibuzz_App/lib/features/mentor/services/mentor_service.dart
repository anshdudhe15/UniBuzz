import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mentor_model.dart';

class MentorService {
  final _supabase = Supabase.instance.client;

  /// Get all verified mentors
  Future<List<MentorModel>> getAllMentors() async {
    try {
      final response = await _supabase
          .from('admins')
          .select('''
            admin_id,
            name,
            email,
            admin_type,
            verified,
            created_at,
            mentor_profiles!inner(
              admin_id,
              department,
              specialization,
              qualification,
              years_experience,
              about,
              achievements,
              image_url
            )
          ''')
          .eq('admin_type', 'mentor')
          .eq('verified', true)
          .order('created_at', ascending: false);

      final List<MentorModel> mentors = (response as List).map((item) {
        // Merge admin data with mentor_profile data
        final mentorProfile = item['mentor_profiles'];
        return MentorModel.fromJson({
          'mentor_id': mentorProfile['admin_id'],
          'admin_id': item['admin_id'],
          'name': item['name'],
          'email': item['email'],
          'department': mentorProfile['department'],
          'verified': item['verified'],
          'created_at': item['created_at'],
          'specialization': mentorProfile['specialization'],
          'qualification': mentorProfile['qualification'],
          'years_experience': mentorProfile['years_experience'],
          'about': mentorProfile['about'],
          'achievements': mentorProfile['achievements'],
          'image_url': mentorProfile['image_url'],
        });
      }).toList();

      return mentors;
    } catch (e) {
      debugPrint('Error fetching mentors: $e');
      rethrow;
    }
  }

  /// Get mentor by ID
  Future<MentorModel?> getMentorById(String mentorId) async {
    try {
      final response = await _supabase
          .from('admins')
          .select('''
            admin_id,
            name,
            email,
            admin_type,
            verified,
            created_at,
            mentor_profiles!inner(
              admin_id,
              department,
              specialization,
              qualification,
              years_experience,
              about,
              achievements,
              image_url
            )
          ''')
          .eq('admin_type', 'mentor')
          .eq('mentor_profiles.admin_id', mentorId)
          .single();

      final mentorProfile = response['mentor_profiles'];
      return MentorModel.fromJson({
        'mentor_id': mentorProfile['admin_id'],
        'admin_id': response['admin_id'],
        'name': response['name'],
        'email': response['email'],
        'department': mentorProfile['department'],
        'verified': response['verified'],
        'created_at': response['created_at'],
        'specialization': mentorProfile['specialization'],
        'qualification': mentorProfile['qualification'],
        'years_experience': mentorProfile['years_experience'],
        'about': mentorProfile['about'],
        'achievements': mentorProfile['achievements'],
        'image_url': mentorProfile['image_url'],
      });
    } catch (e) {
      debugPrint('Error fetching mentor by ID: $e');
      return null;
    }
  }

  /// Search mentors by name, specialization, or email
  Future<List<MentorModel>> searchMentors(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      
      final response = await _supabase
          .from('admins')
          .select('''
            admin_id,
            name,
            email,
            admin_type,
            verified,
            created_at,
            mentor_profiles!inner(
              admin_id,
              department,
              specialization,
              qualification,
              years_experience,
              about,
              achievements,
              image_url
            )
          ''')
          .eq('admin_type', 'mentor')
          .eq('verified', true)
          .or('name.ilike.%$lowerQuery%,email.ilike.%$lowerQuery%')
          .order('created_at', ascending: false);

      final List<MentorModel> mentors = (response as List).map((item) {
        final mentorProfile = item['mentor_profiles'];
        return MentorModel.fromJson({
          'mentor_id': mentorProfile['admin_id'],
          'admin_id': item['admin_id'],
          'name': item['name'],
          'email': item['email'],
          'department': mentorProfile['department'],
          'verified': item['verified'],
          'created_at': item['created_at'],
          'specialization': mentorProfile['specialization'],
          'qualification': mentorProfile['qualification'],
          'years_experience': mentorProfile['years_experience'],
          'about': mentorProfile['about'],
          'achievements': mentorProfile['achievements'],
          'image_url': mentorProfile['image_url'],
        });
      }).toList();

      return mentors;
    } catch (e) {
      debugPrint('Error searching mentors: $e');
      rethrow;
    }
  }

  /// Get mentors by specialization
  Future<List<MentorModel>> getMentorsBySpecialization(String specialization) async {
    try {
      final response = await _supabase
          .from('admins')
          .select('''
            admin_id,
            name,
            email,
            admin_type,
            verified,
            created_at,
            mentor_profiles!inner(
              admin_id,
              department,
              specialization,
              qualification,
              years_experience,
              about,
              achievements,
              image_url
            )
          ''')
          .eq('admin_type', 'mentor')
          .eq('verified', true)
          .ilike('mentor_profiles.specialization', '%$specialization%')
          .order('created_at', ascending: false);

      final List<MentorModel> mentors = (response as List).map((item) {
        final mentorProfile = item['mentor_profiles'];
        return MentorModel.fromJson({
          'mentor_id': mentorProfile['admin_id'],
          'admin_id': item['admin_id'],
          'name': item['name'],
          'email': item['email'],
          'department': mentorProfile['department'],
          'verified': item['verified'],
          'created_at': item['created_at'],
          'specialization': mentorProfile['specialization'],
          'qualification': mentorProfile['qualification'],
          'years_experience': mentorProfile['years_experience'],
          'about': mentorProfile['about'],
          'achievements': mentorProfile['achievements'],
          'image_url': mentorProfile['image_url'],
        });
      }).toList();

      return mentors;
    } catch (e) {
      debugPrint('Error fetching mentors by specialization: $e');
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // MENTORSHIP REQUESTS (Flow #10)
  // ═══════════════════════════════════════════════════════════════

  /// Request mentorship from a mentor (student → mentor)
  /// Creates a mentees row with accepted=false
  Future<bool> requestMentorship({
    required String mentorAdminId,
    String? teamId,
    String? message,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase.from('mentees').insert({
        'mentor_id': mentorAdminId,
        'entity_type': 'user',
        'entity_id': userId,
        'team_id': teamId,
        'accepted': false,
      });

      debugPrint('Mentorship requested');
      return true;
    } catch (e) {
      debugPrint('Error requesting mentorship: $e');
      return false;
    }
  }

  /// Check if current user has already requested this mentor
  Future<bool> hasPendingRequest(String mentorAdminId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      final response = await _supabase
          .from('mentees')
          .select('mentee_id')
          .eq('mentor_id', mentorAdminId)
          .eq('entity_id', userId);

      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get mentors who accepted current user
  Future<List<MentorModel>> getMyMentors() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('mentees')
          .select('mentor_id, accepted, admins!inner(*, mentor_profiles!inner(specialization, qualification, years_experience, about, achievements, department, image_url))')
          .eq('entity_id', userId)
          .eq('accepted', true);

      return (response as List).map((item) {
        final admin = item['admins'];
        final mentorProfile = admin['mentor_profiles'];
        return MentorModel.fromJson({
          'mentor_id': admin['admin_id'],
          'admin_id': admin['admin_id'],
          'name': admin['name'],
          'email': admin['email'],
          'department': mentorProfile['department'],
          'verified': admin['verified'],
          'created_at': admin['created_at'],
          'specialization': mentorProfile['specialization'],
          'qualification': mentorProfile['qualification'],
          'years_experience': mentorProfile['years_experience'],
          'about': mentorProfile['about'],
          'achievements': mentorProfile['achievements'],
          'image_url': mentorProfile['image_url'],
        });
      }).toList();
    } catch (e) {
      debugPrint('Error fetching my mentors: $e');
      return [];
    }
  }
}
