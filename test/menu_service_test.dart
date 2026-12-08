import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/controllers/menu_data_controller.dart';
import 'package:smartcanteen/controllers/merchant_menu_controller.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/menu_item_adapter.dart';
import 'package:smartcanteen/services/menu_service.dart';

/// Tes fitur Kelola Menu (MenuService & MerchantMenuController).
void main() {
  late Directory dir;
  late MenuService service;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('smartcanteen_menu_test');
    Hive.init(dir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MenuItemAdapter());
    }
    await Hive.openBox<MenuItem>(MenuService.boxName);
    service = MenuService();
  });

  setUp(() async {
    await Hive.box<MenuItem>(MenuService.boxName).clear();
  });

  tearDown(() {
    Get.reset();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  MenuItem buildSample({
    String id = 'menu_test_1',
    String name = 'Bakso Spesial',
    double price = 14000,
    int stock = 10,
    String category = 'Lunch',
    bool isActive = true,
    int createdAt = 1000,
  }) {
    return MenuItem(
      id: id,
      name: name,
      description: 'Bakso sapi hangat',
      price: price,
      stock: stock,
      photoUrl: 'https://example.com/bakso.jpg',
      category: category,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  group('MenuService CRUD', () {
    test('create dan read mengurutkan menu terbaru di atas', () async {
      final lama = buildSample(id: 'menu_1', name: 'Soto Ayam', createdAt: 100);
      final baru = buildSample(id: 'menu_2', name: 'Nasi Uduk', createdAt: 200);

      await service.create(lama);
      await service.create(baru);

      final found = service.getById('menu_1');
      expect(found, isNotNull);
      expect(found!.name, 'Soto Ayam');

      final all = service.getAll();
      expect(all.length, 2);
      expect(all.first.id, 'menu_2');
      expect(all.last.id, 'menu_1');
    });

    test(
      'update mengubah data menu dan bertahan setelah box dibuka ulang',
      () async {
        final awal = buildSample(
          id: 'menu_upd',
          name: 'Mie Ayam',
          price: 11000,
        );
        await service.create(awal);

        final diubah = awal.copyWith(
          name: 'Mie Ayam Bakso',
          price: 16000,
          stock: 0,
          isActive: false,
        );
        await service.update(diubah);

        await Hive.box<MenuItem>(MenuService.boxName).close();
        await Hive.openBox<MenuItem>(MenuService.boxName);

        final hasil = service.getById('menu_upd');
        expect(hasil, isNotNull);
        expect(hasil!.name, 'Mie Ayam Bakso');
        expect(hasil.price, 16000);
        expect(hasil.stock, 0);
        expect(hasil.isActive, isFalse);
      },
    );

    test('delete menghapus menu dari Hive', () async {
      final item = buildSample(id: 'menu_del');
      await service.create(item);
      expect(service.getById('menu_del'), isNotNull);

      await service.delete('menu_del');
      expect(service.getById('menu_del'), isNull);
      expect(service.getAll(), isEmpty);
    });
  });

  group('MerchantMenuController', () {
    late MenuDataController dataController;
    late MerchantMenuController menuController;

    setUp(() {
      dataController = Get.put(MenuDataController());
      menuController = Get.put(MerchantMenuController());
    });

    test('validasi menolak nama kosong, harga <= 0, dan stok < 0', () async {
      final errNama = await menuController.addMenu(
        name: '   ',
        price: 10000,
        stock: 5,
        category: 'Lunch',
        description: '',
      );
      expect(errNama, isNotNull);

      final errHarga = await menuController.addMenu(
        name: 'Teh Tarik',
        price: 0,
        stock: 5,
        category: 'Drinks',
        description: '',
      );
      expect(errHarga, isNotNull);

      final errStok = await menuController.addMenu(
        name: 'Teh Tarik',
        price: 7000,
        stock: -1,
        category: 'Drinks',
        description: '',
      );
      expect(errStok, isNotNull);

      expect(dataController.menus, isEmpty);
    });

    test('tambah, ubah, dan hapus menu lewat MenuDataController', () async {
      final err = await menuController.addMenu(
        name: 'Nasi Kuning',
        price: 12000,
        stock: 8,
        category: 'Breakfast',
        description: 'Dengan ayam suwir',
      );
      expect(err, isNull);
      expect(dataController.menus.length, 1);

      final created = dataController.menus.first;
      expect(created.id.startsWith('menu_'), isTrue);
      expect(created.createdAt, greaterThan(0));
      expect(created.isActive, isTrue);

      final updateErr = await menuController.updateMenu(
        created,
        name: 'Nasi Kuning Komplit',
        price: 15000,
        stock: 12,
        category: 'Breakfast',
        description: 'Dengan telur dan ayam suwir',
      );
      expect(updateErr, isNull);
      expect(dataController.getById(created.id)?.name, 'Nasi Kuning Komplit');
      expect(dataController.getById(created.id)?.price, 15000);

      await menuController.deleteMenu(created.id);
      expect(dataController.menus, isEmpty);
    });

    test(
      'pencarian nama/kategori dan filter stok bekerja sesuai aturan',
      () async {
        await dataController.save(
          buildSample(
            id: 'm1',
            name: 'Nasi Goreng',
            category: 'Lunch',
            stock: 10,
            isActive: true,
            createdAt: 3,
          ),
        );
        await dataController.save(
          buildSample(
            id: 'm2',
            name: 'Es Jeruk',
            category: 'Drinks',
            stock: 0,
            isActive: false,
            createdAt: 2,
          ),
        );
        await dataController.save(
          buildSample(
            id: 'm3',
            name: 'Pisang Goreng',
            category: 'Snacks',
            stock: 5,
            isActive: false,
            createdAt: 1,
          ),
        );

        expect(menuController.totalMenuCount, 3);
        expect(menuController.availableMenuCount, 1);
        expect(menuController.outOfStockMenuCount, 2);

        menuController.setStockFilter(StockFilter.tersedia);
        expect(menuController.filteredMenus.map((e) => e.id), ['m1']);

        menuController.setStockFilter(StockFilter.habis);
        expect(menuController.filteredMenus.map((e) => e.id), ['m2', 'm3']);

        menuController.setStockFilter(StockFilter.semua);
        menuController.setSearchQuery('drinks');
        expect(menuController.filteredMenus.map((e) => e.id), ['m2']);

        menuController.setSearchQuery('pisang');
        expect(menuController.filteredMenus.map((e) => e.id), ['m3']);
      },
    );

    test(
      'tambah/kurangi stok tidak di bawah 0 dan switch ketersediaan',
      () async {
        final item = buildSample(id: 'm_stok', stock: 1, isActive: true);
        await dataController.save(item);

        await menuController.adjustStock(dataController.getById('m_stok')!, -1);
        expect(dataController.getById('m_stok')!.stock, 0);

        // Kurangi lagi saat stok 0 harus tetap 0.
        await menuController.adjustStock(dataController.getById('m_stok')!, -1);
        expect(dataController.getById('m_stok')!.stock, 0);

        // Tidak bisa diaktifkan saat stok masih 0.
        final activated = await menuController.setAvailability(
          dataController.getById('m_stok')!,
          true,
        );
        expect(activated, isFalse);

        // Tambah stok jadi 1 mengaktifkan kembali dan bisa dimatikan manual.
        await menuController.adjustStock(dataController.getById('m_stok')!, 1);
        expect(dataController.getById('m_stok')!.stock, 1);
        expect(dataController.getById('m_stok')!.isActive, isTrue);

        final deactivated = await menuController.setAvailability(
          dataController.getById('m_stok')!,
          false,
        );
        expect(deactivated, isTrue);
        expect(dataController.getById('m_stok')!.isActive, isFalse);
      },
    );
  });
}
