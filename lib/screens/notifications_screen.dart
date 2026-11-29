import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../core/notification_feed.dart';
import '../core/status_meta.dart';
import '../models/enums.dart';
import '../providers/service_provider.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final now = DateTime.now();
    final items = buildServiceNotifications(provider.allServices, now);

    if (provider.state == LoadState.loading && items.isEmpty) {
      return const Scaffold(body: LoadingState());
    }
    if (provider.state == LoadState.error && items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifikasi')),
        body: ErrorState(
          message: provider.errorMessage ?? 'Data gagal dimuat.',
          onRetry: provider.load,
        ),
      );
    }

    final groups = <String, List<ServiceNotification>>{};
    for (final item in items) {
      final label = notificationGroupLabel(item.occurredAt, now);
      groups.putIfAbsent(label, () => []).add(item);
    }

    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      body: items.isEmpty
          ? const EmptyState(
              title: 'Belum ada notifikasi',
              message: 'Aktivitas servis akan muncul di sini.',
              icon: Icons.notifications_none_rounded,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                for (final entry in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 16, 0, 2),
                    child: Text(
                      entry.key,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                  for (final item in entry.value)
                    _NotificationRow(
                      key: ValueKey(item.key),
                      item: item,
                      now: now,
                    ),
                ],
              ],
            ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.now,
    super.key,
  });

  final ServiceNotification item;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final service = item.service;
    final visual = _visualFor(item.kind);
    final title = switch (item.kind) {
      ServiceNotificationKind.received =>
        'Servis ${service.queueCode} diterima',
      ServiceNotificationKind.done => 'Servis ${service.queueCode} selesai',
      ServiceNotificationKind.taken => 'Servis ${service.queueCode} diambil',
      ServiceNotificationKind.overdue =>
        'Servis ${service.queueCode} lewat ${service.daysSinceDateIn(now)} hari',
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ServiceDetailScreen(serviceId: service.id),
            ),
          );
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: visual.background,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      visual.icon,
                      size: 16,
                      color: visual.foreground,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${service.customerName} · ${service.brand} · ${service.deviceType.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 11.5,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatJam(item.occurredAt),
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: outline),
          ],
        ),
      ),
    );
  }

  _NotificationVisual _visualFor(ServiceNotificationKind kind) {
    switch (kind) {
      case ServiceNotificationKind.received:
        final style = styleForStatus(ServiceStatus.diterima);
        return _NotificationVisual(
          icon: Icons.calendar_today_outlined,
          background: style.background,
          foreground: style.foreground,
        );
      case ServiceNotificationKind.done:
        final style = styleForStatus(ServiceStatus.selesai);
        return _NotificationVisual(
          icon: Icons.check_rounded,
          background: style.background,
          foreground: style.foreground,
        );
      case ServiceNotificationKind.taken:
        final style = styleForStatus(ServiceStatus.diambil);
        return _NotificationVisual(
          icon: Icons.shopping_bag_outlined,
          background: style.background,
          foreground: style.foreground,
        );
      case ServiceNotificationKind.overdue:
        return _NotificationVisual(
          icon: Icons.schedule_rounded,
          background: overdueStyle.background,
          foreground: overdueStyle.foreground,
        );
    }
  }
}

class _NotificationVisual {
  const _NotificationVisual({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
}
