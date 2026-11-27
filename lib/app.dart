import 'dart:math' as math;
import 'dart:ui' show BlurStyle, ImageFilter, MaskFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'models/enums.dart';
import 'providers/service_provider.dart';
import 'screens/home_screen.dart';
import 'screens/queue_list_screen.dart';
import 'screens/service_detail_screen.dart';
import 'screens/service_form_screen.dart';

class AntreanServisApp extends StatelessWidget {
  const AntreanServisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brave Service',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const RootShell(),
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

  void _openDetail(int serviceId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ServiceDetailScreen(serviceId: serviceId),
      ),
    );
  }

  void _showNotifications() {
    final provider = context.read<ServiceProvider>();
    final now = DateTime.now();
    final overdue = provider.recent
        .where((service) => service.isOverdue(now))
        .toList(growable: false);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Notifikasi',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  overdue.isEmpty
                      ? 'Tidak ada servis lewat 3 hari.'
                      : '${overdue.length} servis perlu dicek.',
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 12),
                if (overdue.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: accentSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Belum ada notifikasi baru.',
                          style: TextStyle(
                            color: muted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final service in overdue)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: accentSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          service.deviceType == DeviceType.laptop
                              ? Icons.laptop_mac_outlined
                              : Icons.smartphone_outlined,
                          color: primary,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        '${service.queueCode} · ${service.customerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'Lewat ${service.daysSinceDateIn(now)} hari',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: muted,
                      ),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _openDetail(service.id);
                      },
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showProfile() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/logo-brave.png',
                        width: 42,
                        height: 42,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Brave Service',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Aplikasi pencatatan antrean servis laptop dan HP. Data tersimpan lokal di perangkat.',
                  style: TextStyle(color: muted, fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline_rounded, color: muted),
                  title: Text('Versi', style: TextStyle(fontSize: 13)),
                  trailing: Text(
                    '0.1.0',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.photo_outlined, color: muted),
                  title: Text('Foto', style: TextStyle(fontSize: 13)),
                  trailing: Text(
                    'Unsplash',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final hasOverdue =
        provider.recent.any((service) => service.isOverdue(DateTime.now()));

    final screens = <Widget>[
      HomeScreen(
        onSeeAll: () => setState(() => _index = 1),
        onNewService: _openForm,
      ),
      const QueueListScreen(),
    ];

    return Scaffold(
      extendBody: true,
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
            onNotifications: _showNotifications,
            onProfile: _showProfile,
            hasOverdue: hasOverdue,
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
    required this.onNotifications,
    required this.onProfile,
    required this.hasOverdue,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onNewService;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;
  final bool hasOverdue;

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
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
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
                                icon: Icons.notifications_none_rounded,
                                tooltip: 'Notifikasi',
                                onTap: onNotifications,
                                hasDot: hasOverdue,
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
    this.hasDot = false,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String tooltip;
  final VoidCallback onTap;
  final bool selected;
  final bool hasDot;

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
                  if (hasDot)
                    Positioned(
                      top: 11,
                      right: 12,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFFB3261E),
                          shape: BoxShape.circle,
                          border: Border.all(color: surface, width: 1.2),
                        ),
                      ),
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
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (disabled) {
      _shine.stop();
    } else if (!_shine.isAnimating) {
      _shine.repeat();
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