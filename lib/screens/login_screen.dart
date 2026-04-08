import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../services/odoo_service.dart';
import '../services/storage_service.dart';
import '../models/login_credential.dart';
import '../utils/constants.dart';
import 'webview_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _urlController = TextEditingController(text: 'https://demo.odoo.com');
  final _dbController = TextEditingController(text: 'demo');
  final _usernameController = TextEditingController(text: 'admin');
  final _passwordController = TextEditingController(text: 'admin');

  bool _saveLogin = true;
  bool _isLoading = false;
  String? _errorMessage;

  final OdooService _odooService = OdooService();
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    // Check if we can pre-fill from a recently used credential?
    // Or just let user open Saved Logins.
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final url = _urlController.text.trim();
    final db = _dbController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final session = await _odooService.authenticate(
        url: url,
        database: db,
        username: username,
        password: password,
      );

      if (session != null) {
        // Auth success
        if (_saveLogin) {
          await _storageService.saveCredential(LoginCredential(
            url: url,
            database: db,
            username: username,
            password: password,
          ));
        }

        // Save active session
        await _storageService.saveSession({
          'url': url,
          'database': db,
          'username': username,
          'uid': session.uid,
          'session_id': session.sessionId,
          'password': password,
        });

        // Inject cookie immediately
        final cookieManager = CookieManager.instance();
        final urlUri = WebUri(url);
        final domain = urlUri.host;

        await cookieManager.deleteAllCookies(); // Clear old cookies first
        await cookieManager.setCookie(
          url: urlUri,
          name: 'session_id',
          value: session.sessionId,
          domain: domain,
          path: '/',
          isSecure: urlUri.scheme == 'https',
          isHttpOnly: true,
        );

        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => WebViewScreen(initialUrl: url),
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              'Authentication failed. Please check your credentials.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection error: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSavedLogins() async {
    final credentials = await _storageService.getCredentials();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Saved Logins', style: AppTextStyles.heading),
            const SizedBox(height: 10),
            Expanded(
              child: credentials.isEmpty
                  ? const Center(child: Text('No saved logins found.'))
                  : ListView.builder(
                      itemCount: credentials.length,
                      itemBuilder: (context, index) {
                        final cred = credentials[index];
                        return ListTile(
                          title: Text('${cred.url} (${cred.database})'),
                          subtitle: Text(cred.username),
                          onTap: () {
                            _urlController.text = cred.url;
                            _dbController.text = cred.database;
                            _usernameController.text = cred.username;
                            _passwordController.text = cred.password;
                            Navigator.pop(context);
                          },
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await _storageService.removeCredential(cred);
                              if (!context.mounted) return;
                              Navigator.pop(context);
                              _showSavedLogins(); // Re-open to refresh
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Saved Logins',
            onPressed: _showSavedLogins,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo or Header
                const Icon(Icons.lock_outline,
                    size: 64, color: AppColors.primary),
                const SizedBox(height: 24),

                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 20),
                    color: Colors.red.shade100,
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                TextFormField(
                  controller: _urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    hintText: 'https://your-odoo-instance.com',
                    prefixIcon: Icon(Icons.link),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter URL'
                      : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _dbController,
                  decoration: const InputDecoration(
                    labelText: 'Database',
                    prefixIcon: Icon(Icons.storage),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter Database'
                      : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Email / Username',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter Username'
                      : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter Password'
                      : null,
                ),
                const SizedBox(height: 16),

                CheckboxListTile(
                  title: const Text('Save Login'),
                  value: _saveLogin,
                  onChanged: (val) {
                    setState(() {
                      _saveLogin = val ?? true;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        )
                      : const Text('Login', style: TextStyle(fontSize: 16)),
                ),

                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: _showSavedLogins,
                  icon: const Icon(Icons.history),
                  label: const Text('Saved Logins'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
