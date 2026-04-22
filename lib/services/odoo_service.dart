import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/odoo_session.dart';

class OdooService {
  Future<OdooSession?> authenticate({
    required String url,
    required String database,
    required String username,
    required String password,
  }) async {
    try {
      final uri = Uri.parse('$url/web/session/authenticate');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'jsonrpc': '2.0',
          'method': 'call',
          'params': {
            'db': database,
            'login': username,
            'password': password,
          },
          'id': DateTime.now().millisecondsSinceEpoch,
        }),
      );

      print('Auth response [${response.statusCode}]: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);

        if (body.containsKey('error')) {
          final error = body['error'];
          final data = error['data'];
          final detail = (data is Map ? data['message'] : null)
              ?? error['message']
              ?? 'Unknown Odoo error';
          throw Exception(detail);
        }

        if (body.containsKey('result')) {
          final result = body['result'];

          if (result is Map<String, dynamic> && result['uid'] != null) {
            // Extract session_id from headers
            String sessionId = '';
            String? rawCookie = response.headers['set-cookie'];
            if (rawCookie != null) {
              final index = rawCookie.indexOf('session_id=');
              if (index != -1) {
                final endIndex = rawCookie.indexOf(';', index);
                sessionId = rawCookie.substring(
                  index + 11, // length of "session_id="
                  endIndex == -1 ? rawCookie.length : endIndex,
                );
              }
            }

            return OdooSession(
              sessionId: sessionId,
              uid: result['uid'],
              database: result['db'] ?? database,
              url: url,
              username: result['username'] ?? username,
              isInternalUser: result['is_internal_user'] ?? false,
            );
          }
        }
      }
      return null;
    } catch (e) {
      print('Odoo/JSON-RPC authentication error: $e');
      rethrow;
    }
  }
}
