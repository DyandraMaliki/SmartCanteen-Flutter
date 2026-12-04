import 'package:get/get.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';

/// Keranjang belanja (permanent). Pemilik: Orang 2.
/// Orang 3 membaca items dan totalPrice, lalu memanggil clear() saat checkout.
class CartController extends GetxController {
  /// key = id menu
  final items = <String, CartItem>{}.obs;

  int get totalCount => items.values.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => items.values.fold(0, (sum, i) => sum + i.subtotal);
  bool get isEmpty => items.isEmpty;
  int quantityOf(String menuId) => items[menuId]?.quantity ?? 0;

  /// Menambah 1 porsi menu ke keranjang.
  /// Mengembalikan false jika menu tidak tersedia (nonaktif/habis) atau jumlah sudah mencapai stok.
  bool add(MenuItem menu) {
    if (!menu.isAvailable) return false;
    final qty = quantityOf(menu.id);
    if (qty >= menu.stock) return false;
    items[menu.id] = CartItem(menuItem: menu, quantity: qty + 1);
    return true;
  }

  /// Mengurangi 1 porsi menu dari keranjang; menghapus item jika jumlah mencapai 0.
  void decrease(MenuItem menu) {
    final qty = quantityOf(menu.id);
    if (qty <= 0) return;
    if (qty == 1) {
      items.remove(menu.id);
    } else {
      items[menu.id] = CartItem(menuItem: menu, quantity: qty - 1);
    }
  }

  void clear() => items.clear();
}
