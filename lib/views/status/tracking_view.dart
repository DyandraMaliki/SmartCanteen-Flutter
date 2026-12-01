import 'package:flutter/material.dart';

import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 4.
class TrackingView extends StatelessWidget {
  const TrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Order')),
      body: const PlaceholderBody(
        owner: 'Orang 4',
        todo: 'Timeline status. Ambil orderId dari Get.arguments.',
      ),
    );
  }
}
