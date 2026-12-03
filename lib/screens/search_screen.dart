import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/enums.dart';
import '../providers/service_provider.dart';
import '../widgets/search_glyph.dart';
import '../widgets/service_card.dart';
import '../widgets/state_views.dart';
import 'service_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  ServiceProvider? _provider;
  String _previousQuery = '';
  ServiceStatus? _previousFilter;
  bool _prepared = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prepared) return;
    _provider = context.read<ServiceProvider>();
    _previousQuery = _provider!.query;
    _previousFilter = _provider!.filter;
    _provider!.setFilter(null);
    _provider!.setQuery('');
    _prepared = true;
  }

  @override
  void dispose() {
    _provider?.setQuery(_previousQuery);
    _provider?.setFilter(_previousFilter);
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _provider?.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServiceProvider>();
    final results = provider.items;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        leadingWidth: 54,
        titleSpacing: 4,
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Padding(
          padding: const EdgeInsets.fromLTRB(0, 10, 16, 10),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (value) => _provider?.setQuery(value),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Cari nama atau kode',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: SearchGlyph(size: 20, color: muted),
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: _clear,
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
            ),
          ),
        ),
      ),
      body: results.isEmpty
          ? const EmptyState(
              title: 'Tidak ada servis yang cocok',
              message: 'Coba nama lain atau nomor antrean yang berbeda.',
              icon: Icons.search_off_rounded,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final service = results[index];
                return ServiceCard(
                  service: service,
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
