import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/daily_summary.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../providers/service_provider.dart';
import '../widgets/featured_service_card.dart';
import '../widgets/state_views.dart';
import '../widgets/tinted_image.dart';
import 'service_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onSeeAll,
    required this.onNewService,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    super.key,
  });

  final VoidCallback onSeeAll;
  final VoidCallback onNewService;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

enum _HomeFilter { semua, laptop, hp, overdue }

class _HomeScreenState extends State<HomeScreen> {
  _HomeFilter _filter = _HomeFilter.semua;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();

    if (provider.state == LoadState.loading && provider.recent.isEmpty) {
      return const LoadingState();
    }
    if (provider.state == LoadState.error && provider.recent.isEmpty) {
      return ErrorState(
        message: provider.errorMessage ?? 'Data gagal dimuat.',
        onRetry: provider.load,
      );
    }

    final now = DateTime.now();
    final base = provider.recent;
    final summary = provider.summaryFor(now);
    final hasOverdue = base.any((service) => service.isOverdue(now));
    final filtered = _applyFilter(base, now);
    final carousel = filtered.take(5).toList(growable: false);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final bottomClearance = isLandscape ? 16.0 : 24.0;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: primary,
        backgroundColor: surface,
        onRefresh: provider.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 10, 20, bottomClearance),
          children: [
            _Header(
              now: now,
              hasOverdue: hasOverdue,
              onOpenNotifications: widget.onOpenNotifications,
              onOpenProfile: widget.onOpenProfile,
            ),
            const SizedBox(height: 18),
            _Hero(
              nextQueueCode: provider.nextQueueCode,
              summary: summary,
              onNewService: widget.onNewService,
            ),
            const SizedBox(height: 2),
            _CategoryRow(
              filter: _filter,
              onChanged: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 14),
            _PhotoBanner(
              hasOverdue: hasOverdue,
              onTap: widget.onSeeAll,
            ),
            const SizedBox(height: 24),
            _SectionHeader(onSeeAll: widget.onSeeAll),
            const SizedBox(height: 10),
            SizedBox(
              height: 256,
              child: carousel.isEmpty
                  ? _EmptyCarousel(
                      onReset: () => setState(() => _filter = _HomeFilter.semua),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: carousel.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final service = carousel[index];
                        return FeaturedServiceCard(
                          service: service,
                          now: now,
                          onTap: () => _openDetail(context, service.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Service> _applyFilter(List<Service> base, DateTime now) {
    switch (_filter) {
      case _HomeFilter.semua:
        return base;
      case _HomeFilter.laptop:
        return base
            .where((service) => service.deviceType == DeviceType.laptop)
            .toList(growable: false);
      case _HomeFilter.hp:
        return base
            .where((service) => service.deviceType == DeviceType.hp)
            .toList(growable: false);
      case _HomeFilter.overdue:
        return base
            .where((service) => service.isOverdue(now))
            .toList(growable: false);
    }
  }

  void _openDetail(BuildContext context, int serviceId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ServiceDetailScreen(serviceId: serviceId),
      ),
    );
  }
}

BoxDecoration _cardDecoration({double radius = 24}) {
  return BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: cardShadows,
  );
}

class _Header extends StatelessWidget {
  const _Header({
    required this.now,
    required this.hasOverdue,
    required this.onOpenNotifications,
    required this.onOpenProfile,
  });

  final DateTime now;
  final bool hasOverdue;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _CircleIcon(
              icon: Icons.settings_outlined,
              tooltip: 'Profil dan pengaturan',
              onTap: onOpenProfile,
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/logo-brave.png',
                        width: 44,
                        height: 44,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Brave Service',
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _CircleIcon(
              icon: Icons.notifications_none_rounded,
              tooltip: 'Notifikasi',
              onTap: onOpenNotifications,
              hasDot: hasOverdue,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          formatTanggalLengkap(now),
          style: const TextStyle(
            color: muted,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Servis hari ini',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 28,
              ),
        ),
      ],
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.hasDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool hasDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: surface,
                shape: BoxShape.circle,
                boxShadow: cardShadows,
              ),
              child: Stack(
                children: [
                  Center(child: Icon(icon, color: ink, size: 19)),
                  if (hasDot)
                    Positioned(
                      top: 8,
                      right: 9,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.nextQueueCode,
    required this.summary,
    required this.onNewService,
  });

  final String nextQueueCode;
  final DailySummary summary;
  final VoidCallback onNewService;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: const Stack(
              fit: StackFit.expand,
              children: [
                TintedImage(asset: 'assets/images/hero-workshop.jpg'),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x1F15161A),
                        Color(0xCC15161A),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _LightPill(
                    icon: Icons.storefront_rounded,
                    label: 'Workshop',
                  ),
                ),
              ],
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -34),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _NextQueueCard(
              nextQueueCode: nextQueueCode,
              summary: summary,
              onNewService: onNewService,
            ),
          ),
        ),
      ],
    );
  }
}

