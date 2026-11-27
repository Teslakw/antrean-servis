import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/images/logo-brave.png',
                width: 88,
                height: 88,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text(
              'Brave Service',
              style: TextStyle(
                color: ink,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Aplikasi antrean servis laptop dan HP',
              style: TextStyle(color: muted, fontSize: 13),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: muted),
                  title: Text('Versi', style: TextStyle(fontSize: 14)),
                  trailing: Text(
                    '0.1.0',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
                Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(Icons.storage_outlined, color: muted),
                  title: Text('Penyimpanan', style: TextStyle(fontSize: 14)),
                  trailing: Text(
                    'Lokal',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
                Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: Icon(Icons.photo_outlined, color: muted),
                  title: Text('Foto', style: TextStyle(fontSize: 14)),
                  trailing: Text(
                    'Unsplash',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Data pelanggan disimpan di perangkat ini dan tidak dikirim ke server.',
            style: TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}
