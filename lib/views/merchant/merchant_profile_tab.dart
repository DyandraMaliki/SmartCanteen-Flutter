import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/role_controller.dart';
import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 4.
class MerchantProfileTab extends GetView<RoleController> {
  const MerchantProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderBody(
      owner: 'Orang 4',
      todo: 'Profil toko dan statistik hari ini.',
      actions: [
        OutlinedButton(
          onPressed: controller.keluar,
          child: const Text('Keluar Toko'),
        ),
      ],
    );
  }
}