class _NextQueueCard extends StatelessWidget {
  const _NextQueueCard({
    required this.nextQueueCode,
    required this.summary,
    required this.onNewService,
  });

  final String nextQueueCode;
  final DailySummary summary;
  final VoidCallback onNewService;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(radius: 22),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Antrean berikutnya',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nextQueueCode,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Nomor otomatis',
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _CircleAction(onTap: onNewService),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: outline),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today_rounded, size: 15, color: muted),
              const SizedBox(width: 6),
              Text(
                formatTanggal(DateTime.now()),
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'Hari ini',
                  style: TextStyle(
                    color: primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: outline),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Ringkasan hari ini',
              style: TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Masuk',
                  value: '${summary.inCount}',
                ),
              ),
              Container(width: 1, height: 28, color: outline),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _MiniStat(
                    label: 'Selesai',
                    value: '${summary.doneCount}',
                  ),
                ),
              ),
              Container(width: 1, height: 28, color: outline),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _MiniStat(
                    label: 'Pendapatan',
                    value: formatRupiah(summary.revenue),
                    valueSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.valueSize = 16,
  });

  final String label;
  final String value;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: ink,
              fontSize: valueSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              color: muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buat servis baru',
      child: Material(
        color: primary,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}

class _LightPill extends StatelessWidget {
  const _LightPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: cardShadows,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: ink,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.filter, required this.onChanged});

  final _HomeFilter filter;
  final ValueChanged<_HomeFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterChip(
            label: 'Semua',
            icon: Icons.grid_view_rounded,
            selected: filter == _HomeFilter.semua,
            onTap: () => onChanged(_HomeFilter.semua),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Laptop',
            icon: Icons.laptop_mac_rounded,
            iconColor: primary,
            selected: filter == _HomeFilter.laptop,
            onTap: () => onChanged(_HomeFilter.laptop),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'HP',
            icon: Icons.smartphone_rounded,
            iconColor: primary,
            selected: filter == _HomeFilter.hp,
            onTap: () => onChanged(_HomeFilter.hp),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Lewat',
            icon: Icons.schedule_rounded,
            iconColor: primary,
            selected: filter == _HomeFilter.overdue,
            onTap: () => onChanged(_HomeFilter.overdue),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.iconColor,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : ink;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? primary : surface,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected ? null : cardShadows,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : (iconColor ?? muted),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                softWrap: false,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoBanner extends StatelessWidget {
  const _PhotoBanner({required this.hasOverdue, required this.onTap});

  final bool hasOverdue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 152,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const TintedImage(asset: 'assets/images/banner-repair.jpg'),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xF215161A),
                    Color(0xB315161A),
                    Color(0x4D15161A),
                  ],
                ),
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              hasOverdue ? 'PERLU TINDAKAN' : 'SEMUA TERKENDALI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: hasOverdue
                                    ? const Color(0xFFFFDAD6)
                                    : Colors.white.withValues(alpha: 0.72),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FrostedPill(
                            label: hasOverdue ? 'Lewat 3 hari' : 'Aman',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasOverdue
                            ? 'Ada servis lewat 3 hari'
                            : 'Tidak ada servis terlambat',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasOverdue
                            ? 'Buka antrean untuk cek'
                            : 'Lihat antrean hari ini',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.68),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            hasOverdue ? 'Cek sekarang' : 'Lihat antrean',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrostedPill extends StatelessWidget {
  const _FrostedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.onSeeAll});

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Servis terbaru',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Lihat semua'),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward_rounded, size: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyCarousel extends StatelessWidget {
  const _EmptyCarousel({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(radius: 22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.filter_alt_off_outlined, color: muted, size: 22),
          const SizedBox(height: 10),
          const Text(
            'Tidak ada servis di filter ini.',
            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onReset,
            child: const Text('Reset filter'),
          ),
        ],
      ),
    );
  }
}
