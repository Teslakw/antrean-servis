import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/settings_store.dart';
import '../providers/service_provider.dart';
import 'sync_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isResetting = false;

  Future<void> _resetLocalData() async {
    final first = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset data lokal?'),
        content: const Text(
          'Semua data servis dan riwayat di perangkat ini akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Lanjut'),
          ),
        ],
      ),
    );
    if (first != true || !mounted) return;

    final second = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text(
          'Tindakan ini tidak bisa dibatalkan. Nomor antrean akan mulai '
          'dari SRV-001 lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
    if (second != true || !mounted) return;

    setState(() => _isResetting = true);
    try {
      await context.read<ServiceProvider>().resetLocalData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data lokal berhasil dihapus.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data lokal gagal dihapus. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _isResetting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          const _SectionLabel('NOTIFIKASI'),
          Container(
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                    SwitchListTile(
                    value: settings.soundEnabled,
                    onChanged: settings.setSoundEnabled,
                    secondary:
                        const Icon(Icons.volume_up_outlined, color: muted),
                    title: const Text('Suara notifikasi'),
                    subtitle: const Text('Bunyi saat ada aktivitas baru'),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  SwitchListTile(
                    value: settings.hapticsEnabled,
                    onChanged: settings.setHapticsEnabled,
                    secondary: const Icon(Icons.vibration, color: muted),
                    title: const Text('Getar notifikasi'),
                    subtitle: const Text('Getar saat ada aktivitas baru'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('SINKRONISASI'),
          Container(
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                leading: const Icon(Icons.cloud_sync_outlined, color: muted),
                title: const Text('Sinkronisasi perangkat'),
                subtitle: const Text('Masuk dan samakan antrean dengan Supabase'),
                trailing: const Icon(Icons.chevron_right_rounded, color: muted),
                onTap: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(builder: (_) => const SyncScreen()),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('DATA'),
          Container(
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                enabled: !_isResetting,
                leading: const Icon(Icons.delete_outline_rounded, color: muted),
                title: const Text('Reset data lokal'),
                subtitle: const Text('Hapus semua servis dan riwayat'),
                trailing: _isResetting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right_rounded, color: muted),
                onTap: _isResetting ? null : _resetLocalData,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('TENTANG'),
          Container(
            decoration: const BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.all(Radius.circular(22)),
              boxShadow: cardShadows,
            ),
            child: const Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.info_outline_rounded, color: muted),
                    title: Text('Versi'),
                    trailing: Text('0.1.0'),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.storage_outlined, color: muted),
                    title: Text('Penyimpanan'),
                    trailing: Text('Lokal'),
                  ),
                  Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: Icon(Icons.photo_outlined, color: muted),
                    title: Text('Kredit foto'),
                    trailing: Text('Unsplash'),
                  ),
                ],
              ),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: muted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
