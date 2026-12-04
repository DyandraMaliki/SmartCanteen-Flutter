import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/controllers/cart_controller.dart';
import 'package:smartcanteen/controllers/catalog_controller.dart';
import 'package:smartcanteen/controllers/menu_data_controller.dart';
import 'package:smartcanteen/controllers/role_controller.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/menu_item_adapter.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/views/catalog/catalog_view.dart';

MenuItem _buatMenu({
  required String id,
  String name = 'Nasi Goreng',
  String description = 'Nasi goreng spesial',
  double price = 15000,
  int stock = 3,
  String category = 'Lunch',
  bool isHot = false,
  bool isActive = true,
}) {
  return MenuItem(
    id: id,
    name: name,
    description: description,
    price: price,
    stock: stock,
    photoUrl: '',
    category: category,
    isHot: isHot,
    isActive: isActive,
    createdAt: 1000,
  );
}

void main() {
  group('CartController', () {
    late CartController cart;

    setUp(() {
      Get.testMode = true;
      cart = CartController();
    });

    tearDown(Get.reset);

    test('menghitung total jumlah dan total harga dengan benar', () {
      final nasiGoreng = _buatMenu(id: 'm1', price: 15000, stock: 5);
      final esTeh = _buatMenu(id: 'm2', name: 'Es Teh', price: 4000, stock: 10);

      expect(cart.isEmpty, isTrue);
      expect(cart.add(nasiGoreng), isTrue);
      expect(cart.add(nasiGoreng), isTrue);
      expect(cart.add(esTeh), isTrue);

      expect(cart.isEmpty, isFalse);
      expect(cart.quantityOf('m1'), 2);
      expect(cart.quantityOf('m2'), 1);
      expect(cart.totalCount, 3);
      expect(cart.totalPrice, 34000);
    });

    test('menolak penambahan melebihi stok', () {
      final menu = _buatMenu(id: 'm1', stock: 2);

      expect(cart.add(menu), isTrue);
      expect(cart.add(menu), isTrue);
      expect(cart.add(menu), isFalse);

      expect(cart.quantityOf('m1'), 2);
      expect(cart.totalCount, 2);
    });

    test('menolak menu dengan stok 0 atau isActive false', () {
      final stokKosong = _buatMenu(id: 'm1', stock: 0, isActive: true);
      final nonaktif = _buatMenu(id: 'm2', stock: 5, isActive: false);

      expect(cart.add(stokKosong), isFalse);
      expect(cart.add(nonaktif), isFalse);
      expect(cart.isEmpty, isTrue);
    });

    test('kurangi sampai 0 menghapus item dari keranjang', () {
      final menu = _buatMenu(id: 'm1', price: 12000, stock: 3);

      cart.add(menu);
      cart.add(menu);
      expect(cart.quantityOf('m1'), 2);

      cart.decrease(menu);
      expect(cart.quantityOf('m1'), 1);
      expect(cart.totalPrice, 12000);

      cart.decrease(menu);
      expect(cart.quantityOf('m1'), 0);
      expect(cart.items.containsKey('m1'), isFalse);
      expect(cart.isEmpty, isTrue);
      expect(cart.totalPrice, 0);
    });

    test('clear mengosongkan seluruh isi keranjang', () {
      final menu = _buatMenu(id: 'm1', stock: 5);
      cart.add(menu);
      expect(cart.isEmpty, isFalse);

      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.totalCount, 0);
      expect(cart.totalPrice, 0);
    });
  });

  group('CatalogController', () {
    late Directory dir;
    late CatalogController catalog;

    setUpAll(() async {
      dir = await Directory.systemTemp.createTemp('smartcanteen_catalog_test');
      Hive.init(dir.path);
      if (!Hive.isAdapterRegistered(MenuItemAdapter().typeId)) {
        Hive.registerAdapter(MenuItemAdapter());
      }
      await Hive.openBox<MenuItem>(MenuService.boxName);
      await MenuService().seedIfEmpty();
    });

    tearDownAll(() async {
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });

    setUp(() {
      Get.testMode = true;
      Get.put(MenuDataController());
      Get.put(CartController());
      Get.put(RoleController());
      catalog = Get.put(CatalogController());
    });

    tearDown(Get.reset);

    test('filter berdasarkan kategori All, Hot, dan kategori spesifik', () {
      expect(catalog.filteredMenus.length, 8);

      catalog.selectCategory('Hot');
      expect(catalog.filteredMenus.isNotEmpty, isTrue);
      expect(catalog.filteredMenus.every((m) => m.isHot), isTrue);

      catalog.selectCategory('Drinks');
      expect(catalog.filteredMenus.length, 2);
      expect(
        catalog.filteredMenus.every((m) => m.category == 'Drinks'),
        isTrue,
      );
    });

    test('filter berdasarkan kata kunci nama dan deskripsi serta resetFilter', () {
      catalog.onSearchChanged('espresso');
      expect(catalog.filteredMenus.length, 1);
      expect(catalog.filteredMenus.first.name, 'Kopi Susu Gula Aren');

      catalog.onSearchChanged('goreng');
      expect(catalog.filteredMenus.length, 4);

      catalog.selectCategory('Snacks');
      expect(catalog.filteredMenus.length, 1);
      expect(catalog.filteredMenus.first.name, 'Kentang Goreng');

      catalog.resetFilter();
      expect(catalog.selectedCategory.value, 'All');
      expect(catalog.searchQuery.value, '');
      expect(catalog.filteredMenus.length, 8);
    });

    testWidgets('CatalogView menampilkan menu, filter, dan ringkasan keranjang', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const GetMaterialApp(home: CatalogView()),
      );
      await tester.pump();

      expect(find.text('Halo,\nYoga!'), findsOneWidget);
      expect(find.text('Nasi Goreng Spesial'), findsOneWidget);
      expect(find.text('Checkout'), findsNothing);

      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pump();

      expect(find.text('1 Item Dipilih'), findsOneWidget);
      expect(find.text('Checkout'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
