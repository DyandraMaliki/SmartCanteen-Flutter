import 'package:flutter/material.dart';

import '../../models/order.dart';
import '../../utils/app_colors.dart';

/// Helper tampilan status pesanan dan metode pembayaran untuk halaman status.
abstract class OrderStatusStyle {
  static String label(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return 'Menunggu';
      case OrderStatus.diproses:
        return 'Diproses';
      case OrderStatus.siapDiambil:
        return 'Siap Diambil';
      case OrderStatus.selesai:
        return 'Selesai';
      case OrderStatus.ditolak:
        return 'Ditolak';
    }
  }

  static String bannerTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
        return 'Menunggu konfirmasi penjual';
      case OrderStatus.diproses:
        return 'Pesanan sedang disiapkan';
      case OrderStatus.siapDiambil:
        return 'Pesanan siap diambil di kantin';
      case OrderStatus.selesai:
        return 'Pesanan telah selesai';
      case OrderStatus.ditolak:
        return 'Pesanan ditolak penjual';
    }
  }

  static Color foreground(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
      case OrderStatus.diproses:
        return AppColors.primary;
      case OrderStatus.siapDiambil:
      case OrderStatus.selesai:
        return Colors.green.shade800;
      case OrderStatus.ditolak:
        return AppColors.badgeLowStock;
    }
  }

  static Color background(OrderStatus status) {
    switch (status) {
      case OrderStatus.menungguKonfirmasi:
      case OrderStatus.diproses:
        return AppColors.badgeHotBg;
      case OrderStatus.siapDiambil:
      case OrderStatus.selesai:
        return Colors.green.shade50;
      case OrderStatus.ditolak:
        return AppColors.badgeLowStockBg;
    }
  }

  static String paymentLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.tunai:
        return 'Tunai';
    }
  }
}
