class User {
  final String uid;
  final String email;
  final String? displayName;
  final DateTime createdAt;

  User({
    required this.uid,
    required this.email,
    this.displayName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'],
      email: map['email'],
      displayName: map['displayName'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
