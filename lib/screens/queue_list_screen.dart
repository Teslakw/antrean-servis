import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/enums.dart';
import '../models/service.dart';
import '../providers/service_provider.dart';
import '../widgets/service_card.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class QueueListScreen extends StatefulWidget {
  const QueueListScreen({super.key});

  @override
  State<QueueListScreen> createState() => _QueueListScreenState();
}

class _QueueListScreenState extends State<QueueListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _hasText = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _hasText = value.isNotEmpty);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<ServiceProvider>().setQuery(value);
    });
  }

  void _submitSearch(String value) {
    _debounce?.cancel();
    context.read<ServiceProvider>().setQuery(value);
    FocusScope.of(context).unfocus();
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    context.read<ServiceProvider>().setQuery('');
    setState(() => _hasText = false);
  }

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    final provider = context.read<ServiceProvider>();
    provider.setQuery('');
    provider.setFilter(null);
    setState(() => _hasText = false);
  }

  void _openDetail(Service service) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ServiceDetailScreen(serviceId: service.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final items = provider.items;
    final now = DateTime.now();
    final total = provider.countFor(null);
    final hasFilter = provider.query.trim().isNotEmpty || provider.filter != null;

    return Scaffold(
      backgroundColor: canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _QueueHeader(total: total),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _SearchField(
                controller: _searchController,
                hasText: _hasText,
                onChanged: _onSearchChanged,
                onSubmitted: _submitSearch,
                onClear: _clearSearch,
              ),
            ),
            const SizedBox(height: 12),
            _StatusChips(
              filter: provider.filter,
              countFor: provider.countFor,
              onSelected: (value) =>
                  context.read<ServiceProvider>().setFilter(value),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _buildBody(
                provider: provider,
                items: items,
                now: now,
                total: total,
                hasFilter: hasFilter,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody({
    required ServiceProvider provider,
    required List<Service> items,
    required DateTime now,
    required int total,
    required bool hasFilter,
  }) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final bottomClearance = isLandscape ? 16.0 : 24.0;

    if (provider.state == LoadState.loading && items.isEmpty) {
      return const LoadingState();
    }
    if (provider.state == LoadState.error && items.isEmpty) {
      return ErrorState(
        message: provider.errorMessage ?? 'Data gagal dimuat.',
        onRetry: provider.load,
      );
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        color: primary,
        backgroundColor: surface,
        onRefresh: provider.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 18, 20, bottomClearance),
          children: [
            SizedBox(
              height: 360,
              child: EmptyState(
                title: hasFilter ? 'Tidak ada hasil' : 'Belum ada servis',
                message: hasFilter
                    ? 'Coba nama, kode, atau filter lain.'
                    : 'Servis yang masuk akan muncul di sini.',
                icon: hasFilter
                    ? Icons.search_off_rounded
                    : Icons.inbox_outlined,
                actionLabel: hasFilter ? 'Hapus filter' : null,
                onAction: hasFilter ? _resetFilters : null,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: primary,
      backgroundColor: surface,
      onRefresh: provider.load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomClearance),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final service = items[index];
          return ServiceCard(
            service: service,
            now: now,
            onTap: () => _openDetail(service),
          );
        },
      ),
    );
  }
}

class _QueueHeader extends StatelessWidget {
  const _QueueHeader({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Antrean',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 28,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '$total servis tercatat',
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hasText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: cardShadows,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        enableSuggestions: false,
        style: const TextStyle(
          color: ink,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Cari nama atau kode',
          hintStyle: const TextStyle(
            color: muted,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: muted,
            size: 21,
          ),
          suffixIcon: hasText
              ? IconButton(
                  tooltip: 'Hapus pencarian',
                  onPressed: onClear,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: muted,
                    size: 19,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({
    required this.filter,
    required this.countFor,
    required this.onSelected,
  });

  final ServiceStatus? filter;
  final int Function(ServiceStatus?) countFor;
  final ValueChanged<ServiceStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatusChip(
            key: const ValueKey('filter-semua'),
            label: 'Semua',
            count: countFor(null),
            selected: filter == null,
            onTap: () => onSelected(null),
          ),
          for (final status in ServiceStatus.values) ...[
            const SizedBox(width: 8),
            _StatusChip(
              key: ValueKey('filter-${status.name}'),
              label: status.label,
              count: countFor(status),
              selected: filter == status,
              onTap: () => onSelected(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : ink;
    final countColor = selected ? const Color(0xCCFFFFFF) : muted;

    return Material(
      color: selected ? primary : surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: TextStyle(
                  color: countColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
