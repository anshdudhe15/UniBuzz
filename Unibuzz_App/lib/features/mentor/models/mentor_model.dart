class MentorModel {
  final String mentorId;
  final String adminId;
  final String name;
  final String email;
  final String? department;
  final String? specialization;
  final String? qualification;
  final int? yearsExperience;
  final String? about;
  final List<String>? achievements;
  final String? imageUrl;
  final bool verified;
  final DateTime? createdAt;

  // UI helpers
  int get menteeCount => 0; // Will be calculated from mentees table
  double get rating => 4.5; // Default rating, can be calculated from reviews

  MentorModel({
    required this.mentorId,
    required this.adminId,
    required this.name,
    required this.email,
    this.department,
    this.specialization,
    this.qualification,
    this.yearsExperience,
    this.about,
    this.achievements,
    this.imageUrl,
    this.verified = false,
    this.createdAt,
  });

  factory MentorModel.fromJson(Map<String, dynamic> json) {
    return MentorModel(
      mentorId: json['mentor_id'] ?? '',
      adminId: json['admin_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      department: json['department']?.toString(),
      specialization: json['specialization']?.toString(),
      qualification: json['qualification']?.toString(),
      yearsExperience: json['years_experience'] as int?,
      about: json['about']?.toString(),
      achievements: json['achievements'] != null 
          ? List<String>.from(json['achievements'] as List)
          : null,
      imageUrl: json['image_url']?.toString(),
      verified: json['verified'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mentor_id': mentorId,
      'admin_id': adminId,
      'name': name,
      'email': email,
      'department': department,
      'specialization': specialization,
      'qualification': qualification,
      'years_experience': yearsExperience,
      'about': about,
      'achievements': achievements,
      'image_url': imageUrl,
      'verified': verified,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // Helper getters for UI
  String get designation => qualification ?? 'Mentor';
  String get profession => specialization ?? department ?? 'Professional';
  int get experience => yearsExperience ?? 0;
    List<String> get expertise => achievements ?? [];
    List<String> get specializations => specialization != null 
      ? [specialization!] 
      : [];

    String get departmentLabel => department ?? 'General';

    String get safeImageUrl => imageUrl ?? 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&q=80';

    String get aboutText => about ?? 'No bio provided yet.';

    String get experienceLabel => '${yearsExperience ?? 0} yrs experience';
}
