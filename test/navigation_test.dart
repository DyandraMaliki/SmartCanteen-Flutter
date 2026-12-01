import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/main.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/order.dart';
import 'package:smartcanteen/routes/app_routes.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/services/order_service.dart';

/// Memastikan tiap route bisa dibuka. Tidak bergantung pada isi halaman,
/// sehingga tidak perlu diubah saat halaman dikerjakan.
void main() {
  setUpAll(() async {
    // Box di memori supaya widget test tidak menunggu akses file.
    await Hive.openBox<MenuItem>(MenuService.boxName, bytes: Uint8List(0));
    await Hive.openBox<Order>(OrderService.boxName, bytes: Uint8List(0));
  });

  testWidgets('semua route bisa dibuka tanpa error', (tester) async {
    await tester.pumpWidget(const SmartCanteenApp());
    await tester.pumpAndSettle();

    for (final route in [
      AppRoutes.catalog,
      AppRoutes.checkout,
      AppRoutes.myOrders,
      AppRoutes.tracking,
      AppRoutes.history,
      AppRoutes.profile,
      AppRoutes.merchant,
    ]) {
      Get.offAllNamed(
        route,
        arguments: route == AppRoutes.tracking ? 'SC-1042' : null,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: 'route $route');
      expect(Get.currentRoute, route);
    }
  });
}
