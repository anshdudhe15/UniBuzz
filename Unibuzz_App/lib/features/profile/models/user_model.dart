class UserModel {
  final String userId;
  final String? name;
  final String? prn;
  final String? phoneNo;
  final String? collegeEmail;
  final String? personalEmail;
  final DateTime? dob;
  final String? department;
  final String? division;
  final int? currentSemester;
  final int? passoutYear;
  final List<String>? interests;
  final String? currentYear;
  final String? gender;

  UserModel({
    required this.userId,
    this.name,
    this.prn,
    this.phoneNo,
    this.collegeEmail,
    this.personalEmail,
    this.dob,
    this.department,
    this.division,
    this.currentSemester,
    this.passoutYear,
    this.interests,
    this.currentYear,
    this.gender,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'] as String,
      name: json['name'] as String?,
      prn: json['prn'] as String?,
      phoneNo: json['phone_no'] as String?,
      collegeEmail: json['college_email'] as String?,
      personalEmail: json['personal_email'] as String?,
      dob: json['dob'] != null ? DateTime.parse(json['dob']) : null,
      department: json['department'] as String?,
      division: json['division'] as String?,
      currentSemester: json['current_semester'] as int?,
      passoutYear: json['passout_year'] as int?,
      interests: json['interests'] != null 
          ? List<String>.from(json['interests']) 
          : null,
      currentYear: json['current_year'] as String?,
      gender: json['gender'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'prn': prn,
      'phone_no': phoneNo,
      'college_email': collegeEmail,
      'personal_email': personalEmail,
      'dob': dob?.toIso8601String(),
      'department': department,
      'division': division,
      'current_semester': currentSemester,
      'passout_year': passoutYear,
      'interests': interests,
      'current_year': currentYear,
      'gender': gender,
    };
  }
}
