import 'package:flutter/material.dart';

import '../widgets/placeholder_view.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({required this.serviceId, super.key});

  /// Id servis. Detail selalu dibuka dengan id, bukan objek, supaya data
  /// selalu segar setelah status berubah.
  final int serviceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail servis')),
      body: PlaceholderView(
        title: 'Detail servis #$serviceId',
        message:
            'Info servis, riwayat status, dan tombol ubah status dikerjakan '
            'di tiket #5.',
      ),
    );
  }
}
