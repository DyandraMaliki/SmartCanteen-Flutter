import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';
import '../widgets/buyer_bottom_nav.dart';
import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 4.
class MyOrdersView extends StatelessWidget {
  const MyOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: PlaceholderBody(
        owner: 'Orang 4',
        todo: 'Daftar pesanan aktif.',
        actions: [
          FilledButton(
            onPressed: () =>
                Get.toNamed(AppRoutes.tracking, arguments: 'SC-1042'),
            child: const Text('Contoh Tracking'),
          ),
        ],
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 1),
    );
  }
}
