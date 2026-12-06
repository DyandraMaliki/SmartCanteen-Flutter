import 'package:get/get.dart';

import '../models/order.dart';
import '../models/user.dart';
import '../routes/app_routes.dart';
import 'cart_controller.dart';
import 'order_data_controller.dart';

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

  /// Total omset toko dari semua pesanan selain yang ditolak.
  double get totalOmsetHariIni {
    final orders = Get.find<OrderDataController>().orders;
    return orders
        .where((o) => o.status != OrderStatus.ditolak)
        .fold(0.0, (sum, o) => sum + o.totalPrice);
  }

  /// Jumlah pesanan yang masih berjalan (menunggu, diproses, siap diambil).
  int get jumlahPesananAktif =>
      Get.find<OrderDataController>().orders.where((o) => o.isActive).length;

  /// Jumlah pesanan yang sudah selesai.
  int get jumlahPesananSelesai => Get.find<OrderDataController>()
      .orders
      .where((o) => o.status == OrderStatus.selesai)
      .length;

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
