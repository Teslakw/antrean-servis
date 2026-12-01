import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../widgets/auth_header.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvas,
      body: SingleChildScrollView(
        child: Column(
          children: [
            AuthHeader(
              title: 'Cek email',
              subtitle: 'Satu langkah lagi untuk mengaktifkan akun.',
              onBack: () => Navigator.of(context).pop(),
            ),
            Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: cardShadows,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 42,
                      color: ink,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tautan verifikasi dikirim',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Buka email di $email, lalu tekan tautan verifikasi. '
                      'Setelah itu masuk kembali ke aplikasi.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Kembali ke login'),
                    ),
                  ],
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
