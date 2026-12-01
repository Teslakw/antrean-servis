import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/sync_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncProvider>();
    final email = sync.email;
    final signedIn = email != null;
    final configured = sync.phase != SyncPhase.unconfigured;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: surface,
                shape: BoxShape.circle,
                border: Border.all(color: outline),
              ),
              child: Icon(
                signedIn
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
                size: 44,
                color: signedIn ? ink : muted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              signedIn ? email : 'Tamu',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              signedIn ? 'Akun aktif' : 'Belum ada akun yang masuk',
              style: const TextStyle(color: muted, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  signedIn
                      ? Icons.cloud_done_outlined
                      : Icons.lock_outline_rounded,
                  size: 20,
                  color: muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    signedIn
                        ? 'Data servis tetap tersimpan lokal dan bisa disamakan '
                            'dengan perangkat lain lewat Sinkronisasi.'
                        : 'Data servis tersimpan lokal di perangkat ini. '
                            'Masuk hanya untuk menyamakan antrean, bukan syarat '
                            'memakai aplikasi.',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (signedIn)
            OutlinedButton.icon(
              onPressed: () => sync.signOut(),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Keluar'),
            )
          else if (configured)
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Masuk akun'),
              ),
            )
          else
            const Text(
              'Login belum aktif di build ini. Data lokal tetap bisa dipakai.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12),
            ),
          const SizedBox(height: 16),
          const Text(
            'Pengaturan aplikasi ada di ikon gear pada Beranda.',
            style: TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}
