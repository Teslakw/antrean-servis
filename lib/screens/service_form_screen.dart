import 'package:flutter/material.dart';

import '../widgets/placeholder_view.dart';

class ServiceFormScreen extends StatelessWidget {
  const ServiceFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Servis baru')),
      body: const PlaceholderView(
        title: 'Form servis',
        message: 'Field, validasi, dan penyimpanan dikerjakan di tiket #2.',
      ),
    );
  }
}
