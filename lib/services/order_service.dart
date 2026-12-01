import 'package:hive/hive.dart';

import '../models/order.dart';
import 'order_seed.dart';

/// Akses data pesanan. Pemilik: Orang 3.
class OrderService {
  static const String boxName = 'order_box';

  Box<Order> get _box => Hive.box<Order>(boxName);

  /// Pesanan terbaru di urutan pertama.
  List<Order> getAll() =>
      _box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Order? getById(String id) => _box.get(id);

  Future<void> create(Order order) => _box.put(order.id, order);

  Future<void> update(Order order) => _box.put(order.id, order);

  Future<void> delete(String id) => _box.delete(id);

  /// Mengisi data awal hanya jika box masih kosong.
  Future<void> seedIfEmpty() async {
    if (_box.isNotEmpty) return;
    await _box.putAll({for (final o in orderSeed()) o.id: o});
  }
}
