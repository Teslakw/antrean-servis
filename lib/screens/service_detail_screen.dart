import 'dart:io';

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
import '../services/photo_storage.dart';
import '../services/receipt_service.dart';
import '../services/whatsapp_service.dart';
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

  Future<void> _notifyCustomer(Service service) async {
    final opened = await WhatsAppService.open(service);
    if (opened || !mounted) return;
    final message = WhatsAppService.buildMessage(service);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'Salin',
          onPressed: () => Clipboard.setData(ClipboardData(text: message)),
        ),
      ),
    );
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
    final isFinished = service.status.isFinished;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final heroHeight = isLandscape ? 170.0 : 304.0;
    final contentBottom = next == null ? 40.0 : 120.0;
    return Scaffold(
      backgroundColor: surface,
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
              background: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: _ConditionHero(service: service),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, contentBottom),
              child: _DetailContent(
                service: service,
                historyFuture: _historyFuture,
                isFinished: isFinished,
                isSharing: _isSharing,
                onShare: () => _shareReceipt(service),
                onWhatsApp: () => _notifyCustomer(service),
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
                      onPressed:
                          _isAdvancing ? null : () => _advanceWithFlow(service),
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
    final photoPath = service.photoPath;
    final hasPhoto = PhotoStorage.fileExists(photoPath);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (hasPhoto)
          Image.file(
            File(photoPath!),
            key: const ValueKey('detail-photo-file'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, __, ___) => TintedImage(asset: asset),
          )
        else
          KeyedSubtree(
            key: const ValueKey('detail-photo-asset'),
            child: TintedImage(asset: asset),
          ),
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
    required this.isFinished,
    required this.isSharing,
    required this.onShare,
    required this.onWhatsApp,
  });

  final Service service;
  final Future<List<StatusHistory>> historyFuture;
  final bool isFinished;
  final bool isSharing;
  final VoidCallback onShare;
  final VoidCallback onWhatsApp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              service.queueCode,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
            const Spacer(),
            StatusBadge(status: service.status),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          service.customerName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: ink,
            fontSize: 24,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FactChip(
              icon: Icons.devices_other_outlined,
              label: service.deviceType.label,
            ),
            _FactChip(
              icon: Icons.sell_outlined,
              label: service.brand,
            ),
            _FactChip(
              icon: Icons.calendar_today_rounded,
              label: 'Masuk ${formatTanggal(service.dateIn)}',
            ),
          ],
        ),
        const SizedBox(height: 9),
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
            OverdueBadge(service: service),
          ],
        ),
        const SizedBox(height: 14),
        _PriceLine(service: service),
        if (isFinished) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onWhatsApp,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: const Text('Kabari pelanggan'),
            ),
          ),
          const SizedBox(height: 8),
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
        const SizedBox(height: 22),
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
        const SizedBox(height: 22),
        const _SectionLabel('Riwayat status'),
        _HistoryTimeline(historyFuture: historyFuture),
      ],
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

class _FactChip extends StatelessWidget {
  const _FactChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        border: Border.all(color: outline),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: muted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.service});

  final Service service;

  @override
  Widget build(BuildContext context) {
    final hasFinal = service.finalCost != null;
    final estimate = service.estimatedCost;
    final primary = service.finalCost ?? service.estimatedCost;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          hasFinal ? 'BIAYA FINAL' : 'ESTIMASI',
          style: const TextStyle(
            color: muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 9,
          runSpacing: 2,
          children: [
            if (hasFinal && estimate != null)
              Text(
                formatRupiah(estimate),
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.lineThrough,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            Text(
              primary == null ? 'Belum diestimasi' : formatRupiah(primary),
              style: TextStyle(
                color: primary == null ? muted : ink,
                fontSize: primary == null ? 20 : 28,
                height: 1.05,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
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
