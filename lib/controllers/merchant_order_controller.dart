import 'package:get/get.dart';

import '../models/order.dart';
import 'menu_data_controller.dart';
import 'order_data_controller.dart';

/// Pemilik: Orang 3. Proses pesanan di sisi penjual.
class MerchantOrderController extends GetxController {
  final MenuDataController _menuData = Get.find<MenuDataController>();
  final OrderDataController _orderData = Get.find<OrderDataController>();

  static const lowStockLimit = 5;

  /// Perpindahan status yang diizinkan.
  static const _next = {
    OrderStatus.menungguKonfirmasi: [OrderStatus.diproses, OrderStatus.ditolak],
    OrderStatus.diproses: [OrderStatus.siapDiambil],
    OrderStatus.siapDiambil: [OrderStatus.selesai],
  };

  /// null berarti semua pesanan.
  final selectedFilter = Rxn<OrderStatus>(OrderStatus.menungguKonfirmasi);

  void pilihFilter(OrderStatus? status) => selectedFilter.value = status;

  List<Order> get filteredOrders {
    final filter = selectedFilter.value;
    return _orderData.orders
        .where((o) => filter == null || o.status == filter)
        .toList();
  }

  int countOf(OrderStatus status) =>
      _orderData.orders.where((o) => o.status == status).length;

  int get activeCount => _orderData.orders.where((o) => o.isActive).length;

  /// Semua pesanan selain yang ditolak, sama seperti versi Kotlin.
  double get revenue => _orderData.orders
      .where((o) => o.status != OrderStatus.ditolak)
      .fold(0, (sum, o) => sum + o.totalPrice);

  List<String> get notifications => [
    for (final o in _orderData.orders)
      if (o.status == OrderStatus.menungguKonfirmasi)
        'Pesanan ${o.queueNumber} menunggu konfirmasi.',
    for (final m in _menuData.menus)
      if (m.isActive && m.stock <= lowStockLimit)
        m.stock == 0
            ? 'Stok ${m.name} habis.'
            : 'Stok ${m.name} tersisa ${m.stock} porsi.',
  ];

  String? photoOf(String menuId) =>
      _menuData.menus.firstWhereOrNull((m) => m.id == menuId)?.photoUrl;

  /// Mengembalikan false bila perpindahan status tidak diizinkan.
  Future<bool> ubahStatus(String orderId, OrderStatus status) async {
    final order = _orderData.getById(orderId);
    if (order == null) return false;
    if (!(_next[order.status]?.contains(status) ?? false)) return false;

    // Status disimpan lebih dulu agar ketukan ganda tidak mengembalikan
    // stok dua kali.
    await _orderData.save(order.copyWith(status: status));

    if (status == OrderStatus.ditolak) {
      for (final item in order.items) {
        final menu = _menuData.getById(item.menuId);
        if (menu == null) continue; // menu sudah dihapus
        await _menuData.save(menu.copyWith(stock: menu.stock + item.qty));
      }
    }
    return true;
  }
}
