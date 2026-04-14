import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../database/db_helper.dart';
import '../providers/auth_provider.dart';
import '../providers/home_nav_provider.dart';
import '../utils/app_page_route.dart';
import '../widgets/gradient_bounce_button.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _loading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void initState() {
    super.initState();
    for (final n in [_nameFocus, _emailFocus, _passwordFocus, _confirmFocus]) {
      n.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  bool _validName(String v) {
    if (v.trim().isEmpty) {
      _nameError = 'Name cannot be empty.';
      return false;
    }
    if (v.trim().length < 2) {
      _nameError = 'Name must be at least 2 characters.';
      return false;
    }
    _nameError = null;
    return true;
  }

  Future<bool> _validEmail(String v) async {
    if (v.trim().isEmpty) {
      _emailError = 'Email cannot be empty.';
      return false;
    }
    if (!v.contains('@') || !v.contains('.')) {
      _emailError = 'Enter a valid email address.';
      return false;
    }
    final exists = await DbHelper.instance.emailExists(v.trim());
    if (exists) {
      _emailError = 'This email is already registered.';
      return false;
    }
    _emailError = null;
    return true;
  }

  bool _validPassword(String v) {
    if (v.length < 6) {
      _passwordError = 'Password must be at least 6 characters.';
      return false;
    }
    final hasDigit = RegExp(r'\d').hasMatch(v);
    if (!hasDigit) {
      _passwordError = 'Password must contain at least one number.';
      return false;
    }
    _passwordError = null;
    return true;
  }

  bool _validConfirm(String pass, String c) {
    if (c != pass) {
      _confirmError = 'Passwords do not match.';
      return false;
    }
    _confirmError = null;
    return true;
  }

  InputDecoration _decoration(String label, IconData icon, FocusNode focus) {
    final on = focus.hasFocus;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.textSecondary),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: on ? AppColors.primary.withValues(alpha: 0.85) : AppColors.surface, width: on ? 1.5 : 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
      ),
    );
  }

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final nameOk = _validName(_name.text);
    final passOk = _validPassword(_password.text);
    final confirmOk = _validConfirm(_password.text, _confirm.text);
    final emailOk = await _validEmail(_email.text);
    setState(() {});
    if (!nameOk || !emailOk || !passOk || !confirmOk) return;

    setState(() => _loading = true);
    final err = await auth.register(
          name: _name.text,
          email: _email.text.trim(),
          password: _password.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      setState(() => _emailError = err);
      return;
    }
    if (!context.mounted) return;
    context.read<HomeNavProvider>().setIndex(0);
    Navigator.of(context).pushAndRemoveUntil(buildSlideFadeRoute(const HomeScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Create Account', style: TextStyle(color: AppColors.textPrimary, fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Join StudyBeast and turn scans into quizzes.', style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 28),
              TextField(
                controller: _name,
                focusNode: _nameFocus,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: _decoration('Name', Icons.person_outline, _nameFocus),
                onChanged: (_) => setState(() => _validName(_name.text)),
              ),
              if (_nameError != null) ...[
                const SizedBox(height: 6),
                Text(_nameError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _email,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: _decoration('Email', Icons.mail_outline, _emailFocus),
                onChanged: (_) => setState(() {
                  _emailError = null;
                }),
              ),
              if (_emailError != null) ...[
                const SizedBox(height: 6),
                Text(_emailError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _password,
                focusNode: _passwordFocus,
                obscureText: true,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: _decoration('Password', Icons.lock_outline, _passwordFocus),
                onChanged: (_) => setState(() => _validPassword(_password.text)),
              ),
              if (_passwordError != null) ...[
                const SizedBox(height: 6),
                Text(_passwordError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 14),
              TextField(
                controller: _confirm,
                focusNode: _confirmFocus,
                obscureText: true,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: _decoration('Confirm password', Icons.verified_user_outlined, _confirmFocus),
                onChanged: (_) => setState(() => _validConfirm(_password.text, _confirm.text)),
              ),
              if (_confirmError != null) ...[
                const SizedBox(height: 6),
                Text(_confirmError!, style: const TextStyle(color: AppColors.error, fontSize: 12)),
              ],
              const SizedBox(height: 28),
              GradientBounceButton(label: 'Register', loading: _loading, onPressed: _loading ? null : _submit),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
