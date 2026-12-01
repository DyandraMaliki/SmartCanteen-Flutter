import 'package:flutter/material.dart';

import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 3.
class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pesanan')),
      body: const PlaceholderBody(
        owner: 'Orang 3',
        todo: 'Rincian pesanan, metode bayar, buat pesanan.',
      ),
    );
  }
}
