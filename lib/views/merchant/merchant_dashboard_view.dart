import 'package:flutter/material.dart';

import 'merchant_menu_tab.dart';
import 'merchant_orders_tab.dart';
import 'merchant_profile_tab.dart';

/// Kerangka tiga tab. Pemilik: Orang 3. Isi tiap tab ada di file terpisah.
class MerchantDashboardView extends StatefulWidget {
  const MerchantDashboardView({super.key});

  @override
  State<MerchantDashboardView> createState() => _MerchantDashboardViewState();
}

class _MerchantDashboardViewState extends State<MerchantDashboardView> {
  int _index = 0;

  static const _tabs = [
    MerchantOrdersTab(),
    MerchantMenuTab(),
    MerchantProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kantin SmartCanteen')),
      body: _tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Pesanan'),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(icon: Icon(Icons.store), label: 'Toko'),
        ],
      ),
    );
  }
}
