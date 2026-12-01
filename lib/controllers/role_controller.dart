import 'package:get/get.dart';

import '../models/user.dart';
import '../routes/app_routes.dart';
import 'cart_controller.dart';

/// Simulasi pemilihan peran (permanent). Pemilik: Orang 4.
class RoleController extends GetxController {
  static const mahasiswa = User(
    id: 'user_mhs_1',
    name: 'Yoga',
    email: 'yoga@canteen.ac.id',
    role: UserRole.mahasiswa,
  );

  static const penjual = User(
    id: 'seller_1',
    name: 'Kantin Barokah',
    email: 'kantin@canteen.ac.id',
    role: UserRole.penjual,
  );

  final currentUser = mahasiswa.obs;

  void masuk(UserRole role) {
    final isBuyer = role == UserRole.mahasiswa;
    currentUser.value = isBuyer ? mahasiswa : penjual;
    Get.offAllNamed(isBuyer ? AppRoutes.catalog : AppRoutes.merchant);
  }

  void keluar() {
    Get.find<CartController>().clear();
    Get.offAllNamed(AppRoutes.role);
  }
}
