import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/checkout_controller.dart';
import '../../models/order.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';

/// Pemilik: Orang 3.
class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pesanan')),
      body: Obx(() {
        final lines = controller.lines;
        if (lines.isEmpty) {
          return const Center(child: Text('Keranjang masih kosong'));
        }
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            Text('Rincian Menu', style: heading),
            const SizedBox(height: 8),
            for (final line in lines)
              Card(
                color: AppColors.surface,
                child: ListTile(
                  title: Text(line.menuItem.name),
                  subtitle: Text(
                    '${line.quantity}x @ ${formatRupiah(line.menuItem.price)}',
                  ),
                  trailing: Text(
                    formatRupiah(line.subtotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Metode Pembayaran', style: heading),
            const SizedBox(height: 8),
            _paymentOption(
              PaymentMethod.qris,
              Icons.qr_code_2,
              'QRIS (Pembayaran Non-Tunai)',
              'Bayar langsung dengan scan kode QR kasir',
            ),
            _paymentOption(
              PaymentMethod.tunai,
              Icons.payments,
              'Tunai (Bayar di Kasir)',
              'Bayar tunai di kantin saat mengambil pesanan',
            ),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        final canPay =
            controller.lines.isNotEmpty && !controller.isSubmitting.value;
        return SafeArea(
          child: Container(
            color: AppColors.surface,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(child: Text('Total Pembayaran')),
                    Text(
                      formatRupiah(controller.total),
                      style: heading?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: canPay ? controller.bayar : null,
                  child: const Text('Bayar & Buat Pesanan'),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _paymentOption(
    PaymentMethod method,
    IconData icon,
    String title,
    String subtitle,
  ) {
    final selected = controller.selectedMethod.value == method;
    return Card(
      color: selected ? AppColors.secondaryContainer : AppColors.surface,
      child: ListTile(
        leading: Icon(icon, color: AppColors.secondary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: AppColors.primary,
        ),
        onTap: () => controller.pilihMetode(method),
      ),
    );
  }
}
