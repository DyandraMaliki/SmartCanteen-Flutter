import 'package:get/get.dart';

import '../controllers/merchant_menu_controller.dart';
import '../controllers/merchant_order_controller.dart';

class MerchantBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MerchantMenuController>(() => MerchantMenuController());
    Get.lazyPut<MerchantOrderController>(() => MerchantOrderController());
  }
}
