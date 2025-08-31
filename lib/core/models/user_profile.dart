class UserProfile {
  final String id;
  final String nickname;
  final String? email;
  final String? avatarUrl;
  final int age;
  final double? weight;
  final double? height;
  final int averageCycleLength;
  final int averagePeriodDuration;
  final List<String> medications;
  final List<String> healthConditions;
  final Map<String, bool> notificationPreferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.nickname,
    this.email,
    this.avatarUrl,
    required this.age,
    this.weight,
    this.height,
    this.averageCycleLength = 28,
    this.averagePeriodDuration = 5,
    this.medications = const [],
    this.healthConditions = const [],
    this.notificationPreferences = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile copyWith({
    String? id,
    String? nickname,
    String? email,
    String? avatarUrl,
    int? age,
    double? weight,
    double? height,
    int? averageCycleLength,
    int? averagePeriodDuration,
    List<String>? medications,
    List<String>? healthConditions,
    Map<String, bool>? notificationPreferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodDuration:
          averagePeriodDuration ?? this.averagePeriodDuration,
      medications: medications ?? this.medications,
      healthConditions: healthConditions ?? this.healthConditions,
      notificationPreferences:
          notificationPreferences ?? this.notificationPreferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'email': email,
      'avatarUrl': avatarUrl,
      'age': age,
      'weight': weight,
      'height': height,
      'averageCycleLength': averageCycleLength,
      'averagePeriodDuration': averagePeriodDuration,
      'medications': medications,
      'healthConditions': healthConditions,
      'notificationPreferences': notificationPreferences,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      nickname: json['nickname'] ?? '',
      email: json['email'],
      avatarUrl: json['avatarUrl'],
      age: json['age'] ?? 25,
      weight: json['weight']?.toDouble(),
      height: json['height']?.toDouble(),
      averageCycleLength: json['averageCycleLength'] ?? 28,
      averagePeriodDuration: json['averagePeriodDuration'] ?? 5,
      medications: List<String>.from(json['medications'] ?? []),
      healthConditions: List<String>.from(json['healthConditions'] ?? []),
      notificationPreferences:
          Map<String, bool>.from(json['notificationPreferences'] ?? {}),
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  static UserProfile getDefault() {
    return UserProfile(
      id: 'default_user',
      nickname: 'Sarah',
      age: 28,
      averageCycleLength: 28,
      averagePeriodDuration: 5,
      notificationPreferences: {
        'period_reminder': true,
        'ovulation_reminder': true,
        'late_period_alert': true,
        'cycle_insights': true,
        'educational_content': false,
      },
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
