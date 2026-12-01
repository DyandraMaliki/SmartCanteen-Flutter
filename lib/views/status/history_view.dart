import 'package:flutter/material.dart';

import '../widgets/buyer_bottom_nav.dart';
import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 4.
class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: const PlaceholderBody(
        owner: 'Orang 4',
        todo: 'Pesanan selesai/ditolak dan Pesan Lagi.',
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 2),
    );
  }
}
