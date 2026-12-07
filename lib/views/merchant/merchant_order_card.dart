import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../models/order_item.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';

/// Pemilik: Orang 3. Kartu satu pesanan beserta tombol aksinya.
class MerchantOrderCard extends StatelessWidget {
  const MerchantOrderCard({
    super.key,
    required this.order,
    required this.photoOf,
    required this.onChangeStatus,
  });

  final Order order;
  final String? Function(String menuId) photoOf;
  final void Function(OrderStatus status) onChangeStatus;

  static const _green = Color(0xFF2E7D32);

  static const _labels = {
    OrderStatus.menungguKonfirmasi: ('Baru', Color(0xFFF57C00)),
    OrderStatus.diproses: ('Diproses', Color(0xFFF57C00)),
    OrderStatus.siapDiambil: ('Siap Diambil', _green),
    OrderStatus.selesai: ('Selesai', _green),
    OrderStatus.ditolak: ('Ditolak', AppColors.badgeLowStock),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _labels[order.status]!;
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(
                  'Antrean #${order.queueNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  label,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                Text(order.paymentMethod.name.toUpperCase()),
              ],
            ),
            Text(
              'Pemesan: ${order.buyerName}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            for (final item in order.items) _itemRow(item),
            const Divider(),
            Text('Total Pembayaran: ${formatRupiah(order.totalPrice)}'),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: _actions(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemRow(OrderItem item) {
    final photo = photoOf(item.menuId);
    const fallback = Icon(Icons.fastfood, color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 40,
            child: photo == null
                ? fallback
                : Image.network(
                    photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text('${item.qty}x ${item.menuName}')),
          Text(formatRupiah(item.subtotal)),
        ],
      ),
    );
  }

  List<Widget> _actions() {
    switch (order.status) {
      case OrderStatus.menungguKonfirmasi:
        return [
          OutlinedButton(
            onPressed: () => onChangeStatus(OrderStatus.ditolak),
            child: const Text('Tolak'),
          ),
          FilledButton(
            onPressed: () => onChangeStatus(OrderStatus.diproses),
            child: const Text('Verifikasi & Proses'),
          ),
        ];
      case OrderStatus.diproses:
        return [
          FilledButton(
            onPressed: () => onChangeStatus(OrderStatus.siapDiambil),
            child: const Text('Tandai Siap Diambil'),
          ),
        ];
      case OrderStatus.siapDiambil:
        return [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _green),
            onPressed: () => onChangeStatus(OrderStatus.selesai),
            child: const Text('Selesaikan Pesanan'),
          ),
        ];
      case OrderStatus.selesai:
      case OrderStatus.ditolak:
        return const [];
    }
  }
}
