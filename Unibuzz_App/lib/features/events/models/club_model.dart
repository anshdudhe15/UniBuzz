class ClubModel {
  final String clubId;
  final String name;
  final String? hostAdminId;
  final String? department;
  final String? passCode;
  final String? mentorId;
  final String? aboutClub;
  final bool approvedByMentor;
  final DateTime? createdAt;
  final String? logoUrl;
  final List<String>? achievements;
  final int memberCount;
  // Joined fields from mentor (admins table)
  final String? mentorName;

  ClubModel({
    required this.clubId,
    required this.name,
    this.hostAdminId,
    this.department,
    this.passCode,
    this.mentorId,
    this.aboutClub,
    this.approvedByMentor = false,
    this.createdAt,
    this.logoUrl,
    this.achievements,
    this.memberCount = 0,
    this.mentorName,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) {
    // Handle mentor name from joined admins data
    String? mentorName;
    if (json['mentor'] != null && json['mentor'] is Map) {
      mentorName = json['mentor']['name'] as String?;
    } else {
      mentorName = json['mentor_name'] as String?;
    }

    return ClubModel(
      clubId: json['club_id'] as String,
      name: json['name'] as String,
      hostAdminId: json['host_admin_id'] as String?,
      department: json['department'] as String?,
      passCode: json['pass_code'] as String?,
      mentorId: json['mentor_id'] as String?,
      aboutClub: json['about_club'] as String?,
      approvedByMentor: json['approved_by_mentor'] as bool? ?? false,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      logoUrl: json['logo_url'] as String?,
      achievements: json['achievements'] != null
          ? List<String>.from(json['achievements'] as List)
          : null,
      memberCount: json['member_count'] as int? ?? 0,
      mentorName: mentorName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'club_id': clubId,
      'name': name,
      'host_admin_id': hostAdminId,
      'department': department,
      'pass_code': passCode,
      'mentor_id': mentorId,
      'about_club': aboutClub,
      'approved_by_mentor': approvedByMentor,
      'created_at': createdAt?.toIso8601String(),
      'logo_url': logoUrl,
      'achievements': achievements,
      'member_count': memberCount,
    };
  }

  // Helper getters for UI
  String get safeLogoUrl =>
      logoUrl ?? 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?w=400&q=80';

  String get departmentLabel => department?.replaceAll('_', ' ') ?? 'General';

  String get aboutText => aboutClub ?? 'No description available yet.';

  String get memberCountLabel {
    if (memberCount >= 1000) return '${(memberCount / 1000).toStringAsFixed(1)}K';
    return '$memberCount';
  }
}
