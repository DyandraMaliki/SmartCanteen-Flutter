import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/menu_item_adapter.dart';
import 'package:smartcanteen/models/order.dart';
import 'package:smartcanteen/models/order_adapters.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/services/order_service.dart';
import 'package:smartcanteen/utils/helpers.dart';

/// Tes fondasi bersama. Tes fitur dibuat tiap orang di file sendiri.
void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('smartcanteen_test');
    Hive.init(dir.path);
    Hive.registerAdapter(MenuItemAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(OrderAdapter());
    await Hive.openBox<MenuItem>(MenuService.boxName);
    await Hive.openBox<Order>(OrderService.boxName);
    await MenuService().seedIfEmpty();
    await OrderService().seedIfEmpty();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  test('data tetap sama setelah box ditutup dan dibuka lagi', () async {
    await Hive.box<MenuItem>(MenuService.boxName).close();
    await Hive.box<Order>(OrderService.boxName).close();
    await Hive.openBox<MenuItem>(MenuService.boxName);
    await Hive.openBox<Order>(OrderService.boxName);

    final menus = MenuService().getAll();
    expect(menus.length, 8);
    expect(menus.first.name, 'Nasi Goreng Spesial');
    expect(menus.first.price, 15000);

    final orders = OrderService().getAll();
    expect(orders.length, 5);
    expect(orders.first.id, 'SC-1042');
    expect(orders.first.items.length, 2);
    expect(orders.first.totalPrice, 34000);
    expect(orders.first.status, OrderStatus.menungguKonfirmasi);
    expect(orders.first.paymentMethod, PaymentMethod.qris);
  });

  test('formatRupiah', () {
    expect(formatRupiah(500), 'Rp 500');
    expect(formatRupiah(15000), 'Rp 15.000');
    expect(formatRupiah(1250000), 'Rp 1.250.000');
  });
}
