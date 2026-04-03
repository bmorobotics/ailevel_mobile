class UserProfile {
  final String id;
  final String email;
  final String? fullName;
  final String? avatarUrl;
  final String cefrLevel;
  final String role;
  final int streakDays;
  final List<String> interests;

  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.avatarUrl,
    required this.cefrLevel,
    required this.role,
    required this.streakDays,
    required this.interests,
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
    );
  }
}
