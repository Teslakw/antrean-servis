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

  static const List<Widget> _screens = [
    HomeScreen(),
    QueueListScreen(),
  ];

  Future<void> _openForm() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const ServiceFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEDF2F7),
              canvas,
              Color(0xFFECEFF4),
            ],
          ),
        ),
        child: IndexedStack(index: _index, children: _screens),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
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
    return GlassSurface.dark(
      blurSigma: 28,
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          _DockTab(
            label: 'Antrean',
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
            iconBuilder: (selected, color) => QueueGlyph(
              filled: selected,
              color: color,
            ),
          ),
          _DockIconAction(
            label: 'Servis baru',
            onTap: onNewService,
            icon: const AddServiceGlyph(color: Colors.white),
          ),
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
              constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
              padding: EdgeInsets.symmetric(
                horizontal: selected ? 18 : 16,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                color: selected ? primary : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  iconBuilder(selected, Colors.white),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    Text(
                      label,
                      softWrap: false,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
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

class _DockIconAction extends StatelessWidget {
  const _DockIconAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 52, minHeight: 48),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
