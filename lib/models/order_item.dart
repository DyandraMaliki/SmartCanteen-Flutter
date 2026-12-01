class OrderItem {
  final String menuId;
  final String menuName;
  final double priceAtPurchase;
  final int qty;

  OrderItem({
    required this.menuId,
    required this.menuName,
    required this.priceAtPurchase,
    required this.qty,
  });

  double get subtotal => priceAtPurchase * qty;
}
