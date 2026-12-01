import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surface,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Brave Service',
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: const _Collage(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Selamat datang\ndi Brave Service',
                      style: TextStyle(
                        color: ink,
                        fontSize: 32,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Antrean servis laptop dan HP, rapi dalam satu tempat. '
                      'Catat, pantau, dan selesaikan tanpa ribet.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: onContinue,
                  child: const Text('Lanjut'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Collage extends StatelessWidget {
  const _Collage();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          flex: 6,
          child: _Photo('assets/images/hero-workshop.jpg'),
        ),
        SizedBox(width: 6),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              Expanded(
                child: _Photo('assets/images/device-laptop.jpg'),
              ),
              SizedBox(height: 6),
              Expanded(
                child: _Photo('assets/images/device-phone.jpg'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo(this.asset);

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
    );
  }
}
