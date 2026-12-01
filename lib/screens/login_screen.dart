import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/sync_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Masuk akun')),
      body: Column(
        children: [
          Expanded(
            child: sync.phase == SyncPhase.unconfigured
                ? const _Unavailable()
                : sync.email != null
                    ? _SignedIn(email: sync.email!)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        children: [
                          const Text(
                            'Masuk untuk menyamakan antrean',
                            style: TextStyle(
                              color: ink,
                              fontSize: 24,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Data lokal tetap bisa dibaca tanpa login. Akun '
                            'dibuat oleh pemilik lewat dashboard Supabase.',
                            style: TextStyle(color: muted, height: 1.5),
                          ),
                          const SizedBox(height: 24),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.email],
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    hintText: 'nama@contoh.com',
                                  ),
                                  validator: (value) {
                                    final email = value?.trim() ?? '';
                                    if (email.isEmpty || !email.contains('@')) {
                                      return 'Isi email yang benar.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _password,
                                  obscureText: _obscure,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(sync),
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    suffixIcon: IconButton(
                                      tooltip: _obscure
                                          ? 'Tampilkan password'
                                          : 'Sembunyikan password',
                                      icon: Icon(
                                        _obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () =>
                                          setState(() => _obscure = !_obscure),
                                    ),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').isEmpty) {
                                      return 'Isi password.';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          if (sync.errorMessage != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              sync.errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFF8C1D18),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed:
                                  _loading ? null : () => _submit(sync),
                              child: _loading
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
                          const Text(
                            'Lupa password? Hubungi pemilik akun untuk mengatur ulang.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: muted, fontSize: 11.5),
                          ),
                        ],
                      ),
          ),
          if (widget.showGuestOption && sync.email == null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Lanjut sebagai tamu'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Text(
        'Login belum aktif di build ini. Aplikasi tetap bisa dipakai sebagai '
        'tamu dengan data lokal.',
        style: TextStyle(color: muted, height: 1.5),
      ),
    );
  }
}

class _SignedIn extends StatelessWidget {
  const _SignedIn({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Akun aktif',
          style: TextStyle(
            color: ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(email, style: const TextStyle(color: muted)),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}
