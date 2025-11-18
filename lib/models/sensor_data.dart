class SensorData {
  final String userId;
  final DateTime timestamp;
  final bool isPresent; // capteur PIR
  final bool isKeyboardActive;
  final bool isMouseActive;
  final String? currentSite;
  final bool isDistractingSite;

  SensorData({
    required this.userId,
    required this.timestamp,
    required this.isPresent,
    required this.isKeyboardActive,
    required this.isMouseActive,
    this.currentSite,
    required this.isDistractingSite,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'timestamp': timestamp.toIso8601String(),
      'isPresent': isPresent,
      'isKeyboardActive': isKeyboardActive,
      'isMouseActive': isMouseActive,
      'currentSite': currentSite,
      'isDistractingSite': isDistractingSite,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      userId: map['userId'],
      timestamp: DateTime.parse(map['timestamp']),
      isPresent: map['isPresent'],
      isKeyboardActive: map['isKeyboardActive'],
      isMouseActive: map['isMouseActive'],
      currentSite: map['currentSite'],
      isDistractingSite: map['isDistractingSite'],
    );
  }
}
