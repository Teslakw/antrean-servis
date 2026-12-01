import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/sync_provider.dart';
import '../widgets/auth_header.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit(SyncProvider sync) async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() => _loading = true);
    final success = await sync.resetPassword(_email.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    if (!success) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tautan reset password sudah dikirim ke email.'),
      ),
    );
    Navigator.of(context).pop();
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
              title: 'Lupa password',
              subtitle: 'Masukkan email akun. Kami akan mengirim tautan reset.',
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(sync),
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
                          onPressed: _loading ? null : () => _submit(sync),
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Kirim tautan reset'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Jika email terdaftar, tautan reset akan dikirim. '
                        'Periksa folder spam bila tidak muncul.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 11.5),
                      ),
                    ],
                  ),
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
