class OdooSession {
  final String sessionId;
  final int uid;
  final String database;
  final String url;
  final String username;

  OdooSession({
    required this.sessionId,
    required this.uid,
    required this.database,
    required this.url,
    required this.username,
  });

  Map<String, dynamic> toJson() => {
        'sessionId': sessionId,
        'uid': uid,
        'database': database,
        'url': url,
        'username': username,
      };

  factory OdooSession.fromJson(Map<String, dynamic> json) => OdooSession(
        sessionId: json['sessionId'] ?? '',
        uid: json['uid'] ?? 0,
        database: json['database'] ?? '',
        url: json['url'] ?? '',
        username: json['username'] ?? '',
      );
}
