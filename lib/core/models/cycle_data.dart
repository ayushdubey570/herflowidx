class CycleData {
  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final int cycleLength;
  final int periodDuration;
  final List<String> symptoms;
  final Map<String, int> moodRatings;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CycleData({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.cycleLength,
    required this.periodDuration,
    this.symptoms = const [],
    this.moodRatings = const {},
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  CycleData copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    int? cycleLength,
    int? periodDuration,
    List<String>? symptoms,
    Map<String, int>? moodRatings,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CycleData(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodDuration: periodDuration ?? this.periodDuration,
      symptoms: symptoms ?? this.symptoms,
      moodRatings: moodRatings ?? this.moodRatings,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'cycleLength': cycleLength,
      'periodDuration': periodDuration,
      'symptoms': symptoms,
      'moodRatings': moodRatings,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CycleData.fromJson(Map<String, dynamic> json) {
    return CycleData(
      id: json['id'] ?? '',
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      cycleLength: json['cycleLength'] ?? 28,
      periodDuration: json['periodDuration'] ?? 5,
      symptoms: List<String>.from(json['symptoms'] ?? []),
      moodRatings: Map<String, int>.from(json['moodRatings'] ?? {}),
      notes: json['notes'],
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  String getCurrentPhase() {
    final now = DateTime.now();
    final daysSinceStart = now.difference(startDate).inDays;
    final cycleDay = daysSinceStart % cycleLength + 1;

    if (cycleDay <= periodDuration) {
      return 'period';
    } else if (cycleDay >= (cycleLength / 2) - 2 &&
        cycleDay <= (cycleLength / 2) + 2) {
      return 'ovulation';
    } else if (cycleDay > periodDuration && cycleDay < (cycleLength / 2) - 2) {
      return 'fertile';
    } else {
      return 'luteal';
    }
  }

  int getCurrentCycleDay() {
    final now = DateTime.now();
    final daysSinceStart = now.difference(startDate).inDays;
    return daysSinceStart % cycleLength + 1;
  }
}
