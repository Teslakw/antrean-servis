import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formatters.dart';
import '../core/status_meta.dart';
import '../core/validators.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../models/status_history.dart';
import '../providers/service_provider.dart';
import '../widgets/overdue_badge.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';
import '../widgets/tinted_image.dart';

class ServiceDetailScreen extends StatefulWidget {
  const ServiceDetailScreen({required this.serviceId, super.key});

  /// Id servis. Detail selalu dibuka dengan id, bukan objek, supaya data
  /// selalu segar setelah status berubah.
  final int serviceId;

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late Future<List<StatusHistory>> _historyFuture;
  bool _isAdvancing = false;

  @override
  void initState() {
    super.initState();
    _historyFuture =
        context.read<ServiceProvider>().historyFor(widget.serviceId);
  }

  void _reloadHistory() {
    _historyFuture =
        context.read<ServiceProvider>().historyFor(widget.serviceId);
  }

  Future<void> _advance(Service service, {int? finalCost}) async {
    setState(() => _isAdvancing = true);
    try {
      await context
          .read<ServiceProvider>()
          .advanceStatus(service.id, finalCost: finalCost);
      if (!mounted) return;
      setState(_reloadHistory);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status gagal diubah. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _isAdvancing = false);
    }
  }

  Future<void> _advanceWithFlow(Service service) async {
    final next = service.status.next;
    if (next == null) return;

    if (next == ServiceStatus.selesai) {
      final finalCost = await showDialog<int>(
        context: context,
        builder: (_) => _FinalCostDialog(
          initialCost: service.estimatedCost,
        ),
      );
      if (finalCost == null || !mounted) return;
      await _advance(service, finalCost: finalCost);
      return;
    }

    if (next == ServiceStatus.diambil) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => _PickupDialog(service: service),
      );
      if (confirmed != true || !mounted) return;
      await _advance(service);
      return;
    }

    await _advance(service);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final service = provider.findById(widget.serviceId);

    if (service == null) {
      if (provider.state == LoadState.loading) {
        return const Scaffold(body: LoadingState());
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Detail servis')),
        body: ErrorState(
          message: 'Servis tidak ditemukan.',
          retryLabel: 'Kembali',
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    final next = service.status.next;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail servis')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _ServiceHero(service: service),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Pelanggan',
            icon: Icons.person_outline_rounded,
            child: _CustomerInfo(service: service),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Perangkat',
            icon: service.deviceType == DeviceType.laptop
                ? Icons.laptop_mac_outlined
                : Icons.smartphone_outlined,
            child: _DeviceInfo(service: service),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Biaya',
            icon: Icons.payments_outlined,
            child: _CostInfo(service: service),
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Riwayat status',
            icon: Icons.history_rounded,
            child: _HistoryTimeline(historyFuture: _historyFuture),
          ),
        ],
      ),
      bottomNavigationBar: next == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _isAdvancing
                        ? null
                        : () => _advanceWithFlow(service),
                    child: _isAdvancing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text('Ubah ke ${next.label}'),
                  ),
                ),
              ),
            ),
    );
  }
}

class _ServiceHero extends StatelessWidget {
  const _ServiceHero({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final asset = service.deviceType == DeviceType.laptop
        ? 'assets/images/device-laptop.jpg'
        : 'assets/images/device-phone.jpg';
    final now = DateTime.now();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 92,
              height: 92,
              child: TintedImage(asset: asset),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kode antrean',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  service.queueCode,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    StatusBadge(status: service.status),
                    OverdueBadge(service: service, now: now),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Masuk ${formatTanggal(service.dateIn)}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: muted),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CustomerInfo extends StatelessWidget {
  const _CustomerInfo({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: accentSoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              service.customerName.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                service.customerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.phone_outlined,
                    size: 14,
                    color: muted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    service.phone,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeviceInfo extends StatelessWidget {
  const _DeviceInfo({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${service.brand} · ${service.deviceType.label}',
          style: const TextStyle(
            color: ink,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        _InfoRow(label: 'Keluhan', value: service.complaint),
        if (service.note != null && service.note!.trim().isNotEmpty) ...[
          const SizedBox(height: 7),
          _InfoRow(label: 'Catatan', value: service.note!),
        ],
        const SizedBox(height: 7),
        _InfoRow(
          label: 'Tanggal masuk',
          value: formatTanggal(service.dateIn),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: ink,
              fontSize: 12.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _CostInfo extends StatelessWidget {
  const _CostInfo({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CostRow(
          label: 'Estimasi',
          value: service.estimatedCost == null
              ? 'Belum diestimasi'
              : formatRupiah(service.estimatedCost!),
        ),
        const SizedBox(height: 9),
        const Divider(height: 1, color: outline),
        const SizedBox(height: 9),
        _CostRow(
          label: 'Biaya final',
          value: service.finalCost == null
              ? 'Belum ada'
              : formatRupiah(service.finalCost!),
          emphasized: service.finalCost != null,
        ),
      ],
    );
  }
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: emphasized ? ink : muted,
            fontSize: emphasized ? 14 : 13,
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _HistoryTimeline extends StatelessWidget {
  const _HistoryTimeline({required this.historyFuture});

  final Future<List<StatusHistory>> historyFuture;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StatusHistory>>(
      future: historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return const Text(
            'Riwayat gagal dimuat.',
            style: TextStyle(color: muted, fontSize: 12.5),
          );
        }
        final history = snapshot.data ?? const <StatusHistory>[];
        if (history.isEmpty) {
          return const Text(
            'Belum ada riwayat.',
            style: TextStyle(color: muted, fontSize: 12.5),
          );
        }

        return Column(
          children: [
            for (var index = 0; index < history.length; index++)
              _HistoryRow(
                history: history[index],
                isLast: index == history.length - 1,
              ),
          ],
        );
      },
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.history, required this.isLast});

  final StatusHistory history;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final style = styleForStatus(history.toStatus);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 16,
          child: Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: style.foreground,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Container(
                  width: 1,
                  height: 38,
                  color: outline,
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  history.toStatus.label,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatTanggalWaktu(history.changedAt),
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FinalCostDialog extends StatefulWidget {
  const _FinalCostDialog({this.initialCost});

  final int? initialCost;

  @override
  State<_FinalCostDialog> createState() => _FinalCostDialogState();
}

class _FinalCostDialogState extends State<_FinalCostDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialCost?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop(parseRupiah(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Biaya final'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Biaya final',
            hintText: 'Contoh: 350000',
          ),
          validator: (value) => validateFinalCost(parseRupiah(value ?? '')),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _PickupDialog extends StatelessWidget {
  const _PickupDialog({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tandai diambil?'),
      content: Text(
        'Biaya final ${service.finalCost == null ? 'belum ada' : formatRupiah(service.finalCost!)}. '
        'Status akan berubah menjadi Diambil.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Ya, ambil'),
        ),
      ],
    );
  }
}
