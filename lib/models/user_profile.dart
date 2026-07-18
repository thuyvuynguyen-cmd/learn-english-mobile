class UserProfile {
  final String id;
  final String? email;
  final String accountType;
  final int generateUsedCount;
  final int ttsUsedCount;
  final int currentStreak;
  final int longestStreak;

  UserProfile({
    required this.id,
    required this.email,
    required this.accountType,
    required this.generateUsedCount,
    required this.ttsUsedCount,
    required this.currentStreak,
    required this.longestStreak,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String?,
      accountType: (json['account_type'] as String?) ?? 'free',
      generateUsedCount: (json['generate_used_count'] as int?) ?? 0,
      ttsUsedCount: (json['tts_used_count'] as int?) ?? 0,
      currentStreak: (json['current_streak'] as int?) ?? 0,
      longestStreak: (json['longest_streak'] as int?) ?? 0,
    );
  }
}

class AccountLimits {
  final String name;
  final int? maxTtsCalls;
  final int? maxGenerateCalls;

  AccountLimits({
    required this.name,
    required this.maxTtsCalls,
    required this.maxGenerateCalls,
  });

  factory AccountLimits.fromJson(Map<String, dynamic> json) {
    return AccountLimits(
      name: json['name'] as String,
      maxTtsCalls: json['max_tts_calls'] as int?,
      maxGenerateCalls: json['max_generate_calls'] as int?,
    );
  }
}
