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

  // Selection
  String _selectedSystem = 'ERP'; // 'ERP' or 'CMMS'

  // Controllers
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _saveLogin = true;
  bool _isLoading = false;
  String? _errorMessage;

  final OdooService _odooService = OdooService();
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _loadSavedCredential();
  }

  Future<void> _loadSavedCredential() async {
    final credentials = await _storageService.getCredentials();
    if (credentials.isNotEmpty) {
      final cred = credentials.last;
      if (mounted) {
        setState(() {
          if (cred.url.contains('cmms') || cred.database.contains('CMMS')) {
            _selectedSystem = 'CMMS';
          } else {
            _selectedSystem = 'ERP';
          }
          _usernameController.text = cred.username;
          _passwordController.text = cred.password;
        });
      }
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final url = _selectedSystem == 'ERP' 
        ? 'https://jayateknik.co.id' 
        : 'https://cmms.jayateknik.co.id';
    final db = _selectedSystem == 'ERP' 
        ? 'PROD_JTI' 
        : 'JTI_CMMS';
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

        final targetUrl = session.isInternalUser ? '$url/web' : '$url/my';

        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => WebViewScreen(initialUrl: targetUrl),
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
                            setState(() {
                              if (cred.url.contains('cmms') || cred.database.contains('CMMS')) {
                                _selectedSystem = 'CMMS';
                              } else {
                                _selectedSystem = 'ERP';
                              }
                              _usernameController.text = cred.username;
                              _passwordController.text = cred.password;
                            });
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
                Image.asset(
                  'assets/images/JTI.png',
                  height: 80,
                ),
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

                // Custom Selection Cards for System Type
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedSystem = 'ERP'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: _selectedSystem == 'ERP' ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _selectedSystem == 'ERP' ? AppColors.primary : Colors.grey.shade300,
                              width: 2,
                            ),
                            boxShadow: _selectedSystem == 'ERP'
                                ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                                : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.domain, 
                                size: 36, 
                                color: _selectedSystem == 'ERP' ? Colors.white : Colors.grey.shade600),
                              const SizedBox(height: 12),
                              Text('ERP',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _selectedSystem == 'ERP' ? Colors.white : Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedSystem = 'CMMS'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: _selectedSystem == 'CMMS' ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _selectedSystem == 'CMMS' ? AppColors.primary : Colors.grey.shade300,
                              width: 2,
                            ),
                            boxShadow: _selectedSystem == 'CMMS'
                                ? [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                                : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.engineering, 
                                size: 36, 
                                color: _selectedSystem == 'CMMS' ? Colors.white : Colors.grey.shade600),
                              const SizedBox(height: 12),
                              Text('CMMS',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _selectedSystem == 'CMMS' ? Colors.white : Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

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
