import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringOpacity;
  late final Animation<double> _copyOpacity;
  late final Animation<Offset> _copyOffset;
  late final Animation<double> _hintOpacity;

  bool _finished = false;
  bool _motionApplied = false;
  bool _started = false;
  Timer? _startTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _finish();
        }
      });

    _logoScale = Tween<double>(begin: 0.68, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _ringScale = Tween<double>(begin: 0.82, end: 1.24).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.86, curve: Curves.easeOutCubic),
      ),
    );
    _ringOpacity = Tween<double>(begin: 0.3, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.05, 0.9, curve: Curves.easeOut),
      ),
    );
    _copyOpacity = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.74, curve: Curves.easeOut),
      ),
    );
    _copyOffset = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.74, curve: Curves.easeOutCubic),
      ),
    );
    _hintOpacity = Tween<double>(begin: 0.5, end: 0.68).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.62, 0.96, curve: Curves.easeOut),
      ),
    );

    WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
      (_) => _startAnimation(),
    );
    _startTimer = Timer(
      const Duration(milliseconds: 1200),
      _startAnimation,
    );
  }

  void _startAnimation() {
    if (!mounted || _finished || _started) {
      return;
    }
    _started = true;
    _startTimer?.cancel();
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionApplied) {
      return;
    }
    _motionApplied = true;

    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disableAnimations) {
      _controller.duration = const Duration(milliseconds: 900);
    }
  }

  void _finish() {
    if (_finished) {
      return;
    }
    _finished = true;
    _startTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Semantics(
        button: true,
        label: 'Brave Service. Ketuk untuk lanjut',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: Scaffold(
            backgroundColor: canvas,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 148,
                          height: 148,
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: [
                              FadeTransition(
                                opacity: _ringOpacity,
                                child: ScaleTransition(
                                  scale: _ringScale,
                                  child: Container(
                                    width: 126,
                                    height: 126,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0x24111318),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                width: 124,
                                height: 124,
                                decoration: const BoxDecoration(
                                  color: surface,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0x12101828),
                                      blurRadius: 20,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                              ),
                              ScaleTransition(
                                scale: _logoScale,
                                child: Image.asset(
                                  'assets/images/logo-brave-launcher.png',
                                  width: 96,
                                  height: 96,
                                  filterQuality: FilterQuality.high,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        FadeTransition(
                          opacity: _copyOpacity,
                          child: SlideTransition(
                            position: _copyOffset,
                            child: const Column(
                              children: [
                                Text(
                                  'Brave Service',
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.8,
                                    height: 1.05,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Antrean servis laptop & HP',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 30),
                      child: FadeTransition(
                        opacity: _hintOpacity,
                        child: const Text(
                          'Ketuk untuk lanjut',
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
