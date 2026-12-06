import 'package:get/get.dart';

import '../models/order.dart';
import '../routes/app_routes.dart';
import 'cart_controller.dart';
import 'menu_data_controller.dart';
import 'order_data_controller.dart';
import 'role_controller.dart';

/// Hasil proses penambahan item ke keranjang pada fitur Pesan Lagi.
class ReorderResult {
  final int totalAdded;
  final List<String> unavailableItems;
  final List<String> limitedItems;

  const ReorderResult({
    required this.totalAdded,
    required this.unavailableItems,
    required this.limitedItems,
  });

  bool get hasSkipped =>
      unavailableItems.isNotEmpty || limitedItems.isNotEmpty;
}

/// Mengelola riwayat pesanan (selesai/ditolak) dan fitur Pesan Lagi.
/// Pemilik: Orang 4.
class HistoryController extends GetxController {
  final OrderDataController _orderData = Get.find<OrderDataController>();
  final MenuDataController _menuData = Get.find<MenuDataController>();
  final CartController _cart = Get.find<CartController>();
  final RoleController _role = Get.find<RoleController>();

  /// Daftar pesanan selesai atau ditolak milik pembeli yang sedang masuk.
  List<Order> get historyOrders {
    final buyerId = _role.currentUser.value.id;
    return _orderData.orders
        .where((order) => order.buyerId == buyerId && !order.isActive)
        .toList();
  }

  /// Logika inti Pesan Lagi (dipisah dari navigasi/snackbar agar mudah dites).
  /// Mengambil data menu terbaru lewat MenuDataController.getById, lalu
  /// menambahkan ke CartController sebanyak qty yang tersedia.
  ReorderResult tambahkanKeKeranjang(Order order) {
    var totalAdded = 0;
    final unavailableItems = <String>[];
    final limitedItems = <String>[];

    for (final item in order.items) {
      final menu = _menuData.getById(item.menuId);
      if (menu == null || !menu.isAvailable) {
        unavailableItems.add(item.menuName);
        continue;
      }

      var addedForItem = 0;
      for (var i = 0; i < item.qty; i++) {
        if (_cart.add(menu)) {
          addedForItem++;
          totalAdded++;
        } else {
          break;
        }
      }

      if (addedForItem == 0) {
        unavailableItems.add(menu.name);
      } else if (addedForItem < item.qty) {
        limitedItems.add('${menu.name} ($addedForItem/${item.qty})');
      }
    }

    return ReorderResult(
      totalAdded: totalAdded,
      unavailableItems: unavailableItems,
      limitedItems: limitedItems,
    );
  }

  /// Menjalankan Pesan Lagi dari tampilan Riwayat: isi keranjang, buka katalog,
  /// dan beri tahu pengguna bila ada menu yang dilewati atau stoknya terbatas.
  void pesanLagi(Order order) {
    final result = tambahkanKeKeranjang(order);

    Get.offAllNamed(AppRoutes.catalog);

    if (result.totalAdded == 0) {
      Get.snackbar(
        'Menu Tidak Tersedia',
        'Semua menu pada pesanan ini sedang habis atau sudah dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (result.hasSkipped) {
      final catatan = <String>[
        if (result.unavailableItems.isNotEmpty)
          'Dilewati: ${result.unavailableItems.join(', ')}',
        if (result.limitedItems.isNotEmpty)
          'Stok terbatas: ${result.limitedItems.join(', ')}',
      ].join('. ');

      Get.snackbar(
        'Sebagian Menu Ditambahkan',
        catatan,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.snackbar(
      'Ditambahkan ke Keranjang',
      'Menu dari pesanan ${order.id} siap dipesan lagi.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
