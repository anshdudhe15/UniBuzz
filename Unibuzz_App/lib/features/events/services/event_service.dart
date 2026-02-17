import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/event_model.dart';
import '../models/club_model.dart';

/// EventService — complete event-driven data flow.
/// Handles: event display (Flow #7), registration (Flow #8),
/// real-time sync (Flow #17), and club operations (Flow #5).
class EventService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ═══════════════════════════════════════════════════════════════
  // EVENT QUERIES (Flow #7 — Event Display in App)
  // ═══════════════════════════════════════════════════════════════

  /// Get all active events ordered by newest first
  Future<List<EventModel>> getAllEvents({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching events: $e');
      return [];
    }
  }

  /// Get events filtered by type (technical, cultural, sports, etc.)
  Future<List<EventModel>> getEventsByType(String type) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('event_type', type)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching events by type: $e');
      return [];
    }
  }

  /// Get events by multiple types (e.g. cultural + musical + dance)
  Future<List<EventModel>> getEventsByTypes(List<String> types) async {
    try {
      final filter = types.map((t) => 'event_type.eq.$t').join(',');
      final response = await _supabase
          .from('events')
          .select()
          .or(filter)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching events by types: $e');
      return [];
    }
  }

  /// Get upcoming events (events with future round dates)
  Future<List<EventModel>> getUpcomingEvents({int limit = 10}) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      // Filter client-side for events with future dates
      final events = (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();

      final now = DateTime.now();
      final upcoming = events.where((e) {
        if (e.roundsJson == null || e.roundsJson!.isEmpty) return true;
        try {
          final lastRound = e.roundsJson!.last;
          final end = DateTime.parse(lastRound['end'] ?? lastRound['start']);
          return end.isAfter(now);
        } catch (_) {
          return true;
        }
      }).toList();

      return upcoming.take(limit).toList();
    } catch (e) {
      debugPrint('Error fetching upcoming events: $e');
      return [];
    }
  }

  /// Get events ending soon (within next 3 days)
  Future<List<EventModel>> getEndingSoonEvents({int limit = 5}) async {
    try {
      final all = await getAllEvents(limit: 100);
      final now = DateTime.now();
      final threeDaysFromNow = now.add(const Duration(days: 3));

      return all.where((e) {
        if (e.roundsJson == null || e.roundsJson!.isEmpty) return false;
        try {
          final firstRound = e.roundsJson![0];
          final start = DateTime.parse(firstRound['start']);
          return start.isAfter(now) && start.isBefore(threeDaysFromNow);
        } catch (_) {
          return false;
        }
      }).take(limit).toList();
    } catch (e) {
      debugPrint('Error fetching ending soon events: $e');
      return [];
    }
  }

  /// Get trending events (most participants)
  Future<List<EventModel>> getTrendingEvents({int limit = 5}) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .order('participants_count', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching trending events: $e');
      return [];
    }
  }

  /// Get events matching user's interests
  Future<List<EventModel>> getEventsForInterests(List<String> interests) async {
    try {
      if (interests.isEmpty) return getAllEvents();

      // Map user interests to event types
      final typeMap = <String, List<String>>{
        'hackathon': ['technical'],
        'coding': ['technical', 'workshop'],
        'AI': ['technical', 'session'],
        'web development': ['technical', 'workshop'],
        'dance': ['dance', 'cultural'],
        'cultural': ['cultural', 'musical', 'dance', 'art'],
        'music': ['musical'],
        'art': ['art'],
        'sports': ['sports'],
        'cricket': ['sports'],
        'gaming': ['gaming'],
        'esports': ['gaming'],
        'workshop': ['workshop', 'session'],
        'session': ['session'],
        'design': ['art', 'workshop'],
        'robotics': ['technical'],
        'fest': ['fest'],
      };

      final eventTypes = <String>{};
      for (final interest in interests) {
        final mapped = typeMap[interest.toLowerCase()];
        if (mapped != null) {
          eventTypes.addAll(mapped);
        }
      }

      if (eventTypes.isEmpty) return getAllEvents();

      return getEventsByTypes(eventTypes.toList());
    } catch (e) {
      debugPrint('Error fetching interest events: $e');
      return [];
    }
  }

  /// Get single event by ID
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('event_id', eventId)
          .single();

      return EventModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching event: $e');
      return null;
    }
  }

  /// Get events by club
  Future<List<EventModel>> getEventsByClub(String clubId) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .eq('club_id', clubId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching events by club: $e');
      return [];
    }
  }

  /// Search events by name or description
  Future<List<EventModel>> searchEvents(String query) async {
    try {
      final response = await _supabase
          .from('events')
          .select()
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => EventModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error searching events: $e');
      return [];
    }
  }

  /// Get total event stats (for stats banner)
  Future<Map<String, int>> getEventStats() async {
    try {
      final events = await _supabase
          .from('events')
          .select('event_id, participants_count');

      final total = events.length;
      final totalParticipants = (events as List)
          .fold<int>(0, (sum, e) => sum + ((e['participants_count'] as int?) ?? 0));

      return {
        'total': total,
        'attended': totalParticipants,
        'active': total,
      };
    } catch (e) {
      debugPrint('Error fetching event stats: $e');
      return {'total': 0, 'attended': 0, 'active': 0};
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // EVENT REGISTRATION (Flow #8)
  // ═══════════════════════════════════════════════════════════════

  /// Register current user for an event.
  /// Triggers auto-create:
  ///   1. event_registrations row
  ///   2. participate row (via trigger)
  ///   3. participants_count increment (via trigger)
  ///   4. notification (via trigger)
  Future<bool> registerForEvent(String eventId, {String? teamId}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        debugPrint('No authenticated user');
        return false;
      }

      final data = <String, dynamic>{
        'event_id': eventId,
        'user_id': userId,
      };

      if (teamId != null) {
        data['team_id'] = teamId;
      }

      await _supabase.from('event_registrations').insert(data);

      debugPrint('Registered for event $eventId');
      return true;
    } catch (e) {
      debugPrint('Error registering: $e');
      return false;
    }
  }

  /// Unregister current user from an event.
  /// Triggers auto-remove:
  ///   1. event_registrations deletion
  ///   2. participate row removal (via trigger)
  ///   3. participants_count decrement (via trigger)
  Future<bool> unregisterFromEvent(String eventId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      await _supabase
          .from('event_registrations')
          .delete()
          .eq('event_id', eventId)
          .eq('user_id', userId);

      debugPrint('Unregistered from event $eventId');
      return true;
    } catch (e) {
      debugPrint('Error unregistering: $e');
      return false;
    }
  }

  /// Check if current user is registered for an event
  Future<bool> isUserRegistered(String eventId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      final response = await _supabase
          .from('event_registrations')
          .select('registration_id')
          .eq('event_id', eventId)
          .eq('user_id', userId);

      return response.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking registration: $e');
      return false;
    }
  }

  /// Get current user's registered events
  Future<List<EventModel>> getUserRegisteredEvents() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .from('event_registrations')
          .select('event_id, events(*)')
          .eq('user_id', userId)
          .order('registered_at', ascending: false);

      return (response as List)
          .where((item) => item['events'] != null)
          .map((item) => EventModel.fromJson(item['events']))
          .toList();
    } catch (e) {
      debugPrint('Error fetching registered events: $e');
      return [];
    }
  }

  /// Get registration count for an event
  Future<int> getRegistrationCount(String eventId) async {
    try {
      final response = await _supabase
          .from('events')
          .select('participants_count')
          .eq('event_id', eventId)
          .single();

      return response['participants_count'] as int? ?? 0;
    } catch (e) {
      debugPrint('Error fetching registration count: $e');
      return 0;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // CLUB METHODS (Flow #5)
  // ═══════════════════════════════════════════════════════════════

  /// Get all approved clubs
  Future<List<ClubModel>> getAllClubs() async {
    try {
      final response = await _supabase
          .from('clubs')
          .select()
          .eq('approved_by_mentor', true)
          .order('name');

      return (response as List)
          .map((json) => ClubModel.fromJson(json))
          .toList();
    } catch (e) {
      debugPrint('Error fetching clubs: $e');
      return [];
    }
  }

  /// Get club by ID
  Future<ClubModel?> getClubById(String clubId) async {
    try {
      final response = await _supabase
          .from('clubs')
          .select()
          .eq('club_id', clubId)
          .single();

      return ClubModel.fromJson(response);
    } catch (e) {
      debugPrint('Error fetching club: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════
  // REAL-TIME SUBSCRIPTIONS (Flow #17)
  // ═══════════════════════════════════════════════════════════════

  /// Subscribe to event changes (new events, updates)
  RealtimeChannel subscribeToEvents(void Function(List<EventModel>) onData) {
    return _supabase
        .channel('public:events')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'events',
          callback: (payload) async {
            // Refetch all events on any change
            final events = await getAllEvents();
            onData(events);
          },
        )
        .subscribe();
  }

  /// Subscribe to registration changes for a specific event
  RealtimeChannel subscribeToEventRegistrations(
    String eventId,
    void Function(int count) onCountChange,
  ) {
    return _supabase
        .channel('public:event_registrations:$eventId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'event_registrations',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'event_id',
            value: eventId,
          ),
          callback: (payload) async {
            final count = await getRegistrationCount(eventId);
            onCountChange(count);
          },
        )
        .subscribe();
  }

  /// Unsubscribe from a realtime channel
  void unsubscribe(RealtimeChannel channel) {
    _supabase.removeChannel(channel);
  }
}
