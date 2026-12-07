import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/order_status_controller.dart';
import '../../models/order.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';
import 'order_status_style.dart';

/// Halaman pelacakan status satu pesanan. Pemilik: Orang 4.
class TrackingView extends GetView<OrderStatusController> {
  const TrackingView({super.key});

  void _kembali(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      tutup();
    } else {
      Get.offAllNamed(AppRoutes.myOrders);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Kembali',
          onPressed: () => _kembali(context),
        ),
        title: const Text(
          'Lacak Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Obx(() {
        final order = controller.trackedOrder;
        if (order == null) {
          return _OrderNotFound(
            onBack: () => Get.offAllNamed(AppRoutes.myOrders),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            _StatusBanner(status: order.status),
            const SizedBox(height: 16),
            _OrderDetailCard(order: order),
            const SizedBox(height: 20),
            const Text(
              'Progres Pesanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (order.status == OrderStatus.ditolak)
              const _RejectedStatusCard()
            else
              _HorizontalTimelineCard(currentStatus: order.status),
          ],
        );
      }),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});

  final OrderStatus status;

  IconData _iconFor(OrderStatus status) {
    switch (status) {
      case OrderStatus.ditolak:
        return Icons.cancel_outlined;
      case OrderStatus.selesai:
        return Icons.check_circle_outline;
      case OrderStatus.siapDiambil:
        return Icons.shopping_bag_outlined;
      case OrderStatus.menungguKonfirmasi:
      case OrderStatus.diproses:
        return Icons.fastfood_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = OrderStatusStyle.foreground(status);
    final bg = OrderStatusStyle.background(status);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconFor(status), color: fg),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Pesanan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: fg.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  OrderStatusStyle.bannerTitle(status),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetailCard extends StatelessWidget {
  const _OrderDetailCard({required this.order});

  final Order order;

  String _subtitleEstimasi() {
    if (order.status == OrderStatus.ditolak) {
      return 'Pesanan tidak diproses oleh penjual';
    }
    if (order.status == OrderStatus.selesai) {
      return 'Pesanan telah diterima';
    }
    return 'Estimasi: ± ${order.estimatedMinutes} menit';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nomor Antrean #${order.queueNumber}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitleEstimasi(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  OrderStatusStyle.paymentLabel(order.paymentMethod),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.soup_kitchen,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.menuName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Jumlah: ${item.qty} × ${formatRupiah(item.priceAtPurchase)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatRupiah(item.subtotal),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Pembayaran',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(order.totalPrice),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HorizontalTimelineCard extends StatelessWidget {
  const _HorizontalTimelineCard({required this.currentStatus});

  final OrderStatus currentStatus;

  static const _steps = [
    (OrderStatus.menungguKonfirmasi, 'Menunggu\nKonfirmasi'),
    (OrderStatus.diproses, 'Pesanan\nDiproses'),
    (OrderStatus.siapDiambil, 'Siap\nDiambil'),
    (OrderStatus.selesai, 'Pesanan\nSelesai'),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _steps.indexWhere((s) => s.$1 == currentStatus);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(_steps.length, (index) {
          final stepStatus = _steps[index].$1;
          final stepLabel = _steps[index].$2;
          final isCurrent = index == currentIndex;
          final isPassed = index < currentIndex;
          final activeColor = OrderStatusStyle.foreground(stepStatus);

          final circleColor = isCurrent
              ? activeColor
              : isPassed
                  ? activeColor.withValues(alpha: 0.25)
                  : AppColors.surfaceVariant;

          final leftLineColor =
              index <= currentIndex ? activeColor : AppColors.border;
          final rightLineColor =
              index < currentIndex ? activeColor : AppColors.border;

          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: index == 0 ? Colors.transparent : leftLineColor,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent || isPassed
                              ? activeColor
                              : AppColors.border,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        isPassed
                            ? Icons.check
                            : isCurrent
                                ? Icons.circle
                                : Icons.circle_outlined,
                        size: isCurrent ? 12 : 15,
                        color: isCurrent
                            ? AppColors.onPrimary
                            : isPassed
                                ? activeColor
                                : AppColors.textSecondary,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: index == _steps.length - 1
                            ? Colors.transparent
                            : rightLineColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  stepLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.25,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                    color: isCurrent
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _RejectedStatusCard extends StatelessWidget {
  const _RejectedStatusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.badgeLowStock.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.badgeLowStockBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.highlight_off,
              color: AppColors.badgeLowStock,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Pesanan Ditolak Penjual',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.badgeLowStock,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pesanan ini tidak dapat diproses. Stok menu telah dikembalikan ke kantin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderNotFound extends StatelessWidget {
  const _OrderNotFound({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.textSecondary,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pesanan Tidak Ditemukan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Data pesanan tidak tersedia atau ID pesanan tidak valid.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onBack,
              child: const Text('Kembali ke Pesanan Saya'),
            ),
          ],
        ),
      ),
    );
  }
}
