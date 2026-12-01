import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_routes.dart';

/// Navigasi bawah pembeli. Pemilik: Orang 4.
class BuyerBottomNav extends StatelessWidget {
  const BuyerBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _routes = [
    AppRoutes.catalog,
    AppRoutes.myOrders,
    AppRoutes.history,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (i) {
        if (i != currentIndex) Get.offAllNamed(_routes[i]);
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Orders'),
        NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }
}
