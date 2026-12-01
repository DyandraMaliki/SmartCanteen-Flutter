# SmartCanteen (Flutter)

Migrasi dari versi Kotlin/Compose. Batasan: Hive, GetX, MVC. Package: `get`, `hive`, `hive_flutter`.

## Menjalankan

```
flutter pub get
flutter analyze
flutter test
flutter run
```

## Pembagian kerja

| Orang | Fitur | File milik sendiri | Tes yang dibuat |
|---|---|---|---|
| 1 | Kelola menu | `services/menu_*`, `controllers/menu_data_controller.dart`, `controllers/merchant_menu_controller.dart`, `views/merchant/merchant_menu_tab.dart`, `views/merchant/quick_stock_section.dart` | `test/menu_service_test.dart` |
| 2 | Katalog dan keranjang | `controllers/catalog_controller.dart`, `controllers/cart_controller.dart`, `views/catalog/` | `test/cart_controller_test.dart` |
| 3 | Checkout dan proses pesanan | `services/order_*`, `controllers/order_data_controller.dart`, `controllers/checkout_controller.dart`, `controllers/merchant_order_controller.dart`, `views/checkout/`, `views/merchant/merchant_dashboard_view.dart`, `views/merchant/merchant_orders_tab.dart` | `test/order_test.dart` |
| 4 | Status, riwayat, profil | `controllers/role_controller.dart`, `controllers/order_status_controller.dart`, `controllers/history_controller.dart`, `views/role/`, `views/status/`, `views/profile/`, `views/merchant/merchant_profile_tab.dart`, `views/widgets/buyer_bottom_nav.dart` | `test/order_status_test.dart` |

Folder baru untuk widget milik fitur sendiri boleh dibuat di dalam folder view masing-masing.

## Yang sudah disediakan

- Model, TypeAdapter, dan data awal.
- CRUD dasar di `MenuService` dan `OrderService`.
- Controller data bersama (`MenuDataController`, `OrderDataController`) dan `CartController` dasar.
- Routes, binding, tema, `formatRupiah`, dan halaman sementara untuk tiap route.

## Aturan agar tidak saling menunggu dan tidak bentrok

1. View tidak mengakses Hive atau service. Alurnya View → Controller → Service.
2. Ubah data menu hanya lewat `MenuDataController`, dan data pesanan lewat `OrderDataController`. Dengan begitu halaman milik orang lain ikut diperbarui.
3. Ambil controller bersama dengan `Get.find<NamaController>()`.
4. Menutup halaman atau dialog memakai `tutup()`, bukan `Get.back()`.
5. File bersama (`models/`, `main.dart`, `routes/`, `bindings/initial_binding.dart`, `utils/`) hanya diubah setelah disepakati tim.
6. Mengubah field model berarti mengubah adapter juga, lalu hapus data aplikasi (uninstall).
7. `Image.network` wajib memakai `errorBuilder`, supaya aplikasi dan tes tetap jalan tanpa internet.

Langkah kerja dan prompt AI per orang ada di `docs/PANDUAN_TIM.md`. Kode Kotlin lama ada di `referensi_kotlin/`.

## Kontrak antar fitur

| Dipakai oleh | Yang dipakai |
|---|---|
| Orang 2 | `MenuDataController.menus` |
| Orang 3 | `CartController.items`, `totalPrice`, `clear()`; `MenuDataController.getById()`, `save()` |
| Orang 4 | `OrderDataController.orders`, `getById()`, `save()`; `CartController.add()` |
| Orang 1 | memasang `QuickStockSection` (sudah terpasang di tab pesanan) |

Route tracking menerima id pesanan: `Get.toNamed(AppRoutes.tracking, arguments: orderId)`.

## Git

Satu branch per orang (`fitur/kelola-menu`, `fitur/katalog`, `fitur/checkout`, `fitur/status`). Jalankan `flutter analyze` dan `flutter test` sebelum menggabungkan ke `main`.
