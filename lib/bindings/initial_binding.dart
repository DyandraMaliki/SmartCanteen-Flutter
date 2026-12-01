import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/menu_data_controller.dart';
import '../controllers/order_data_controller.dart';
import '../controllers/role_controller.dart';

/// Controller bersama yang hidup selama aplikasi berjalan.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MenuDataController(), permanent: true);
    Get.put(OrderDataController(), permanent: true);
    Get.put(CartController(), permanent: true);
    Get.put(RoleController(), permanent: true);
  }
}
