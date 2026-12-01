import 'package:get/get.dart';

import '../bindings/catalog_binding.dart';
import '../bindings/checkout_binding.dart';
import '../bindings/history_binding.dart';
import '../bindings/merchant_binding.dart';
import '../bindings/order_status_binding.dart';
import '../views/catalog/catalog_view.dart';
import '../views/checkout/checkout_view.dart';
import '../views/merchant/merchant_dashboard_view.dart';
import '../views/profile/profile_view.dart';
import '../views/role/role_view.dart';
import '../views/status/history_view.dart';
import '../views/status/my_orders_view.dart';
import '../views/status/tracking_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.role, page: () => const RoleView()),
    GetPage(
      name: AppRoutes.catalog,
      page: () => const CatalogView(),
      binding: CatalogBinding(),
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: AppRoutes.myOrders,
      page: () => const MyOrdersView(),
      binding: OrderStatusBinding(),
    ),
    GetPage(
      name: AppRoutes.tracking,
      page: () => const TrackingView(),
      binding: OrderStatusBinding(),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(name: AppRoutes.profile, page: () => const ProfileView()),
    GetPage(
      name: AppRoutes.merchant,
      page: () => const MerchantDashboardView(),
      binding: MerchantBinding(),
    ),
  ];
}
