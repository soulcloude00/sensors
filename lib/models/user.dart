class User {
  final String id;
  final String name;
  final AuthType authType;
  final List<double>? faceEmbedding; // For face recognition
  final DateTime enrolledAt;

  User({
    required this.id,
    required this.name,
    required this.authType,
    this.faceEmbedding,
    DateTime? enrolledAt,
  }) : enrolledAt = enrolledAt ?? DateTime.now();

  // For fingerprint users, we don't store biometric data
  // The device handles fingerprint matching

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'authType': authType.toString(),
      'faceEmbedding': faceEmbedding,
      'enrolledAt': enrolledAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      authType: AuthType.values.firstWhere(
        (e) => e.toString() == json['authType'],
      ),
      faceEmbedding: json['faceEmbedding'] != null
          ? List<double>.from(json['faceEmbedding'])
          : null,
      enrolledAt: DateTime.parse(json['enrolledAt']),
    );
  }
}

enum AuthType {
  fingerprint,
  face,
}
