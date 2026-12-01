import 'package:hive/hive.dart';

import '../models/menu_item.dart';
import 'menu_seed.dart';

/// Akses data menu. Pemilik: Orang 1.
class MenuService {
  static const String boxName = 'menu_box';

  Box<MenuItem> get _box => Hive.box<MenuItem>(boxName);

  /// Menu terbaru di urutan pertama.
  List<MenuItem> getAll() =>
      _box.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  MenuItem? getById(String id) => _box.get(id);

  Future<void> create(MenuItem item) => _box.put(item.id, item);

  Future<void> update(MenuItem item) => _box.put(item.id, item);

  Future<void> delete(String id) => _box.delete(id);

  /// Mengisi data awal hanya jika box masih kosong.
  Future<void> seedIfEmpty() async {
    if (_box.isNotEmpty) return;
    await _box.putAll({for (final m in menuSeed()) m.id: m});
  }
}
