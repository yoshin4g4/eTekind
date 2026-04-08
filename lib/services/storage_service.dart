import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/login_credential.dart';

class StorageService {
  static const String _kCredentialsKey = 'saved_credentials';
  static const String _kSessionKey = 'active_session';

  Future<void> saveCredential(LoginCredential credential) async {
    final prefs = await SharedPreferences.getInstance();
    List<LoginCredential> credentials = await getCredentials();

    // Remove existing if any (update flow)
    credentials.removeWhere((c) =>
        c.url == credential.url &&
        c.database == credential.database &&
        c.username == credential.username);

    credentials.add(credential);

    await prefs.setString(_kCredentialsKey,
        jsonEncode(credentials.map((e) => e.toJson()).toList()));
  }

  Future<List<LoginCredential>> getCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_kCredentialsKey);

    if (jsonStr == null) return [];

    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => LoginCredential.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> removeCredential(LoginCredential credential) async {
    final prefs = await SharedPreferences.getInstance();
    List<LoginCredential> credentials = await getCredentials();

    credentials.removeWhere((c) =>
        c.url == credential.url &&
        c.database == credential.database &&
        c.username == credential.username);

    await prefs.setString(_kCredentialsKey,
        jsonEncode(credentials.map((e) => e.toJson()).toList()));
  }

  Future<void> saveSession(Map<String, dynamic> sessionData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSessionKey, jsonEncode(sessionData));
  }

  Future<Map<String, dynamic>?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonStr = prefs.getString(_kSessionKey);
    if (jsonStr == null) return null;
    return jsonDecode(jsonStr);
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kSessionKey);
  }
}
