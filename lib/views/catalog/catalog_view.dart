import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../widgets/buyer_bottom_nav.dart';
import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 2.
class CatalogView extends StatelessWidget {
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: PlaceholderBody(
        owner: 'Orang 2',
        todo: 'Pencarian, kategori, kartu menu, ringkasan keranjang.',
        actions: [
          FilledButton(
            onPressed: () => Get.toNamed(AppRoutes.checkout),
            child: const Text('Ke Checkout'),
          ),
        ],
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 0),
    );
  }
}
