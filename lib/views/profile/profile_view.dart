import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/role_controller.dart';
import '../widgets/buyer_bottom_nav.dart';
import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 4.
class ProfileView extends GetView<RoleController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: PlaceholderBody(
        owner: 'Orang 4',
        todo: 'Data akun dan FAQ.',
        actions: [
          OutlinedButton(
            onPressed: controller.keluar,
            child: const Text('Ganti Peran'),
          ),
        ],
      ),
      bottomNavigationBar: const BuyerBottomNav(currentIndex: 3),
    );
  }
}
