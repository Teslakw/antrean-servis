import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/sync_provider.dart';
import '../widgets/auth_header.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({this.showGuestOption = false, super.key});

  final bool showGuestOption;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(SyncProvider sync) async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() => _loading = true);
    final success = await sync.signIn(
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _openRegister() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (done == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _openForgot() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncProvider>();

    return Scaffold(
      backgroundColor: canvas,
      body: SingleChildScrollView(
        child: Column(
          children: [
            AuthHeader(
              title: 'Selamat datang kembali',
              subtitle: 'Masuk untuk menyamakan antrean antarperangkat.',
              onBack: () => Navigator.of(context).pop(),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: cardShadows,
                ),
                child: sync.phase == SyncPhase.unconfigured
                    ? _Unavailable(
                        showGuestOption: widget.showGuestOption,
                        onGuest: () => Navigator.of(context).pop(true),
                      )
                    : sync.email != null
                        ? _SignedIn(
                            email: sync.email!,
                            onContinue: () => Navigator.of(context).pop(true),
                          )
                        : _LoginForm(
                            formKey: _formKey,
                            email: _email,
                            password: _password,
                            obscure: _obscure,
                            loading: _loading,
                            error: sync.errorMessage,
                            showGuestOption: widget.showGuestOption,
                            onToggleObscure: () =>
                                setState(() => _obscure = !_obscure),
                            onSubmit: () => _submit(sync),
                            onRegister: _openRegister,
                            onForgot: _openForgot,
                            onGuest: () => Navigator.of(context).pop(true),
                          ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.formKey,
    required this.email,
    required this.password,
    required this.obscure,
    required this.loading,
    required this.error,
    required this.showGuestOption,
    required this.onToggleObscure,
    required this.onSubmit,
    required this.onRegister,
    required this.onForgot,
    required this.onGuest,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final bool obscure;
  final bool loading;
  final String? error;
  final bool showGuestOption;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;
  final VoidCallback onRegister;
  final VoidCallback onForgot;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Masuk dengan email',
            style: TextStyle(
              color: ink,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'nama@contoh.com',
            ),
            validator: (value) {
              final valueText = value?.trim() ?? '';
              if (valueText.isEmpty || !valueText.contains('@')) {
                return 'Isi email yang benar.';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: password,
            obscureText: obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                tooltip:
                    obscure ? 'Tampilkan password' : 'Sembunyikan password',
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: onToggleObscure,
              ),
            ),
            validator: (value) =>
                (value ?? '').isEmpty ? 'Isi password.' : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onForgot,
              child: const Text('Lupa password?'),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 4),
            Text(
              error!,
              style: const TextStyle(color: Color(0xFF8C1D18), fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: loading ? null : onSubmit,
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Masuk'),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Belum punya akun?',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              TextButton(
                onPressed: onRegister,
                child: const Text('Daftar'),
              ),
            ],
          ),
          if (showGuestOption) ...[
            const Divider(height: 24),
            OutlinedButton(
              onPressed: onGuest,
              child: const Text('Lanjut sebagai tamu'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({
    required this.showGuestOption,
    required this.onGuest,
  });

  final bool showGuestOption;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Login belum aktif di build ini',
          style: TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Aplikasi tetap bisa dipakai sebagai tamu dengan data lokal.',
          style: TextStyle(color: muted, height: 1.45),
        ),
        if (showGuestOption) ...[
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: onGuest,
            child: const Text('Lanjut sebagai tamu'),
          ),
        ],
      ],
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({
    required this.email,
    required this.onContinue,
  });

  final String email;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Akun aktif',
          style: TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(email, style: const TextStyle(color: muted)),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: onContinue,
          child: const Text('Lanjut'),
        ),
      ],
    );
  }
}
