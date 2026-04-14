import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/auth_provider.dart';
import '../providers/home_nav_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/gradient_bounce_button.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validateEmail(String v) {
    if (v.trim().isEmpty) {
      _emailError = 'Email cannot be empty.';
      return false;
    }
    if (!v.contains('@') || !v.contains('.')) {
      _emailError = 'Enter a valid email address.';
      return false;
    }
    _emailError = null;
    return true;
  }

  bool _validatePassword(String v) {
    if (v.isEmpty) {
      _passwordError = 'Password cannot be empty.';
      return false;
    }
    if (v.length < 6) {
      _passwordError = 'Password must be at least 6 characters.';
      return false;
    }
    _passwordError = null;
    return true;
  }

  Future<void> _submit() async {
    final emailOk = _validateEmail(_email.text);
    final passOk = _validatePassword(_password.text);
    setState(() {});
    if (!emailOk || !passOk) return;
    setState(() => _loading = true);
    final msg = await context.read<AuthProvider>().login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    if (!context.mounted) return;
    context.read<HomeNavProvider>().setIndex(0);
    Navigator.of(context).pushReplacement(buildSlideFadeRoute(const HomeScreen()));
  }

  void _openRegister() {
    Navigator.of(context).push(buildSlideFadeRoute(const RegisterScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.28),
                    AppColors.background,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Text('Welcome Back', style: TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Sign in to continue studying smarter.', style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 36),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline, color: AppColors.textSecondary)),
                    onChanged: (_) => setState(() => _validateEmail(_email.text)),
                  ),
                  if (_emailError != null) ...[
                    const SizedBox(height: 6),
                    Text(_emailError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                  ],
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: _obscure,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.textSecondary),
                      ),
                    ),
                    onChanged: (_) => setState(() => _validatePassword(_password.text)),
                  ),
                  if (_passwordError != null) ...[
                    const SizedBox(height: 6),
                    Text(_passwordError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
                  ],
                  const SizedBox(height: 28),
                  GradientBounceButton(label: 'Login', loading: _loading, onPressed: _loading ? null : _submit),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? ", style: TextStyle(color: AppColors.textSecondary)),
                      TextButton(
                        onPressed: _openRegister,
                        child: const Text('Register', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
