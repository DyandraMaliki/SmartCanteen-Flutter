import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/controllers/cart_controller.dart';
import 'package:smartcanteen/controllers/checkout_controller.dart';
import 'package:smartcanteen/controllers/menu_data_controller.dart';
import 'package:smartcanteen/controllers/merchant_order_controller.dart';
import 'package:smartcanteen/controllers/order_data_controller.dart';
import 'package:smartcanteen/controllers/role_controller.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/menu_item_adapter.dart';
import 'package:smartcanteen/models/order.dart';
import 'package:smartcanteen/models/order_adapters.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/services/order_service.dart';

void main() {
  late Directory dir;
  late CartController cart;
  late MenuDataController menus;
  late OrderDataController orders;
  late CheckoutController checkout;
  late MerchantOrderController merchant;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('order_test');
    Hive.init(dir.path);
    Hive.registerAdapter(MenuItemAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(OrderAdapter());
    await Hive.openBox<MenuItem>(MenuService.boxName);
    await Hive.openBox<Order>(OrderService.boxName);
  });

  setUp(() async {
    await Hive.box<MenuItem>(MenuService.boxName).clear();
    await Hive.box<Order>(OrderService.boxName).clear();
    await MenuService().seedIfEmpty();
    await OrderService().seedIfEmpty();

    Get.reset();
    menus = Get.put(MenuDataController());
    orders = Get.put(OrderDataController());
    cart = Get.put(CartController());
    Get.put(RoleController());
    checkout = Get.put(CheckoutController());
    merchant = Get.put(MerchantOrderController());
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  MenuItem menu(String id) => menus.getById(id)!;

  test(
    'buat pesanan menyimpan data, memotong stok, mengosongkan keranjang',
    () async {
      cart.add(menu('menu_1'));
      cart.add(menu('menu_1'));
      cart.add(menu('menu_5'));
      checkout.pilihMetode(PaymentMethod.tunai);

      final order = (await checkout.buatPesanan())!;

      expect(orders.getById(order.id)!.totalPrice, 34000);
      expect(order.paymentMethod, PaymentMethod.tunai);
      expect(order.buyerId, 'user_mhs_1');
      expect(order.queueNumber, 'A-043');
      expect(order.estimatedMinutes, 20); // 2 pesanan antre pada data awal
      expect(menu('menu_1').stock, 13);
      expect(menu('menu_5').stock, 24);
      expect(cart.isEmpty, isTrue);
      expect(orders.orders.first.id, order.id);

      cart.add(menu('menu_5'));
      expect((await checkout.buatPesanan())!.queueNumber, 'A-044');
    },
  );

  test('keranjang kosong ditolak', () async {
    expect(await checkout.buatPesanan(), isNull);
    expect(checkout.errorMessage, 'Keranjang masih kosong.');
  });

  test('stok kurang atau menu dihapus ditolak tanpa mengubah data', () async {
    cart.add(menu('menu_1'));
    cart.add(menu('menu_7'));
    cart.add(menu('menu_7'));
    await menus.save(menu('menu_7').copyWith(stock: 1));

    expect(await checkout.buatPesanan(), isNull);
    expect(checkout.errorMessage, 'Stok Kentang Goreng tidak mencukupi.');
    expect(menu('menu_1').stock, 15);
    expect(orders.orders.length, 5);
    expect(cart.totalCount, 3);

    await menus.remove('menu_7');
    expect(await checkout.buatPesanan(), isNull);
    expect(checkout.errorMessage, 'Kentang Goreng sudah tidak tersedia.');
  });

  test('harga terbaru yang ditagih', () async {
    cart.add(menu('menu_5'));
    await menus.save(menu('menu_5').copyWith(price: 5000));

    expect(checkout.total, 5000);
    expect((await checkout.buatPesanan())!.totalPrice, 5000);
  });

  test('tolak pesanan mengembalikan stok hanya sekali', () async {
    cart.add(menu('menu_1'));
    final order = (await checkout.buatPesanan())!;
    expect(menu('menu_1').stock, 14);

    final results = await Future.wait([
      merchant.ubahStatus(order.id, OrderStatus.ditolak),
      merchant.ubahStatus(order.id, OrderStatus.ditolak),
    ]);

    expect(results, [true, false]);
    expect(menu('menu_1').stock, 15);
    expect(orders.getById(order.id)!.status, OrderStatus.ditolak);
  });

  test('status hanya bisa maju sesuai urutan', () async {
    const id = 'SC-1042';
    expect(await merchant.ubahStatus(id, OrderStatus.selesai), isFalse);
    expect(await merchant.ubahStatus(id, OrderStatus.diproses), isTrue);
    expect(await merchant.ubahStatus(id, OrderStatus.ditolak), isFalse);
    expect(await merchant.ubahStatus(id, OrderStatus.siapDiambil), isTrue);
    expect(await merchant.ubahStatus(id, OrderStatus.selesai), isTrue);
    expect(await merchant.ubahStatus(id, OrderStatus.diproses), isFalse);
  });

  test('ringkasan dan filter penjual', () {
    expect(merchant.activeCount, 3);
    expect(merchant.revenue, 34000 + 20000 + 13000 + 19000);
    expect(merchant.filteredOrders.single.id, 'SC-1042');
    merchant.pilihFilter(null);
    expect(merchant.filteredOrders.length, 5);
    expect(
      merchant.notifications,
      contains('Pesanan SC-1042 menunggu konfirmasi.'),
    );
    expect(
      merchant.notifications,
      contains('Stok Kentang Goreng tersisa 4 porsi.'),
    );
  });
}
