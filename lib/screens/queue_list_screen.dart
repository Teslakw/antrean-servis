import 'package:flutter/material.dart';

import '../widgets/placeholder_view.dart';

class QueueListScreen extends StatelessWidget {
  const QueueListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Antrean')),
      body: const PlaceholderView(
        title: 'Daftar antrean',
        message:
            'Filter, pencarian, dan penanda lewat waktu dikerjakan di tiket #3.',
      ),
    );
  }
}
