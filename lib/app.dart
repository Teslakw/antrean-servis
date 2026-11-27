import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/queue_list_screen.dart';
import 'screens/service_form_screen.dart';
import 'widgets/dock_icons.dart';
import 'widgets/glass_surface.dart';

class AntreanServisApp extends StatelessWidget {
  const AntreanServisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Antrean Servis',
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

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: _FloatingGlassDock(
            selectedIndex: _index,
            onSelect: (value) => setState(() => _index = value),
            onNewService: _openForm,
          ),
        ),
      ),
    );
  }
}

class _FloatingGlassDock extends StatelessWidget {
  const _FloatingGlassDock({
    required this.selectedIndex,
    required this.onSelect,
    required this.onNewService,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onNewService;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dockGradient,
      ),
      borderColor: dockBorder,
      borderRadius: BorderRadius.circular(28),
      blurSigma: 40,
      shadows: dockShadows,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          _DockTab(
            label: 'Beranda',
            selected: selectedIndex == 0,
            onTap: () => onSelect(0),
            iconBuilder: (selected, color) => HomeGlyph(
              filled: selected,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          _DockTab(
            label: 'Antrean',
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
            iconBuilder: (selected, color) => QueueGlyph(
              filled: selected,
              color: color,
            ),
          ),
          const Spacer(),
          _DockAddButton(onTap: onNewService),
        ],
      ),
    );
  }
}

class _DockTab extends StatelessWidget {
  const _DockTab({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.iconBuilder,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget Function(bool selected, Color color) iconBuilder;

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Colors.white.withValues(alpha: 0.92);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              height: 48,
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 16 : 14,
              ),
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  iconBuilder(selected, selected ? primary : inactiveColor),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Text(
                      label,
                      softWrap: false,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockAddButton extends StatelessWidget {
  const _DockAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Servis baru',
      child: Tooltip(
        message: 'Servis baru',
        child: Material(
          color: primary,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 46,
              height: 46,
              child: Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
