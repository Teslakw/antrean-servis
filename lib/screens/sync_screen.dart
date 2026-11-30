import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../providers/sync_provider.dart';

/// Layar login email dan status sinkronisasi.
///
/// Entry dari Pengaturan ditambahkan pemilik layar setelah PR #14.
class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _formError;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn(SyncProvider sync) async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _formError = 'Isi email yang benar.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _formError = 'Isi password.');
      return;
    }
    setState(() => _formError = null);
    await sync.signIn(email: email, password: password);
  }

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncProvider>();
    return Scaffold(
      backgroundColor: canvas,
      appBar: AppBar(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        title: const Text('Sinkronisasi'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Beberapa perangkat, satu antrean',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Data tetap tersimpan di perangkat ini. Sinkronisasi hanya '
            'memindahkan perubahan ke Supabase saat internet tersedia.',
            style: TextStyle(color: muted, height: 1.5),
          ),
          const SizedBox(height: 24),
          if (sync.phase == SyncPhase.unconfigured)
            const _InfoCard(
              icon: Icons.cloud_off_rounded,
              title: 'Sinkronisasi belum aktif',
              message: 'Jalankan aplikasi dengan '
                  '--dart-define-from-file=config/supabase.json. '
                  'Tanpa berkas itu, aplikasi tetap berjalan lokal.',
            )
          else if (sync.phase == SyncPhase.signedOut)
            _LoginCard(
              email: _email,
              password: _password,
              obscure: _obscure,
              formError: _formError,
              message: sync.errorMessage,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onSignIn: () => _signIn(sync),
            )
          else
            _StatusCard(sync: sync),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.email,
    required this.password,
    required this.obscure,
    required this.formError,
    required this.message,
    required this.onToggleObscure,
    required this.onSignIn,
  });

  final TextEditingController email;
  final TextEditingController password;
  final bool obscure;
  final String? formError;
  final String? message;
  final VoidCallback onToggleObscure;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masuk dengan akun konter',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'Akun dibuat lewat dashboard Supabase, bukan dari aplikasi.',
            style: TextStyle(color: muted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('sync-email'),
            controller: email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('sync-password'),
            controller: password,
            obscureText: obscure,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => onSignIn(),
            decoration: InputDecoration(
              labelText: 'Password',
              border: const OutlineInputBorder(),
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
          ),
          if (formError != null || message != null) ...[
            const SizedBox(height: 12),
            Text(
              formError ?? message!,
              style: const TextStyle(color: Color(0xFFB3261E), fontSize: 13),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('sync-sign-in'),
              onPressed: onSignIn,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Masuk'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.sync});

  final SyncProvider sync;

  @override
  Widget build(BuildContext context) {
    final lastSyncedAt = sync.lastSyncedAt;
    final lastResult = sync.lastResult;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_circle_outlined, color: muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  sync.email ?? 'Masuk',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          _StatusRow(
            label: 'Terakhir sinkron',
            value: lastSyncedAt == null
                ? 'Belum pernah'
                : formatTanggalWaktu(lastSyncedAt),
          ),
          const SizedBox(height: 8),
          _StatusRow(
            label: 'Menunggu dikirim',
            value: '${sync.pending} baris',
          ),
          if (lastResult != null) ...[
            const SizedBox(height: 8),
            _StatusRow(
              label: 'Hasil terakhir',
              value: '${lastResult.pushed} dikirim, '
                  '${lastResult.pulled} diterima, '
                  '${lastResult.conflicts} konflik',
            ),
          ],
          if (sync.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              sync.errorMessage!,
              style: const TextStyle(color: Color(0xFFB3261E), fontSize: 13),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('sync-now'),
              onPressed: sync.isSyncing ? null : sync.syncNow,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: sync.isSyncing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.sync_rounded),
              label: Text(
                  sync.isSyncing ? 'Menyinkronkan...' : 'Sinkron sekarang'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              key: const Key('sync-sign-out'),
              onPressed: sync.isSyncing ? null : sync.signOut,
              child: const Text('Keluar'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(color: muted, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: muted),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(color: muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: outline),
        boxShadow: cardShadows,
      ),
      child: child,
    );
  }
}
