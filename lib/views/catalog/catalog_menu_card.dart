import 'package:flutter/material.dart';

import '../../models/menu_item.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';

/// Kartu menu pada halaman katalog pembeli.
class CatalogMenuCard extends StatelessWidget {
  const CatalogMenuCard({
    super.key,
    required this.item,
    required this.quantityInCart,
    required this.onAdd,
    required this.onIncrease,
    required this.onDecrease,
  });

  final MenuItem item;
  final int quantityInCart;
  final VoidCallback onAdd;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    final isUnavailable = !item.isAvailable;
    final isLowStock = item.isAvailable && item.stock <= 3;

    return Card(
      elevation: 1.5,
      margin: EdgeInsets.zero,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border, width: 0.8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _MenuImageHeader(
            item: item,
            isUnavailable: isUnavailable,
            isLowStock: isLowStock,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatRupiah(item.price),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (quantityInCart > 0 && !isUnavailable)
                        _QuantityCounter(
                          quantity: quantityInCart,
                          maxStock: item.stock,
                          onIncrease: onIncrease,
                          onDecrease: onDecrease,
                        )
                      else
                        _AddButton(
                          enabled: !isUnavailable,
                          onPressed: onAdd,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuImageHeader extends StatelessWidget {
  const _MenuImageHeader({
    required this.item,
    required this.isUnavailable,
    required this.isLowStock,
  });

  final MenuItem item;
  final bool isUnavailable;
  final bool isLowStock;

  @override
  Widget build(BuildContext context) {
    final stockBg = (isUnavailable || isLowStock)
        ? AppColors.badgeLowStockBg
        : AppColors.badgeStockBg;
    final stockColor = (isUnavailable || isLowStock)
        ? AppColors.badgeLowStock
        : AppColors.badgeStock;
    final stockLabel = isUnavailable ? 'Habis' : 'Sisa ${item.stock}';

    return SizedBox(
      height: 112,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.photoUrl.trim().isEmpty)
            _imageFallback()
          else
            Image.network(
              item.photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _imageFallback(),
            ),
          if (isUnavailable)
            Container(color: AppColors.textPrimary.withValues(alpha: 0.25)),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _BadgeChip(
                  label: stockLabel,
                  backgroundColor: stockBg.withValues(alpha: 0.94),
                  textColor: stockColor,
                ),
                if (item.isHot && !isUnavailable)
                  _BadgeChip(
                    label: 'Hot',
                    backgroundColor:
                        AppColors.badgeHotBg.withValues(alpha: 0.94),
                    textColor: AppColors.badgeHot,
                    isBold: true,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: AppColors.surfaceVariant,
      alignment: Alignment.center,
      child: Icon(
        Icons.fastfood,
        size: 32,
        color: AppColors.textSecondary.withValues(alpha: 0.5),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.isBold = false,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.secondary : AppColors.border,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onPressed : null,
        child: const SizedBox(
          width: 32,
          height: 32,
          child: Icon(Icons.add, size: 18, color: AppColors.onPrimary),
        ),
      ),
    );
  }
}

class _QuantityCounter extends StatelessWidget {
  const _QuantityCounter({
    required this.quantity,
    required this.maxStock,
    required this.onIncrease,
    required this.onDecrease,
  });

  final int quantity;
  final int maxStock;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  @override
  Widget build(BuildContext context) {
    final canIncrease = quantity < maxStock;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onDecrease,
            child: const SizedBox(
              width: 28,
              height: 28,
              child: Icon(Icons.remove, size: 15, color: AppColors.secondary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          // Tetap bisa ditekan saat stok mentok agar controller menampilkan Get.snackbar.
          Material(
            color: canIncrease
                ? AppColors.secondary
                : AppColors.textSecondary.withValues(alpha: 0.45),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onIncrease,
              child: const SizedBox(
                width: 28,
                height: 28,
                child: Icon(Icons.add, size: 15, color: AppColors.onPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
