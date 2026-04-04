class UserProfile {
  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final String cefrLevel;
  final String role;
  final int streakDays;
  final List<String> interests;
  final bool hasPassword;
  final bool hasGoogle;
  final int readingGoalDaily;
  final int? notificationHour;

  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.avatarUrl,
    required this.cefrLevel,
    required this.role,
    required this.streakDays,
    required this.interests,
    required this.hasPassword,
    required this.hasGoogle,
    required this.readingGoalDaily,
    required this.notificationHour,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      cefrLevel: json['cefr_level'] as String,
      role: json['role'] as String,
      streakDays: json['streak_days'] as int? ?? 0,
      interests: List<String>.from(json['interests'] as List? ?? []),
      hasPassword: json['has_password'] as bool? ?? true,
      hasGoogle: json['has_google'] as bool? ?? false,
      readingGoalDaily: json['reading_goal_daily'] as int? ?? 2,
      notificationHour: json['notification_hour'] as int?,
    );
  }
}
