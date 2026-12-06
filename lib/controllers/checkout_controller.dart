import 'package:get/get.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../routes/app_routes.dart';
import 'cart_controller.dart';
import 'menu_data_controller.dart';
import 'order_data_controller.dart';
import 'role_controller.dart';

/// Pemilik: Orang 3. Metode bayar dan pembuatan pesanan.
class CheckoutController extends GetxController {
  final CartController _cart = Get.find<CartController>();
  final MenuDataController _menuData = Get.find<MenuDataController>();
  final OrderDataController _orderData = Get.find<OrderDataController>();
  final RoleController _role = Get.find<RoleController>();

  final selectedMethod = PaymentMethod.qris.obs;
  final isSubmitting = false.obs;

  /// Alasan kegagalan terakhir dari [buatPesanan].
  String? errorMessage;

  /// Isi keranjang dengan data menu terbaru, supaya harga yang tampil
  /// sama dengan harga yang ditagih.
  List<CartItem> get lines => _cart.items.values.map((line) {
    final latest = _menuData.menus.firstWhereOrNull(
      (m) => m.id == line.menuItem.id,
    );
    return CartItem(menuItem: latest ?? line.menuItem, quantity: line.quantity);
  }).toList();

  double get total => lines.fold(0, (sum, line) => sum + line.subtotal);

  void pilihMetode(PaymentMethod method) => selectedMethod.value = method;

  /// Dipanggil View: buat pesanan lalu pindah ke tracking.
  Future<void> bayar() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    final order = await buatPesanan();
    isSubmitting.value = false;

    if (order == null) {
      Get.snackbar(
        'Gagal membuat pesanan',
        errorMessage ?? '',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    Get.offNamed(AppRoutes.tracking, arguments: order.id);
  }

  /// Logika pesanan tanpa navigasi. Mengembalikan null bila ditolak.
  Future<Order?> buatPesanan() async {
    errorMessage = null;
    if (_cart.isEmpty) {
      errorMessage = 'Keranjang masih kosong.';
      return null;
    }

    // Periksa semua item dulu, baru ubah stok.
    final cartLines = _cart.items.values.toList();
    for (final line in cartLines) {
      final menu = _menuData.getById(line.menuItem.id);
      if (menu == null || !menu.isActive) {
        errorMessage = '${line.menuItem.name} sudah tidak tersedia.';
        return null;
      }
      if (line.quantity > menu.stock) {
        errorMessage = 'Stok ${menu.name} tidak mencukupi.';
        return null;
      }
    }

    final items = <OrderItem>[];
    for (final line in cartLines) {
      final menu = _menuData.getById(line.menuItem.id)!;
      items.add(
        OrderItem(
          menuId: menu.id,
          menuName: menu.name,
          priceAtPurchase: menu.price,
          qty: line.quantity,
        ),
      );
      await _menuData.save(menu.copyWith(stock: menu.stock - line.quantity));
    }

    final queue = _orderData.orders
        .where(
          (o) =>
              o.status == OrderStatus.menungguKonfirmasi ||
              o.status == OrderStatus.diproses,
        )
        .length;
    // Pesanan tidak pernah dihapus, jadi nomor antrean terus berlanjut.
    final created = _orderData.orders
        .where((o) => o.id.startsWith('ORD-'))
        .length;
    final now = DateTime.now();
    final user = _role.currentUser.value;

    final order = Order(
      id: 'ORD-${now.microsecondsSinceEpoch}',
      buyerId: user.id,
      buyerName: user.name,
      items: items,
      totalPrice: items.fold(0, (sum, i) => sum + i.subtotal),
      paymentMethod: selectedMethod.value,
      estimatedMinutes: 10 + queue * 5,
      queueNumber: 'A-${(43 + created).toString().padLeft(3, '0')}',
      createdAt: now.millisecondsSinceEpoch,
    );
    await _orderData.save(order);
    _cart.clear();
    return order;
  }
}
