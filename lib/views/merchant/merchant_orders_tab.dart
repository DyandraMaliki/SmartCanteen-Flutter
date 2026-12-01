import 'package:flutter/material.dart';

import '../widgets/placeholder_body.dart';
import 'quick_stock_section.dart';

/// Pemilik: Orang 3.
class MerchantOrdersTab extends StatelessWidget {
  const MerchantOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderBody(
      owner: 'Orang 3',
      todo: 'Ringkasan omset, filter status, pesanan masuk, notifikasi.',
      actions: [QuickStockSection()],
    );
  }
}
