class EventModel {
  final String eventId;
  final String? clubId;
  final String name;
  final String? description;
  final String? eventType;
  final String? posterUrl;
  final bool isPaid;
  final double feeAmount;
  final int minMembers;
  final int maxMembers;
  final String? eventPlace;
  final String? mode;
  final int participantsCount;
  final int roundsCount;
  final List<dynamic>? roundsJson;
  final DateTime? createdAt;

  EventModel({
    required this.eventId,
    this.clubId,
    required this.name,
    this.description,
    this.eventType,
    this.posterUrl,
    this.isPaid = false,
    this.feeAmount = 0,
    this.minMembers = 1,
    this.maxMembers = 1,
    this.eventPlace,
    this.mode = 'offline',
    this.participantsCount = 0,
    this.roundsCount = 1,
    this.roundsJson,
    this.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      eventId: json['event_id'] as String,
      clubId: json['club_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      eventType: json['event_type'] as String?,
      posterUrl: json['poster_url'] as String?,
      isPaid: json['is_paid'] as bool? ?? false,
      feeAmount: (json['fee_amount'] as num?)?.toDouble() ?? 0,
      minMembers: json['min_members'] as int? ?? 1,
      maxMembers: json['max_members'] as int? ?? 1,
      eventPlace: json['event_place'] as String?,
      mode: json['mode'] as String? ?? 'offline',
      participantsCount: json['participants_count'] as int? ?? 0,
      roundsCount: json['rounds_count'] as int? ?? 1,
      roundsJson: json['rounds_json'] as List<dynamic>?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'event_id': eventId,
      'club_id': clubId,
      'name': name,
      'description': description,
      'event_type': eventType,
      'poster_url': posterUrl,
      'is_paid': isPaid,
      'fee_amount': feeAmount,
      'min_members': minMembers,
      'max_members': maxMembers,
      'event_place': eventPlace,
      'mode': mode,
      'participants_count': participantsCount,
      'rounds_count': roundsCount,
      'rounds_json': roundsJson,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Helper getters for UI (for backwards compatibility with old widgets)
  String get id => eventId; // Legacy compatibility
  String get category => eventType?.toUpperCase() ?? 'EVENT';
  
  String get venue => eventPlace ?? 'TBA';
  
  String get imageUrl => posterUrl ?? 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600&q=80';
  
  bool get isTeamEvent => maxMembers > 1;
  
  // Getters for compatibility with old mock data structure
  String get title => name; // Maps name to title
  
  String get date => dateFormatted;
  
  String get time => timeFormatted;
  
  double get fee => feeAmount;
  
  int get minTeamSize => minMembers;
  
  int get maxTeamSize => maxMembers;
  
  String get organizer => clubId ?? '';
  
  String get timeLeft => ''; // Can be calculated based on rounds if needed
  
  List<dynamic> get prizes => []; // Would need separate prizes table

  bool get isInterested => false;

  bool get isEndingSoon => false;

  String get about => description ?? '';

  List<String> get rules => const [];

  String get department => clubId ?? 'General';
  
  String get dateFormatted {
    if (roundsJson == null || roundsJson!.isEmpty) return 'TBA';
    try {
      final firstRound = roundsJson![0];
      final start = DateTime.parse(firstRound['start']);
      return '${start.day}/${start.month}/${start.year}';
    } catch (e) {
      if (createdAt != null) {
        return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
      }
      return 'TBA';
    }
  }
  
  String get timeFormatted {
    if (roundsJson == null || roundsJson!.isEmpty) return 'TBA';
    try {
      final firstRound = roundsJson![0];
      final start = DateTime.parse(firstRound['start']);
      return '${start.hour}:${start.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'TBA';
    }
  }
}
