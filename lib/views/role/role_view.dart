import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/role_controller.dart';
import '../../models/user.dart';

/// Pemilik: Orang 4.
class RoleView extends GetView<RoleController> {
  const RoleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SmartCanteen',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => controller.masuk(UserRole.mahasiswa),
                child: const Text('Masuk sebagai Mahasiswa'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => controller.masuk(UserRole.penjual),
                child: const Text('Masuk sebagai Penjual'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
