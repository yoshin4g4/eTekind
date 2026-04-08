class LoginCredential {
  final String url;
  final String database;
  final String username;
  final String password; // Note: In production, consider encrypting this

  LoginCredential({
    required this.url,
    required this.database,
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'url': url,
        'database': database,
        'username': username,
        'password': password,
      };

  factory LoginCredential.fromJson(Map<String, dynamic> json) =>
      LoginCredential(
        url: json['url'],
        database: json['database'],
        username: json['username'],
        password: json['password'],
      );
}
