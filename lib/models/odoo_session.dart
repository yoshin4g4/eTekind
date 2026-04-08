class OdooSession {
  final String sessionId;
  final int uid;
  final String database;
  final String url;
  final String username;
  final bool isInternalUser;

  OdooSession({
    required this.sessionId,
    required this.uid,
    required this.database,
    required this.url,
    required this.username,
    this.isInternalUser = false,
  });

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'uid': uid,
        'database': database,
        'url': url,
        'username': username,
        'isInternalUser': isInternalUser,
      };

  factory OdooSession.fromJson(Map<String, dynamic> json) => OdooSession(
        sessionId: json['sessionId'] ?? '',
        uid: json['uid'] ?? 0,
        database: json['database'] ?? '',
        url: json['url'] ?? '',
        username: json['username'] ?? '',
        isInternalUser: json['isInternalUser'] ?? false,
      );
}
