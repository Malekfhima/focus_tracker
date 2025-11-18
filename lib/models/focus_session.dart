class FocusSession {
  final String id;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final int targetDuration; // en minutes
  final int actualDuration; // en minutes
  final int distractionCount;
  final double concentrationScore; // 0.0 à 1.0
  final List<String> distractingSites;
  final bool isCompleted;

  FocusSession({
    required this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.targetDuration,
    required this.actualDuration,
    required this.distractionCount,
    required this.concentrationScore,
    required this.distractingSites,
    required this.isCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'targetDuration': targetDuration,
      'actualDuration': actualDuration,
      'distractionCount': distractionCount,
      'concentrationScore': concentrationScore,
      'distractingSites': distractingSites,
      'isCompleted': isCompleted,
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'],
      userId: map['userId'],
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      targetDuration: map['targetDuration'],
      actualDuration: map['actualDuration'],
      distractionCount: map['distractionCount'],
      concentrationScore: map['concentrationScore'].toDouble(),
      distractingSites: List<String>.from(map['distractingSites']),
      isCompleted: map['isCompleted'],
    );
  }
}
