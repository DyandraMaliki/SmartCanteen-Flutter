import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/controllers/cart_controller.dart';
import 'package:smartcanteen/controllers/menu_data_controller.dart';
import 'package:smartcanteen/controllers/order_data_controller.dart';
import 'package:smartcanteen/main.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/order.dart';
import 'package:smartcanteen/routes/app_routes.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/services/order_service.dart';

void main() {
  setUpAll(() async {
    await Hive.openBox<MenuItem>(MenuService.boxName, bytes: Uint8List(0));
    await Hive.openBox<Order>(OrderService.boxName, bytes: Uint8List(0));
    await MenuService().seedIfEmpty();
    await OrderService().seedIfEmpty();
  });

  testWidgets('checkout lalu diproses penjual, di layar ukuran HP', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(const SmartCanteenApp());
    await settle();

    final cart = Get.find<CartController>();
    cart.add(Get.find<MenuDataController>().getById('menu_1')!);
    Get.toNamed(AppRoutes.checkout);
    await settle();
    expect(find.text('Nasi Goreng Spesial'), findsOneWidget);

    await tester.tap(find.text('Tunai (Bayar di Kasir)'));
    await settle();
    await tester.tap(find.text('Bayar & Buat Pesanan'));
    await settle();
    expect(Get.currentRoute, AppRoutes.tracking);

    final order = Get.find<OrderDataController>().orders.first;
    expect(order.paymentMethod, PaymentMethod.tunai);
    expect(cart.isEmpty, isTrue);

    Get.offAllNamed(AppRoutes.merchant);
    await settle();
    await tester.tap(find.byTooltip('Notifikasi'));
    await settle();
    await tester.tap(find.text('Tutup'));
    await settle();

    final accept = find.text('Verifikasi & Proses').first;
    await tester.scrollUntilVisible(
      accept,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(accept);
    await settle();
    expect(
      Get.find<OrderDataController>().getById(order.id)!.status,
      OrderStatus.diproses,
    );
  });
}
