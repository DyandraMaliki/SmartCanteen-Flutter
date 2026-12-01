import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/menu_item.dart';
import '../utils/app_colors.dart';
import '../utils/helpers.dart';
import 'menu_data_controller.dart';

/// Pilihan filter stok pada tab kelola menu.
enum StockFilter { semua, tersedia, habis }

/// Controller untuk tab Kelola Menu & Quick Stock. Pemilik: Orang 1.
class MerchantMenuController extends GetxController {
  final MenuDataController _menuData = Get.find<MenuDataController>();

  static const List<String> categories = [
    'Breakfast',
    'Lunch',
    'Snacks',
    'Drinks',
  ];

  static const String defaultPhotoUrl =
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600';

  final searchQuery = ''.obs;
  final stockFilter = StockFilter.semua.obs;
  final TextEditingController searchController = TextEditingController();

  List<MenuItem> get allMenus => _menuData.menus;

  int get totalMenuCount => _menuData.menus.length;

  int get availableMenuCount =>
      _menuData.menus.where((item) => item.isAvailable).length;

  int get outOfStockMenuCount =>
      _menuData.menus.where((item) => !item.isAvailable).length;

  /// Daftar menu yang sudah disaring berdasarkan kata kunci dan status stok.
  List<MenuItem> get filteredMenus {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = stockFilter.value;

    return _menuData.menus.where((item) {
      final matchesSearch =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);

      if (!matchesSearch) return false;

      return switch (filter) {
        StockFilter.semua => true,
        StockFilter.tersedia => item.isAvailable,
        StockFilter.habis => !item.isAvailable,
      };
    }).toList();
  }

  void setSearchQuery(String value) {
    searchQuery.value = value;
  }

  void clearSearch() {
    searchQuery.value = '';
    searchController.clear();
  }

  void setStockFilter(StockFilter filter) {
    stockFilter.value = filter;
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama menu wajib diisi.';
    }
    return null;
  }

  String? validatePrice(String? value) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Harga harus lebih dari 0.';
    }
    return null;
  }

  String? validateStock(String? value) {
    final parsed = int.tryParse((value ?? '').trim());
    if (parsed == null || parsed < 0) {
      return 'Stok harus 0 atau lebih.';
    }
    return null;
  }

  /// Validasi terpadu untuk input menu sebelum disimpan.
  String? validateMenuInput({
    required String name,
    required double? price,
    required int? stock,
  }) {
    if (name.trim().isEmpty) {
      return 'Nama menu wajib diisi.';
    }
    if (price == null || price <= 0) {
      return 'Harga harus lebih dari 0.';
    }
    if (stock == null || stock < 0) {
      return 'Stok harus 0 atau lebih.';
    }
    return null;
  }

  /// Menambahkan menu baru lewat [MenuDataController]. Mengembalikan pesan error
  /// jika input tidak valid, atau `null` jika berhasil.
  Future<String?> addMenu({
    required String name,
    required double price,
    required int stock,
    required String category,
    required String description,
    String photoUrl = '',
  }) async {
    final error = validateMenuInput(name: name, price: price, stock: stock);
    if (error != null) return error;

    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanCategory = category.trim().isEmpty ? 'Lunch' : category.trim();
    final cleanDescription = description.trim().isEmpty
        ? 'Menu lezat khas kantin'
        : description.trim();
    final cleanPhotoUrl = photoUrl.trim().isEmpty
        ? defaultPhotoUrl
        : photoUrl.trim();

    final newMenu = MenuItem(
      id: 'menu_$now',
      name: name.trim(),
      description: cleanDescription,
      price: price,
      stock: stock,
      photoUrl: cleanPhotoUrl,
      category: cleanCategory,
      isHot: false,
      isActive: stock > 0,
      createdAt: now,
    );

    await _menuData.save(newMenu);
    return null;
  }

  /// Memperbarui data menu yang sudah ada lewat [MenuDataController].
  /// Mengembalikan pesan error jika input tidak valid, atau `null` jika berhasil.
  Future<String?> updateMenu(
    MenuItem existing, {
    required String name,
    required double price,
    required int stock,
    required String category,
    required String description,
    String photoUrl = '',
  }) async {
    final error = validateMenuInput(name: name, price: price, stock: stock);
    if (error != null) return error;

    final cleanCategory = category.trim().isEmpty
        ? existing.category
        : category.trim();
    final cleanDescription = description.trim();
    final cleanPhotoUrl = photoUrl.trim().isEmpty
        ? existing.photoUrl
        : photoUrl.trim();

    final updated = existing.copyWith(
      name: name.trim(),
      price: price,
      stock: stock,
      category: cleanCategory,
      description: cleanDescription,
      photoUrl: cleanPhotoUrl,
      isActive: stock > 0,
    );

    await _menuData.save(updated);
    return null;
  }

  /// Mengubah stok dengan selisih [delta] (tidak boleh kurang dari 0).
  Future<void> adjustStock(MenuItem item, int delta) async {
    final nextStock = item.stock + delta;
    if (nextStock < 0) return;

    final nextActive = delta > 0 && nextStock > 0 ? true : item.isActive;
    await _menuData.save(
      item.copyWith(stock: nextStock, isActive: nextActive),
    );
  }

  /// Mengatur status ketersediaan menu.
  Future<bool> setAvailability(MenuItem item, bool isActive) async {
    if (isActive && item.stock <= 0) {
      _showSnackbar(
        'Stok Kosong',
        'Tambah stok terlebih dahulu sebelum mengaktifkan ${item.name}.',
      );
      return false;
    }

    await _menuData.save(item.copyWith(isActive: isActive));
    return true;
  }

  /// Menghapus menu berdasarkan [id] lewat [MenuDataController].
  Future<void> deleteMenu(String id) async {
    await _menuData.remove(id);
  }

  /// Menampilkan dialog konfirmasi sebelum menghapus menu.
  void confirmDeleteMenu(MenuItem item) {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Hapus Menu'),
        content: Text('Apakah Anda yakin ingin menghapus "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => tutup(),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.badgeLowStock,
            ),
            onPressed: () async {
              tutup();
              await deleteMenu(item.id);
              _showSnackbar(
                'Menu Dihapus',
                '${item.name} berhasil dihapus.',
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showSnackbar(String title, String message) {
    if (Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
