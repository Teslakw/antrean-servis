import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../models/daily_summary.dart';
import '../providers/service_provider.dart';
import '../widgets/glass_surface.dart';
import '../widgets/service_card.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onSeeAll,
    required this.onNewService,
    super.key,
  });

  final VoidCallback onSeeAll;
  final VoidCallback onNewService;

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
    final summary = provider.summaryFor(now);
    final recent = provider.recent.take(4).toList(growable: false);
    final hasOverdue =
        provider.recent.any((service) => service.isOverdue(now));

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: primary,
        backgroundColor: surface,
        onRefresh: provider.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 144),
          children: [
            _Header(greeting: _greeting(now)),
            const SizedBox(height: 20),
            _HeroCard(
              nextQueueCode: provider.nextQueueCode,
              onNewService: onNewService,
            ),
            const SizedBox(height: 12),
            _StatsRow(summary: summary),
            if (hasOverdue) ...[
              const SizedBox(height: 12),
              _AttentionCard(onTap: onSeeAll),
            ],
            const SizedBox(height: 26),
            _SectionHeader(onSeeAll: onSeeAll),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              EmptyState(
                title: 'Belum ada servis',
                message: 'Servis yang masuk hari ini akan muncul di sini.',
                actionLabel: 'Servis baru',
                onAction: onNewService,
              )
            else
              for (final service in recent) ...[
                ServiceCard(
                  service: service,
                  now: now,
                  onTap: () => _openDetail(context, service.id),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, int serviceId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ServiceDetailScreen(serviceId: serviceId),
      ),
    );
  }
}

String _greeting(DateTime now) {
  if (now.hour < 11) return 'Selamat pagi';
  if (now.hour < 15) return 'Selamat siang';
  if (now.hour < 19) return 'Selamat sore';
  return 'Selamat malam';
}

BoxDecoration _cardDecoration({double radius = 24}) {
  return BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: cardShadows,
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.greeting});

  final String greeting;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting,',
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Servis\nhari ini',
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ],
          ),
        ),
        Semantics(
          label: 'Konter servis',
          child: Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: surface,
              shape: BoxShape.circle,
              boxShadow: cardShadows,
            ),
            child: const Icon(
              Icons.home_repair_service_rounded,
              color: primary,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.nextQueueCode,
    required this.onNewService,
  });

  final String nextQueueCode;
  final VoidCallback onNewService;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              const _IconTile(icon: Icons.confirmation_number_outlined),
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
          const SizedBox(height: 14),
          Container(height: 1, color: outline),
          const SizedBox(height: 12),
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
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.summary});

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            label: 'Masuk',
            value: '${summary.inCount}',
            icon: Icons.south_west_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: 'Selesai',
            value: '${summary.doneCount}',
            icon: Icons.check_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatTile(
            label: 'Pendapatan',
            value: formatRupiah(summary.revenue),
            icon: Icons.payments_outlined,
            compact: true,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.compact = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: primary),
          const SizedBox(height: 10),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: ink,
                fontSize: compact ? 15 : 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: const TextStyle(
                color: muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: attentionGradient,
      ),
      borderColor: attentionBorder,
      borderRadius: BorderRadius.circular(24),
      blurSigma: 30,
      shadows: cardShadows,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.schedule_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PERLU TINDAKAN',
                        style: TextStyle(
                          color: Color(0xFFFFDAD6),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Ada servis lewat 3 hari',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Buka antrean untuk cek',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.72),
                  size: 20,
                ),
              ],
            ),
          ),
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
        Text('Servis terbaru', style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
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

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: primary, size: 21),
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
            width: 46,
            height: 46,
            child: Icon(Icons.add_rounded, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}
