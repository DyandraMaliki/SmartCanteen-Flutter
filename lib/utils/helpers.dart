import 'package:get/get.dart';

/// 15000 -> "Rp 15.000"
String formatRupiah(num amount) {
  final grouped = amount.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return 'Rp $grouped';
}

/// Menutup halaman/dialog teratas. Pakai ini, bukan Get.back() (lihat modul).
void tutup<T>([T? result]) => Get.key.currentState?.pop<T>(result);
