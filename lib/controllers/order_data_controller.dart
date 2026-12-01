import 'package:get/get.dart';

import '../models/order.dart';
import '../services/order_service.dart';

/// Sumber data pesanan untuk SEMUA fitur (permanent). Pemilik: Orang 3.
class OrderDataController extends GetxController {
  final OrderService _service = OrderService();

  final orders = <Order>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void loadData() => orders.assignAll(_service.getAll());

  Order? getById(String id) => _service.getById(id);

  /// Tambah atau ubah (key sama akan menimpa).
  Future<void> save(Order order) async {
    await _service.update(order);
    loadData();
  }
}
