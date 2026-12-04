import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/menu_item.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';
import 'cart_controller.dart';
import 'menu_data_controller.dart';
import 'role_controller.dart';

/// Controller katalog menu pembeli. Pemilik: Orang 2.
class CatalogController extends GetxController {
  final MenuDataController _menuDataController = Get.find<MenuDataController>();
  final CartController _cartController = Get.find<CartController>();
  final RoleController _roleController = Get.find<RoleController>();

  static const List<String> categories = [
    'All',
    'Hot',
    'Breakfast',
    'Lunch',
    'Snacks',
    'Drinks',
  ];

  final searchTextController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedCategory = 'All'.obs;

  String get userName => _roleController.currentUser.value.name;

  int get cartTotalCount => _cartController.totalCount;
  double get cartTotalPrice => _cartController.totalPrice;
  bool get isCartEmpty => _cartController.isEmpty;

  int quantityInCart(String menuId) => _cartController.quantityOf(menuId);

  /// Daftar menu hasil filter kata kunci dan kategori dari MenuDataController.
  List<MenuItem> get filteredMenus {
    final query = searchQuery.value.trim().toLowerCase();
    final category = selectedCategory.value;

    return _menuDataController.menus.where((item) {
      final matchCategory = switch (category) {
        'All' => true,
        'Hot' => item.isHot,
        _ => item.category.toLowerCase() == category.toLowerCase(),
      };

      final matchQuery = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);

      return matchCategory && matchQuery;
    }).toList();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  void resetFilter() {
    clearSearch();
    selectedCategory.value = 'All';
  }

  /// Menambah item ke keranjang dan menampilkan notifikasi bila stok mentok atau menu habis.
  bool addToCart(MenuItem item) {
    if (!item.isAvailable) {
      _showNotice('Menu Habis', '${item.name} sedang tidak tersedia.');
      return false;
    }

    final added = _cartController.add(item);
    if (!added) {
      _showNotice(
        'Stok Terbatas',
        'Stok ${item.name} hanya tersisa ${item.stock}.',
      );
    }
    return added;
  }

  void decreaseFromCart(MenuItem item) => _cartController.decrease(item);

  void goToCheckout() => Get.toNamed(AppRoutes.checkout);

  void _showNotice(String title, String message) {
    if (Get.context == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.textPrimary,
      colorText: AppColors.surface,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
