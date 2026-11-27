import 'package:flutter/material.dart';

import '../widgets/placeholder_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: const PlaceholderView(
        title: 'Ringkasan hari ini',
        message:
            'Kartu masuk, selesai, dan pendapatan dikerjakan di tiket #4.',
      ),
    );
  }
}
