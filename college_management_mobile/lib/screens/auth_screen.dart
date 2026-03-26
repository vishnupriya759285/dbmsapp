import 'package:flutter/material.dart';

import '../core/auth_session.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.session});

  final AuthSession session;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5F3FF), Color(0xFFFFFFFF), Color(0xFFEEF2FF)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              const _GlowOrb(
                alignment: Alignment.topRight,
                color: Color(0xFF7C3AED),
                size: 220,
              ),
              const _GlowOrb(
                alignment: Alignment.bottomLeft,
                color: Color(0xFF4F46E5),
                size: 220,
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Card(
                      elevation: 18,
                      shadowColor: const Color(0x667C3AED),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 58,
                              width: 58,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF7C3AED),
                                    Color(0xFF4F46E5),
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'College Portal',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4C1D95),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tab == 0
                                  ? 'Sign in to your academic dashboard'
                                  : 'Create your mobile portal account',
                              style: const TextStyle(color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 14),
                            SegmentedButton<int>(
                              selected: {tab},
                              style: ButtonStyle(
                                side: WidgetStatePropertyAll(
                                  BorderSide(
                                    color: Colors.deepPurple.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                              ),
                              segments: const [
                                ButtonSegment<int>(
                                  value: 0,
                                  label: Text('Login'),
                                ),
                                ButtonSegment<int>(
                                  value: 1,
                                  label: Text('Sign Up'),
                                ),
                              ],
                              onSelectionChanged: (selection) {
                                setState(() => tab = selection.first);
                              },
                            ),
                            const SizedBox(height: 14),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: tab == 0
                                  ? LoginForm(
                                      key: const ValueKey('login'),
                                      session: widget.session,
                                    )
                                  : RegisterForm(
                                      key: const ValueKey('register'),
                                      session: widget.session,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.alignment,
    required this.color,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18),
              blurRadius: 60,
              spreadRadius: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.session});

  final AuthSession session;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      await widget.session.login(
        email: email.text.trim(),
        password: password.text,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        key: const ValueKey('loginForm'),
        children: [
          TextFormField(
            controller: email,
            decoration: _inputDecoration('Email Address', Icons.mail_outline),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Invalid email' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: password,
            decoration: _inputDecoration('Password', Icons.lock_outline),
            obscureText: true,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Password required' : null,
          ),
          const SizedBox(height: 18),
          _GradientActionButton(
            text: loading ? 'Signing in...' : 'Sign In',
            icon: Icons.auto_awesome,
            onPressed: loading ? null : submit,
          ),
        ],
      ),
    );
  }
}

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key, required this.session});

  final AuthSession session;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  String role = 'student';
  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      await widget.session.register(
        name: name.text.trim(),
        email: email.text.trim(),
        password: password.text,
        role: role,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        key: const ValueKey('registerForm'),
        children: [
          TextFormField(
            controller: name,
            decoration: _inputDecoration('Full name', Icons.person_outline),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name required' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: email,
            decoration: _inputDecoration('Email Address', Icons.mail_outline),
            validator: (v) =>
                (v == null || !v.contains('@')) ? 'Invalid email' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: role,
            decoration: _inputDecoration('Role', Icons.badge_outlined),
            items: const [
              DropdownMenuItem(value: 'student', child: Text('Student')),
              DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => role = value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: password,
            decoration: _inputDecoration('Password', Icons.lock_outline),
            obscureText: true,
            validator: (v) =>
                (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: confirm,
            decoration: _inputDecoration(
              'Confirm password',
              Icons.lock_clock_outlined,
            ),
            obscureText: true,
            validator: (v) =>
                v != password.text ? 'Passwords do not match' : null,
          ),
          const SizedBox(height: 18),
          _GradientActionButton(
            text: loading ? 'Creating account...' : 'Create Account',
            icon: Icons.person_add_alt_1,
            onPressed: loading ? null : submit,
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: const Color(0xFFF1F5F9),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.6),
    ),
  );
}

class _GradientActionButton extends StatelessWidget {
  const _GradientActionButton({
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x447C3AED),
              blurRadius: 16,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: FilledButton.icon(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: Icon(icon, size: 18),
          label: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
