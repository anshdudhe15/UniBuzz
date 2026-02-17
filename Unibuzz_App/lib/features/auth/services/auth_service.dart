import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// AuthService handles all authentication using Supabase Auth.
/// Uses email+password flow — NO OTP verification required.
/// Account becomes active immediately upon signup.
/// Passwords are hashed by Supabase (bcrypt) — never stored in plain text.
class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ─── Current user helpers ──────────────────────────────────────
  User? get currentUser => _supabase.auth.currentUser;
  String? get currentUserId => _supabase.auth.currentUser?.id;
  bool get isLoggedIn => _supabase.auth.currentUser != null;
  Session? get currentSession => _supabase.auth.currentSession;

  /// Listen to auth state changes (login/logout/token refresh)
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // ─── Student Sign-Up (Flow #1) ───────────────────────────────
  /// Creates account directly with password. No email verification.
  /// Profile is created automatically via DB trigger from metadata.
  ///
  /// [email] – college email for login
  /// [password] – min 6 chars, hashed by Supabase Auth (bcrypt)
  /// [userData] – profile fields: name, prn, phone_no, department, etc.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> userData,
  }) async {
    try {
      // Convert interests list to comma-separated string for metadata
      final metadata = Map<String, dynamic>.from(userData);
      if (metadata['interests'] is List) {
        metadata['interests'] = (metadata['interests'] as List).join(',');
      }

      // 1. Create auth user with metadata
      //    The DB trigger handle_auth_user_created will auto-create
      //    the public.users row with all fields from raw_user_meta_data.
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: metadata,
      );

      if (response.user == null) {
        throw Exception('Signup failed: No user returned');
      }

      debugPrint('Signup success: ${response.user!.id}');

      // 2. Ensure profile data is synced (trigger backup)
      try {
        final userId = response.user!.id;
        final profileData = <String, dynamic>{
          'user_id': userId,
          'name': userData['name'],
          'prn': userData['prn'],
          'phone_no': userData['phone_no'],
          'college_email': email,
          'personal_email': userData['personal_email'],
          'department': userData['department'],
          'division': userData['division'],
          'current_semester': userData['current_semester'],
          'passout_year': userData['passout_year'],
          'gender': userData['gender'],
        };

        if (userData['interests'] is List) {
          profileData['interests'] = userData['interests'];
        }

        profileData.removeWhere((key, value) => value == null);

        await _supabase.from('users').upsert(profileData);
        debugPrint('Profile synced');
      } catch (e) {
        debugPrint('Profile sync note: $e');
      }

      return response;
    } catch (e) {
      debugPrint('Signup Error: $e');
      rethrow;
    }
  }

  // ─── Verify OTP ─────────────────────────────────────────────
  Future<AuthResponse> verifyOtp({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        type: OtpType.signup,
        token: token,
        email: email,
      );
      debugPrint('OTP verified successfully');
      return response;
    } catch (e) {
      debugPrint('OTP verification error: $e');
      rethrow;
    }
  }

  // ─── Student Login (Flow #2) ─────────────────────────────────
  /// Login with email/phone + password.
  /// Password is validated server-side by Supabase Auth (bcrypt).
  /// Returns authenticated session with JWT token.
  Future<AuthResponse> signIn({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      AuthResponse response;

      // Detect if input is phone number or email
      if (emailOrPhone.startsWith('+')) {
        response = await _supabase.auth.signInWithPassword(
          phone: emailOrPhone,
          password: password,
        );
      } else {
        response = await _supabase.auth.signInWithPassword(
          email: emailOrPhone,
          password: password,
        );
      }

      if (response.user == null) {
        throw Exception('Login failed: Invalid credentials');
      }

      debugPrint('Login success: ${response.user!.id}');
      return response;
    } catch (e) {
      debugPrint('Login Error: $e');
      rethrow;
    }
  }

  // ─── Sign Out ────────────────────────────────────────────────
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
      debugPrint('Signed out');
    } catch (e) {
      debugPrint('Signout Error: $e');
      rethrow;
    }
  }

  // ─── Change Password ────────────────────────────────────────
  /// Verifies current password, then updates to new password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final email = currentUser?.email;
      if (email == null) throw Exception('No user logged in');

      // Re-authenticate to verify current password
      await _supabase.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );

      // Update to new password (hashed by Supabase)
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      debugPrint('Password changed');
    } catch (e) {
      debugPrint('Change Password Error: $e');
      rethrow;
    }
  }

  // ─── Password Reset ─────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      debugPrint('Reset email sent to $email');
    } catch (e) {
      debugPrint('Reset Password Error: $e');
      rethrow;
    }
  }

  // ─── Refresh Session ─────────────────────────────────────────
  Future<AuthResponse> refreshSession() async {
    try {
      final response = await _supabase.auth.refreshSession();
      debugPrint('Session refreshed');
      return response;
    } catch (e) {
      debugPrint('Refresh Session Error: $e');
      rethrow;
    }
  }
}
