import 'package:flutter/material.dart';

/// Quick Update Stok. Pemilik: Orang 1, dipasang di tab pesanan.
class QuickStockSection extends StatelessWidget {
  const QuickStockSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        title: Text('Quick Update Stok'),
        subtitle: Text('Orang 1'),
      ),
    );
  }
}
