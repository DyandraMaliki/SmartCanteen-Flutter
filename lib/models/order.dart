import 'order_item.dart';

enum OrderStatus { menungguKonfirmasi, diproses, siapDiambil, selesai, ditolak }

enum PaymentMethod { qris, tunai }

class Order {
  final String id;
  final String buyerId;
  final String buyerName;
  final List<OrderItem> items;
  final double totalPrice;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final int estimatedMinutes;
  final String queueNumber;
  final int createdAt;

  Order({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.items,
    required this.totalPrice,
    this.status = OrderStatus.menungguKonfirmasi,
    required this.paymentMethod,
    this.estimatedMinutes = 15,
    required this.queueNumber,
    required this.createdAt,
  });

  /// Pesanan aktif = belum selesai dan tidak ditolak.
  bool get isActive =>
      status != OrderStatus.selesai && status != OrderStatus.ditolak;

  Order copyWith({OrderStatus? status}) {
    return Order(
      id: id,
      buyerId: buyerId,
      buyerName: buyerName,
      items: items,
      totalPrice: totalPrice,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      estimatedMinutes: estimatedMinutes,
      queueNumber: queueNumber,
      createdAt: createdAt,
    );
  }
}
