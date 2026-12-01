import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'bindings/initial_binding.dart';
import 'models/menu_item.dart';
import 'models/menu_item_adapter.dart';
import 'models/order.dart';
import 'models/order_adapters.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'services/menu_service.dart';
import 'services/order_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(MenuItemAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(OrderAdapter());

  await Hive.openBox<MenuItem>(MenuService.boxName);
  await Hive.openBox<Order>(OrderService.boxName);

  await MenuService().seedIfEmpty();
  await OrderService().seedIfEmpty();

  runApp(const SmartCanteenApp());
}

class SmartCanteenApp extends StatelessWidget {
  const SmartCanteenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SmartCanteen',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.role,
      getPages: AppPages.pages,
    );
  }
}
