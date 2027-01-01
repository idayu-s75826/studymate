
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../widgets/studymate_logo.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  final FlutterSecureStorage _secureStorage =
  const FlutterSecureStorage();

  static const String _emailKey = 'remembered_email';
  static const String _passwordKey = 'remembered_password';

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isLoadingSavedCredentials = true;
  bool _rememberMe = false;

  static const Color primaryColor = Color(0xFF7656D6);
  static const Color backgroundColor = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final savedEmail = await _secureStorage.read(key: _emailKey);
      final savedPassword =
      await _secureStorage.read(key: _passwordKey);

      if (!mounted) return;

      if (savedEmail != null && savedPassword != null) {
        _emailController.text = savedEmail;
        _passwordController.text = savedPassword;

        setState(() {
          _rememberMe = true;
        });
      }
    } catch (e) {
      debugPrint('Error loading saved credentials: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSavedCredentials = false;
        });
      }
    }
  }

  Future<void> _updateRememberMe(bool value) async {
    setState(() {
      _rememberMe = value;
    });

    if (!value) {
      try {
        await _secureStorage.delete(key: _emailKey);
        await _secureStorage.delete(key: _passwordKey);
      } catch (e) {
        debugPrint('Error clearing saved credentials: $e');
      }
    }
  }

  Future<void> _saveCredentials() async {
    if (_rememberMe) {
      await _secureStorage.write(
        key: _emailKey,
        value: _emailController.text.trim(),
      );

      await _secureStorage.write(
        key: _passwordKey,
        value: _passwordController.text,
      );
    } else {
      await _secureStorage.delete(key: _emailKey);
      await _secureStorage.delete(key: _passwordKey);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.loginStudent(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // Save or clear credentials based on Remember Me.
      try {
        await _saveCredentials();
      } catch (e) {
        debugPrint('Error saving credentials: $e');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Login successful, but credentials could not be saved.',
              ),
            ),
          );
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login successful! Welcome to StudyMate.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;

      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          message = 'Incorrect email or password. Please try again.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many login attempts. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(children: [
                    const StudyMateLogo(size: 64),
                    const SizedBox(height: 10),
                    const Text('StudyMate', style: TextStyle(fontSize: 23,
                      fontWeight: FontWeight.w800, color: darkText, letterSpacing: -0.4)),
                  ]),
                ),
                const SizedBox(height: 25),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(21, 24, 21, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0xFFE7E1F2)),
                    boxShadow: [BoxShadow(color: const Color(0xFF292342).withOpacity(0.07),
                      blurRadius: 24, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: Column(children: [
                        Container(width: 48, height: 5,
                          decoration: BoxDecoration(color: const Color(0xFFEEE9FF), borderRadius: BorderRadius.circular(8))),
                        const SizedBox(height: 17),
                        const Text('Welcome Back!', textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900,
                            color: darkText, letterSpacing: -0.5)),
                        const SizedBox(height: 7),
                        const Text('Log in to continue your academic journey.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF77718A))),
                      ])),
                      const SizedBox(height: 25),
                      const Text('Email Address', style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700, color: darkText)),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration('Enter your email address', Icons.email_outlined),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Please enter your email address';
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) return 'Please enter a valid email address';
                          return null;
                        },
                      ),
                      const SizedBox(height: 19),
                      const Text('Password', style: TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700, color: darkText)),
                      const SizedBox(height: 9),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: _fieldDecoration('Enter your password', Icons.lock_outline_rounded).copyWith(
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: const Color(0xFF827B95)),
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Please enter your password' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: primaryColor,
                          onChanged: _isLoadingSavedCredentials ? null : (value) {
                            if (value != null) _updateRememberMe(value);
                          },
                        ),
                        const Text('Remember Me', style: TextStyle(fontSize: 13,
                          color: darkText, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                          child: const Text('Forgot Password?', style: TextStyle(fontSize: 12,
                            color: primaryColor, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                      const SizedBox(height: 11),
                      SizedBox(
                        width: double.infinity, height: 54,
                        child: ElevatedButton(
                          onPressed: _isLoading || _isLoadingSavedCredentials ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor, foregroundColor: Colors.white,
                            disabledBackgroundColor: primaryColor.withValues(alpha: 0.6),
                            elevation: 3, shadowColor: primaryColor.withOpacity(0.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: _isLoading
                            ? const SizedBox(height: 22, width: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                            : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Text('Login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 18),
                              ]),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(child: Wrap(alignment: WrapAlignment.center, children: [
                        const Text("Don't have an account? ", style: TextStyle(color: Color(0xFF77718A), fontSize: 12)),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen())),
                          child: const Text('Create Account', style: TextStyle(color: primaryColor,
                            fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ])),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Center(child: Text('Securely access your learning space.',
                  style: TextStyle(color: Color(0xFF8A849B), fontSize: 11))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9AAEB0)),
    prefixIcon: Icon(icon, color: primaryColor, size: 20),
    filled: true,
    fillColor: const Color(0xFFFAF9FF),
    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFEAE5F4))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: primaryColor, width: 1.5)),
  );
}
