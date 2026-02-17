import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// NotificationService — handles all notification operations.
/// Notifications are auto-created by DB triggers for:
///   - New events (Flow #6)
///   - Event registration (Flow #8)
///   - Certificate issuance (Flow #15)
///   - Attendance updates (Flow #14)
class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get all notifications for current user
  Future<List<Map<String, dynamic>>> getNotifications({int limit = 50}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('notifications')
          .select('*, events(name, event_type, poster_url)')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching notifications: $e');
      return [];
    }
  }

  /// Get unread notification count
  Future<int> getUnreadCount() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return 0;

      final response = await _supabase
          .from('notifications')
          .select('notification_id')
          .eq('user_id', userId)
          .eq('is_read', false);

      return response.length;
    } catch (e) {
      debugPrint('Error fetching unread count: $e');
      return 0;
    }
  }

  /// Mark a notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('notification_id', notificationId);

      return true;
    } catch (e) {
      debugPrint('Error marking notification: $e');
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);

      return true;
    } catch (e) {
      debugPrint('Error marking all read: $e');
      return false;
    }
  }

  /// Subscribe to new notifications in real-time (Flow #17)
  RealtimeChannel subscribeToNotifications(
    void Function(Map<String, dynamic> notification) onNew,
  ) {
    final userId = _supabase.auth.currentUser?.id;
    
    return _supabase
        .channel('notifications:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: userId != null
              ? PostgresChangeFilter(
                  type: PostgresChangeFilterType.eq,
                  column: 'user_id',
                  value: userId,
                )
              : null,
          callback: (payload) {
            onNew(payload.newRecord);
          },
        )
        .subscribe();
  }

  /// Unsubscribe from notifications channel
  void unsubscribe(RealtimeChannel channel) {
    _supabase.removeChannel(channel);
  }
}
