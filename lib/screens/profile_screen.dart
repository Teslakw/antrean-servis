import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
              child: const Icon(
                Icons.person_outline_rounded,
                size: 44,
                color: muted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Tamu',
              style: TextStyle(
                color: ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Center(
            child: Text(
              'Belum ada akun yang masuk',
              style: TextStyle(color: muted, fontSize: 13),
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
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, size: 20, color: muted),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Data servis tersimpan lokal di perangkat ini. '
                    'Login dan akun akan ditambahkan setelah alurnya disetujui.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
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
