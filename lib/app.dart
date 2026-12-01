import 'dart:math' as math;
import 'dart:ui' show BlurStyle, ImageFilter, MaskFilter;

import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'core/settings_store.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/queue_list_screen.dart';
import 'screens/search_screen.dart';
import 'screens/service_form_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';

class AntreanServisApp extends StatelessWidget {
  const AntreanServisApp({
    this.onboardingCompleted = true,
    super.key,
  });

  final bool onboardingCompleted;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brave Service',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: _SplashGate(onboardingCompleted: onboardingCompleted),
    );
  }
}

class _SplashGate extends StatefulWidget {
  const _SplashGate({required this.onboardingCompleted});

  final bool onboardingCompleted;

  @override
  State<_SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<_SplashGate> {
  bool _showSplash = true;
  late bool _onboardingCompleted;

  @override
  void initState() {
    super.initState();
    _onboardingCompleted = widget.onboardingCompleted;
  }

  Future<void> _finishOnboarding() async {
    await OnboardingStore().markCompleted();
    if (!mounted) return;
    setState(() => _onboardingCompleted = true);
  }

  Future<void> _continueFromOnboarding() async {
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(showGuestOption: true),
      ),
    );
    if (done == true) {
      await _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _showSplash
          ? SplashScreen(
              key: const ValueKey('splash'),
              onFinished: () => setState(() => _showSplash = false),
            )
          : _onboardingCompleted
              ? const RootShell(key: ValueKey('root'))
              : OnboardingScreen(
                  key: const ValueKey('onboarding'),
                  onContinue: _continueFromOnboarding,
                ),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  Future<void> _openForm() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
    );
  }

  void _openNotifications() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  void _openProfile() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  void _openSettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _openSearch() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(
        onSeeAll: () => setState(() => _index = 1),
        onNewService: _openForm,
        onOpenNotifications: _openNotifications,
        onOpenSettings: _openSettings,
      ),
      const QueueListScreen(),
    ];

    return Scaffold(
      extendBody: false,
      body: ColoredBox(
        color: canvas,
        child: IndexedStack(index: _index, children: screens),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: _BottomNav(
            selectedIndex: _index,
            onSelect: (value) => setState(() => _index = value),
            onNewService: _openForm,
            onSearch: _openSearch,
            onProfile: _openProfile,
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selectedIndex,
    required this.onSelect,
    required this.onNewService,
    required this.onSearch,
    required this.onProfile,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onNewService;
  final VoidCallback onSearch;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 64,
            child: IgnorePointer(
              child: CustomPaint(painter: _NavBarShadowPainter()),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 64,
            child: ClipPath(
              clipper: const _NavBarClipper(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: navGradient,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _NavIcon(
                                icon: Icons.home_outlined,
                                selectedIcon: Icons.home_rounded,
                                tooltip: 'Beranda',
                                selected: selectedIndex == 0,
                                onTap: () => onSelect(0),
                              ),
                              _NavIcon(
                                icon: Icons.receipt_long_outlined,
                                selectedIcon: Icons.receipt_long_rounded,
                                tooltip: 'Antrean',
                                selected: selectedIndex == 1,
                                onTap: () => onSelect(1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 88),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _NavIcon(
                                icon: Icons.search_rounded,
                                tooltip: 'Cari',
                                onTap: onSearch,
                              ),
                              _NavIcon(
                                icon: Icons.person_outline_rounded,
                                tooltip: 'Profil',
                                onTap: onProfile,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 64,
            child: IgnorePointer(
              child: CustomPaint(painter: _NavBarBorderPainter()),
            ),
          ),
          Positioned(
            bottom: 16,
            child: _NavAddButton(onTap: onNewService),
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.selectedIcon,
    this.selected = false,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String tooltip;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    selected ? (selectedIcon ?? icon) : icon,
                    size: 22,
                    color: selected ? primary : muted,
                  ),
                  Positioned(
                    bottom: 7,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: selected ? primary : Colors.transparent,
                        shape: BoxShape.circle,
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

class _NavAddButton extends StatefulWidget {
  const _NavAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_NavAddButton> createState() => _NavAddButtonState();
}

class _NavAddButtonState extends State<_NavAddButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disabled) {
      _shine.stop();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Servis baru',
      child: Semantics(
        button: true,
        label: 'Servis baru',
        child: SizedBox(
          width: 76,
          height: 76,
          child: AnimatedBuilder(
            animation: _shine,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                  ),
                  Transform.rotate(
                    angle: _shine.value * 2 * math.pi,
                    child: const CustomPaint(
                      size: Size.square(72),
                      painter: _ShineRingPainter(),
                    ),
                  ),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: surface,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Material(
                    color: primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: widget.onTap,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 54,
                        height: 54,
                        child: Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ShineRingPainter extends CustomPainter {
  const _ShineRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = const SweepGradient(
      colors: [
        Color(0xFFE2E3E7),
        Color(0xFFFFFFFF),
        Color(0xFF9EA3AC),
        Color(0xFFFFFFFF),
        Color(0xFFE2E3E7),
      ],
      stops: [0, 0.25, 0.5, 0.75, 1],
    ).createShader(rect);
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Colors.white.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_ShineRingPainter oldDelegate) => false;
}

Path _navBarPath(Size size) {
  final width = size.width;
  final height = size.height;
  const radius = 28.0;
  const notch = 38.0;
  const depth = 30.0;
  final center = width / 2;

  return Path()
    ..moveTo(radius, 0)
    ..lineTo(center - notch, 0)
    ..quadraticBezierTo(center, depth, center + notch, 0)
    ..lineTo(width - radius, 0)
    ..quadraticBezierTo(width, 0, width, radius)
    ..lineTo(width, height - radius)
    ..quadraticBezierTo(width, height, width - radius, height)
    ..lineTo(radius, height)
    ..quadraticBezierTo(0, height, 0, height - radius)
    ..lineTo(0, radius)
    ..quadraticBezierTo(0, 0, radius, 0)
    ..close();
}

class _NavBarClipper extends CustomClipper<Path> {
  const _NavBarClipper();

  @override
  Path getClip(Size size) => _navBarPath(size);

  @override
  bool shouldReclip(_NavBarClipper oldClipper) => false;
}

class _NavBarBorderPainter extends CustomPainter {
  const _NavBarBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _navBarPath(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(_NavBarBorderPainter oldDelegate) => false;
}

class _NavBarShadowPainter extends CustomPainter {
  const _NavBarShadowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _navBarPath(size).shift(const Offset(0, 8)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
  }

  @override
  bool shouldRepaint(_NavBarShadowPainter oldDelegate) => false;
}
