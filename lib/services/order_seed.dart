import '../models/order.dart';
import '../models/order_item.dart';

/// Data awal pesanan. Pemilik: Orang 3.
List<Order> orderSeed() {
  Order order(
    int no,
    String buyerId,
    String buyerName,
    OrderStatus status,
    PaymentMethod method,
    List<OrderItem> items,
  ) {
    return Order(
      id: 'SC-$no',
      buyerId: buyerId,
      buyerName: buyerName,
      items: items,
      totalPrice: items.fold(0, (sum, i) => sum + i.subtotal),
      status: status,
      paymentMethod: method,
      queueNumber: 'SC-$no',
      createdAt: no,
    );
  }

  OrderItem item(int menuNo, String name, double price, int qty) => OrderItem(
    menuId: 'menu_$menuNo',
    menuName: name,
    priceAtPurchase: price,
    qty: qty,
  );

  return [
    order(
      1042,
      'user_mhs_2',
      'Rian Pratama (Meja #12)',
      OrderStatus.menungguKonfirmasi,
      PaymentMethod.qris,
      [
        item(1, 'Nasi Goreng Spesial', 15000, 2),
        item(5, 'Es Teh Manis', 4000, 1),
      ],
    ),
    order(
      1041,
      'user_mhs_3',
      'Siti Aisyah (Bungkus / Takeaway)',
      OrderStatus.diproses,
      PaymentMethod.tunai,
      [
        item(2, 'Mie Goreng Spesial', 12000, 1),
        item(6, 'Kopi Susu Gula Aren', 8000, 1),
      ],
    ),
    order(
      1039,
      'user_mhs_4',
      'Budi Santoso (Loker #04)',
      OrderStatus.siapDiambil,
      PaymentMethod.tunai,
      [item(3, 'Nasi Ayam Goreng Krispi', 13000, 1)],
    ),
    order(1030, 'user_mhs_1', 'Yoga', OrderStatus.selesai, PaymentMethod.qris, [
      item(1, 'Nasi Goreng Spesial', 15000, 1),
      item(5, 'Es Teh Manis', 4000, 1),
    ]),
    order(
      1025,
      'user_mhs_1',
      'Yoga',
      OrderStatus.ditolak,
      PaymentMethod.tunai,
      [item(8, 'Roti Bakar Cokelat Keju', 10000, 1)],
    ),
  ];
}
