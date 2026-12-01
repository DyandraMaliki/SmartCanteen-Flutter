import 'package:get/get.dart';

import '../models/menu_item.dart';
import '../services/menu_service.dart';

/// Sumber data menu untuk SEMUA fitur (permanent). Pemilik: Orang 1.
/// Semua perubahan menu harus lewat sini agar halaman lain ikut diperbarui.
class MenuDataController extends GetxController {
  final MenuService _service = MenuService();

  final menus = <MenuItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  void loadData() => menus.assignAll(_service.getAll());

  MenuItem? getById(String id) => _service.getById(id);

  /// Tambah atau ubah (key sama akan menimpa).
  Future<void> save(MenuItem item) async {
    await _service.update(item);
    loadData();
  }

  Future<void> remove(String id) async {
    await _service.delete(id);
    loadData();
  }
}
