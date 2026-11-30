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
import '../services/receipt_service.dart';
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
  bool _isSharing = false;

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

  Future<void> _shareReceipt(Service service) async {
    setState(() => _isSharing = true);
    try {
      await ReceiptService.share(service);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nota gagal dibuat. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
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
        body: ErrorState(
          message: 'Servis tidak ditemukan.',
          retryLabel: 'Kembali',
          onRetry: () => Navigator.of(context).pop(),
        ),
      );
    }

    final next = service.status.next;
    final canShare = service.status.isFinished;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final heroHeight = isLandscape ? 170.0 : 304.0;
    return Scaffold(
      backgroundColor: canvas,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: heroHeight,
            automaticallyImplyLeading: false,
            backgroundColor: surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            leadingWidth: 60,
            leading: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _RoundIconButton(
                tooltip: 'Kembali',
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _ConditionHero(service: service),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: cardShadows,
                  ),
                  child: _DetailContent(
                    service: service,
                    historyFuture: _historyFuture,
                    canShare: canShare,
                    isSharing: _isSharing,
                    onShare: () => _shareReceipt(service),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: next == null
          ? null
          : Container(
              color: surface,
              child: SafeArea(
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
            ),
    );
  }
}

class _ConditionHero extends StatelessWidget {
  const _ConditionHero({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final asset = service.deviceType == DeviceType.laptop
        ? 'assets/images/device-laptop.jpg'
        : 'assets/images/device-phone.jpg';

    return Stack(
      fit: StackFit.expand,
      children: [
        TintedImage(asset: asset),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x33111318),
                Color(0x00111318),
                Color(0x99111318),
              ],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          bottom: 46,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.photo_camera_outlined,
                  size: 15,
                  color: ink,
                ),
                SizedBox(width: 6),
                Text(
                  'Foto kondisi',
                  style: TextStyle(
                    color: ink,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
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

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.94),
        shape: const CircleBorder(),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: ink, size: 21),
          ),
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.service,
    required this.historyFuture,
    required this.canShare,
    required this.isSharing,
    required this.onShare,
  });

  final Service service;
  final Future<List<StatusHistory>> historyFuture;
  final bool canShare;
  final bool isSharing;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${service.brand} · ${service.deviceType.label}',
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            StatusBadge(status: service.status),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Kode antrean',
          style: TextStyle(
            color: muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          service.queueCode,
          style: const TextStyle(
            color: ink,
            fontSize: 32,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          service.customerName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ink,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 7),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_outlined, size: 14, color: muted),
                const SizedBox(width: 5),
                Text(
                  service.phone,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: muted,
                ),
                const SizedBox(width: 5),
                Text(
                  'Masuk ${formatTanggal(service.dateIn)}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            OverdueBadge(service: service),
          ],
        ),
        const SizedBox(height: 14),
        _PriceSummary(service: service),
        if (canShare) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSharing ? null : onShare,
              icon: isSharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.receipt_long_outlined, size: 18),
              label: Text(isSharing ? 'Menyiapkan nota...' : 'Bagikan nota'),
            ),
          ),
        ],
        const _SheetDivider(),
        const _SectionLabel('Keluhan'),
        Text(
          service.complaint,
          style: const TextStyle(
            color: ink,
            fontSize: 13.5,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (service.note != null && service.note!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          const _SectionLabel('Catatan'),
          Text(
            service.note!,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const _SheetDivider(),
        const _SectionLabel('Perangkat'),
        _InfoRow(
          label: 'Jenis',
          value: service.deviceType.label,
        ),
        const SizedBox(height: 7),
        _InfoRow(label: 'Merek', value: service.brand),
        const SizedBox(height: 7),
        _InfoRow(
          label: 'Tanggal masuk',
          value: formatTanggal(service.dateIn),
        ),
        const _SheetDivider(),
        const _SectionLabel('Riwayat status'),
        _HistoryTimeline(historyFuture: historyFuture),
      ],
    );
  }
}

class _SheetDivider extends StatelessWidget {
  const _SheetDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 18),
      child: Divider(height: 1, color: outline),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: muted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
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
          width: 104,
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _PriceSummary extends StatelessWidget {
  const _PriceSummary({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _PriceColumn(
              label: 'Estimasi',
              value: service.estimatedCost == null
                  ? 'Belum diestimasi'
                  : formatRupiah(service.estimatedCost!),
            ),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: outline,
          ),
          Expanded(
            child: _PriceColumn(
              label: 'Biaya final',
              value: service.finalCost == null
                  ? 'Belum ada'
                  : formatRupiah(service.finalCost!),
              emphasized: service.finalCost != null,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: emphasized ? ink : muted,
            fontSize: emphasized ? 18 : 14,
            height: 1.1,
            fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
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
