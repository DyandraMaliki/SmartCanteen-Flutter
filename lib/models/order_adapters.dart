import 'package:hive/hive.dart';

import 'order.dart';
import 'order_item.dart';

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 1;

  @override
  OrderItem read(BinaryReader reader) {
    return OrderItem(
      menuId: reader.readString(),
      menuName: reader.readString(),
      priceAtPurchase: reader.readDouble(),
      qty: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer.writeString(obj.menuId);
    writer.writeString(obj.menuName);
    writer.writeDouble(obj.priceAtPurchase);
    writer.writeInt(obj.qty);
  }
}

/// Enum disimpan sebagai nama (String) agar aman bila urutan enum berubah.
class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 2;

  @override
  Order read(BinaryReader reader) {
    return Order(
      id: reader.readString(),
      buyerId: reader.readString(),
      buyerName: reader.readString(),
      items: reader.readList().cast<OrderItem>(),
      totalPrice: reader.readDouble(),
      status: OrderStatus.values.byName(reader.readString()),
      paymentMethod: PaymentMethod.values.byName(reader.readString()),
      estimatedMinutes: reader.readInt(),
      queueNumber: reader.readString(),
      createdAt: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.buyerId);
    writer.writeString(obj.buyerName);
    writer.writeList(obj.items);
    writer.writeDouble(obj.totalPrice);
    writer.writeString(obj.status.name);
    writer.writeString(obj.paymentMethod.name);
    writer.writeInt(obj.estimatedMinutes);
    writer.writeString(obj.queueNumber);
    writer.writeInt(obj.createdAt);
  }
}
