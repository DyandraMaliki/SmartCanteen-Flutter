import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:smartcanteen/controllers/cart_controller.dart';
import 'package:smartcanteen/controllers/history_controller.dart';
import 'package:smartcanteen/controllers/menu_data_controller.dart';
import 'package:smartcanteen/controllers/order_data_controller.dart';
import 'package:smartcanteen/controllers/order_status_controller.dart';
import 'package:smartcanteen/controllers/role_controller.dart';
import 'package:smartcanteen/models/menu_item.dart';
import 'package:smartcanteen/models/menu_item_adapter.dart';
import 'package:smartcanteen/models/order.dart';
import 'package:smartcanteen/models/order_adapters.dart';
import 'package:smartcanteen/models/order_item.dart';
import 'package:smartcanteen/models/user.dart';
import 'package:smartcanteen/services/menu_service.dart';
import 'package:smartcanteen/services/order_service.dart';

/// Tes fitur Orang 4: filter pesanan aktif, riwayat, pembeli, tracking, dan Pesan Lagi.
void main() {
  late Directory dir;
  late MenuDataController menuData;
  late OrderDataController orderData;
  late CartController cart;
  late RoleController role;
  late OrderStatusController orderStatus;
  late HistoryController history;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('smartcanteen_status_test');
    Hive.init(dir.path);
    Hive.registerAdapter(MenuItemAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(OrderAdapter());
    await Hive.openBox<MenuItem>(MenuService.boxName);
    await Hive.openBox<Order>(OrderService.boxName);
  });

  setUp(() async {
    await Hive.box<MenuItem>(MenuService.boxName).clear();
    await Hive.box<Order>(OrderService.boxName).clear();
    await MenuService().seedIfEmpty();
    await OrderService().seedIfEmpty();

    Get.testMode = true;
    Get.reset();

    menuData = Get.put(MenuDataController());
    orderData = Get.put(OrderDataController());
    cart = Get.put(CartController());
    role = Get.put(RoleController());
    orderStatus = Get.put(OrderStatusController());
    history = Get.put(HistoryController());
  });

  tearDown(() {
    Get.reset();
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  test('data awal Yoga: pesanan aktif kosong dan riwayat berisi selesai/ditolak', () {
    // Yoga (user_mhs_1) hanya punya SC-1030 (selesai) dan SC-1025 (ditolak) di seed.
    expect(orderStatus.activeOrders, isEmpty);
    expect(history.historyOrders.length, 2);
    expect(
      history.historyOrders.map((o) => o.id).toList(),
      containsAll(['SC-1030', 'SC-1025']),
    );
    expect(
      history.historyOrders.every(
        (o) =>
            o.status == OrderStatus.selesai || o.status == OrderStatus.ditolak,
      ),
      isTrue,
    );
  });

  test('filter pesanan aktif dan perpindahan ke riwayat saat status berubah', () async {
    final pesananBaru = Order(
      id: 'SC-2001',
      buyerId: RoleController.mahasiswa.id,
      buyerName: RoleController.mahasiswa.name,
      items: [
        OrderItem(
          menuId: 'menu_1',
          menuName: 'Nasi Goreng Spesial',
          priceAtPurchase: 15000,
          qty: 1,
        ),
      ],
      totalPrice: 15000,
      status: OrderStatus.menungguKonfirmasi,
      paymentMethod: PaymentMethod.qris,
      queueNumber: 'A-001',
      createdAt: 9999,
    );

    await orderData.save(pesananBaru);
    expect(orderStatus.activeOrders.map((o) => o.id), ['SC-2001']);
    expect(history.historyOrders.any((o) => o.id == 'SC-2001'), isFalse);

    // Status diproses dan siapDiambil tetap masuk pesanan aktif.
    await orderData.save(pesananBaru.copyWith(status: OrderStatus.diproses));
    expect(orderStatus.activeOrders.map((o) => o.id), ['SC-2001']);

    await orderData.save(pesananBaru.copyWith(status: OrderStatus.siapDiambil));
    expect(orderStatus.activeOrders.map((o) => o.id), ['SC-2001']);

    // Saat penjual menandai selesai, pindah dari aktif ke riwayat.
    await orderData.save(pesananBaru.copyWith(status: OrderStatus.selesai));
    expect(orderStatus.activeOrders, isEmpty);
    expect(history.historyOrders.any((o) => o.id == 'SC-2001'), isTrue);
  });

  test('filter pembeli hanya menampilkan pesanan milik pengguna yang sedang masuk', () {
    role.currentUser.value = const User(
      id: 'user_mhs_2',
      name: 'Rian Pratama',
      email: 'rian@canteen.ac.id',
      role: UserRole.mahasiswa,
    );

    expect(orderStatus.activeOrders.length, 1);
    expect(orderStatus.activeOrders.first.id, 'SC-1042');
    expect(history.historyOrders, isEmpty);

    // Pembeli lain (user_mhs_3) hanya melihat pesanannya sendiri.
    role.currentUser.value = const User(
      id: 'user_mhs_3',
      name: 'Siti Aisyah',
      email: 'siti@canteen.ac.id',
      role: UserRole.mahasiswa,
    );

    expect(orderStatus.activeOrders.length, 1);
    expect(orderStatus.activeOrders.first.id, 'SC-1041');
    expect(history.historyOrders, isEmpty);
  });

  test('tracking menemukan pesanan valid dan aman bila pesanan tidak ditemukan', () {
    final ditemukan = orderStatus.findOrderById('SC-1042');
    expect(ditemukan, isNotNull);
    expect(ditemukan!.status, OrderStatus.menungguKonfirmasi);

    expect(orderStatus.findOrderById('TIDAK-ADA'), isNull);
    expect(orderStatus.findOrderById(null), isNull);
    expect(orderStatus.findOrderById(''), isNull);
  });

  test('Pesan Lagi mengambil menu terbaru dan melewati menu habis atau dihapus', () async {
    // Ubah harga menu_1 dan nonaktifkan menu_2; hapus menu_5.
    final nasiGoreng = menuData.getById('menu_1')!;
    await menuData.save(nasiGoreng.copyWith(price: 17000, stock: 2));

    final mieGoreng = menuData.getById('menu_2')!;
    await menuData.save(mieGoreng.copyWith(isActive: false));

    await menuData.remove('menu_5');

    final pesananLama = Order(
      id: 'SC-3000',
      buyerId: RoleController.mahasiswa.id,
      buyerName: RoleController.mahasiswa.name,
      items: [
        // Qty 3 tetapi stok terbaru tinggal 2 -> masuk 2, sisanya tercatat terbatas.
        OrderItem(
          menuId: 'menu_1',
          menuName: 'Nasi Goreng Spesial',
          priceAtPurchase: 15000,
          qty: 3,
        ),
        // Nonaktif -> dilewati.
        OrderItem(
          menuId: 'menu_2',
          menuName: 'Mie Goreng Spesial',
          priceAtPurchase: 12000,
          qty: 1,
        ),
        // Sudah dihapus -> dilewati.
        OrderItem(
          menuId: 'menu_5',
          menuName: 'Es Teh Manis',
          priceAtPurchase: 4000,
          qty: 2,
        ),
      ],
      totalPrice: 65000,
      status: OrderStatus.selesai,
      paymentMethod: PaymentMethod.qris,
      queueNumber: 'A-010',
      createdAt: 10000,
    );

    final result = history.tambahkanKeKeranjang(pesananLama);

    expect(result.totalAdded, 2);
    expect(result.hasSkipped, isTrue);
    expect(
      result.unavailableItems,
      containsAll(['Mie Goreng Spesial', 'Es Teh Manis']),
    );
    expect(result.limitedItems, ['Nasi Goreng Spesial (2/3)']);

    // Keranjang memakai data menu terbaru (harga 17000, qty 2).
    expect(cart.quantityOf('menu_1'), 2);
    expect(cart.items['menu_1']!.menuItem.price, 17000);
    expect(cart.totalPrice, 34000);
    expect(cart.quantityOf('menu_2'), 0);
    expect(cart.quantityOf('menu_5'), 0);
  });

  test('statistik toko menghitung omset selain ditolak dan jumlah status', () {
    // Seed: SC-1042 (34rb), SC-1041 (20rb), SC-1039 (13rb), SC-1030 (19rb selesai),
    // SC-1025 (10rb ditolak -> tidak masuk omset).
    expect(role.totalOmsetHariIni, 86000);
    expect(role.jumlahPesananAktif, 3);
    expect(role.jumlahPesananSelesai, 1);
  });
}
