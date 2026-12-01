import 'menu_item.dart';

/// Isi keranjang. Hanya disimpan di memori, tidak masuk Hive.
class CartItem {
  final MenuItem menuItem;
  final int quantity;

  CartItem({required this.menuItem, required this.quantity});

  double get subtotal => menuItem.price * quantity;
}
