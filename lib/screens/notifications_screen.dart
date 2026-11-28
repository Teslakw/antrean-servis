import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/service_provider.dart';
import '../widgets/service_card.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final now = DateTime.now();
    final overdue = provider.recent
        .where((service) => service.isOverdue(now))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: overdue.isEmpty
          ? const EmptyState(
              title: 'Tidak ada notifikasi',
              message: 'Servis yang lewat 3 hari akan muncul di sini.',
              icon: Icons.notifications_none_rounded,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: overdue.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final service = overdue[index];
                return ServiceCard(
                  service: service,
                  now: now,
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceDetailScreen(serviceId: service.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
