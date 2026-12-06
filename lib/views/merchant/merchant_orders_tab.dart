import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/merchant_order_controller.dart';
import '../../models/order.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import 'merchant_order_card.dart';
import 'quick_stock_section.dart';

/// Pemilik: Orang 3.
class MerchantOrdersTab extends GetView<MerchantOrderController> {
  const MerchantOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final orders = controller.filteredOrders;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pesanan Masuk',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Notifikasi',
                onPressed: _showNotifications,
                icon: Badge(
                  isLabelVisible: controller.notifications.isNotEmpty,
                  label: Text('${controller.notifications.length}'),
                  child: const Icon(Icons.notifications),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _summary(
                  '${controller.activeCount} Pesanan',
                  '${controller.countOf(OrderStatus.menungguKonfirmasi)} '
                      'perlu konfirmasi',
                ),
              ),
              Expanded(
                child: _summary(
                  formatRupiah(controller.revenue),
                  'Total omset',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _chip('Baru', OrderStatus.menungguKonfirmasi),
              _chip('Diproses', OrderStatus.diproses),
              _chip('Siap', OrderStatus.siapDiambil),
              _chip('Selesai', OrderStatus.selesai),
              _chip('Semua', null),
            ],
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Tidak ada pesanan dalam kategori ini'),
              ),
            ),
          for (final order in orders)
            MerchantOrderCard(
              key: ValueKey(order.id),
              order: order,
              photoOf: controller.photoOf,
              onChangeStatus: (status) =>
                  controller.ubahStatus(order.id, status),
            ),
          const SizedBox(height: 8),
          const QuickStockSection(),
        ],
      );
    });
  }

  Widget _summary(String value, String label) {
    return Card(
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, OrderStatus? status) {
    final count = status == null ? null : controller.countOf(status);
    return ChoiceChip(
      label: Text(count == null ? label : '$label ($count)'),
      selected: controller.selectedFilter.value == status,
      onSelected: (_) => controller.pilihFilter(status),
    );
  }

  void _showNotifications() {
    final notifications = controller.notifications;
    Get.dialog(
      AlertDialog(
        title: const Text('Notifikasi Toko'),
        content: SizedBox(
          width: 320,
          child: notifications.isEmpty
              ? const Text('Belum ada notifikasi')
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final text in notifications)
                      ListTile(title: Text(text)),
                  ],
                ),
        ),
        actions: [
          TextButton(onPressed: () => tutup(), child: const Text('Tutup')),
        ],
      ),
    );
  }
}
