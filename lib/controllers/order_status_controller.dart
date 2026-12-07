import 'package:get/get.dart';

import '../models/order.dart';
import '../routes/app_routes.dart';
import 'order_data_controller.dart';
import 'role_controller.dart';

/// Mengelola daftar pesanan aktif pembeli dan pelacakan status pesanan.
/// Pemilik: Orang 4.
/// Status tidak diubah otomatis di sini; perubahan hanya berasal dari aksi penjual.
class OrderStatusController extends GetxController {
  final OrderDataController _orderData = Get.find<OrderDataController>();
  final RoleController _role = Get.find<RoleController>();

  /// Daftar pesanan aktif milik pembeli yang sedang masuk
  /// (status selain selesai dan ditolak).
  List<Order> get activeOrders {
    final buyerId = _role.currentUser.value.id;
    return _orderData.orders
        .where((order) => order.buyerId == buyerId && order.isActive)
        .toList();
  }

  /// Membaca orderId dari argumen rute saat membuka halaman Tracking.
  String? get trackingOrderId {
    final arg = Get.arguments;
    if (arg is String && arg.isNotEmpty) return arg;
    return null;
  }

  /// Pesanan yang sedang dilacak berdasarkan Get.arguments.
  /// Mengembalikan null jika argumen kosong atau pesanan tidak ditemukan.
  Order? get trackedOrder => findOrderById(trackingOrderId);

  /// Mencari pesanan secara reaktif dari daftar OrderDataController.orders.
  Order? findOrderById(String? orderId) {
    if (orderId == null || orderId.isEmpty) return null;
    for (final order in _orderData.orders) {
      if (order.id == orderId) return order;
    }
    return null;
  }

  /// Membuka halaman Tracking untuk pesanan tertentu.
  void bukaTracking(String orderId) {
    Get.toNamed(AppRoutes.tracking, arguments: orderId);
  }
}
