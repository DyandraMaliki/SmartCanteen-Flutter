import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../controllers/merchant_menu_controller.dart';
import '../../models/menu_item.dart';
import '../../utils/app_colors.dart';
import '../../utils/helpers.dart';

/// Tab Kelola Menu & Stok pada dashboard penjual. Pemilik: Orang 1.
class MerchantMenuTab extends GetView<MerchantMenuController> {
  const MerchantMenuTab({super.key});

  void _openMenuDialog(BuildContext context, [MenuItem? existing]) {
    Get.dialog<void>(
      _MenuFormDialog(controller: controller, existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.warmBg,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 14),
                _buildSearchBar(),
                const SizedBox(height: 12),
                _buildFilterChips(),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              final items = controller.filteredMenus;
              if (items.isEmpty) {
                return _buildEmptyState();
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _MerchantMenuCard(
                      item: item,
                      onEdit: () => _openMenuDialog(context, item),
                      onDelete: () => controller.confirmDeleteMenu(item),
                      onDecreaseStock: () => controller.adjustStock(item, -1),
                      onIncreaseStock: () => controller.adjustStock(item, 1),
                      onToggleActive: (value) =>
                          controller.setAvailability(item, value),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kelola Menu & Stok',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Atur harga, ketersediaan, dan jumlah porsi',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: () => _openMenuDialog(context),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.secondary,
            foregroundColor: AppColors.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          icon: const Icon(Icons.add, size: 18),
          label: const Text(
            'Menu Baru',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Obx(() {
      final hasQuery = controller.searchQuery.value.isNotEmpty;
      return TextField(
        controller: controller.searchController,
        onChanged: controller.setSearchQuery,
        decoration: InputDecoration(
          hintText: 'Cari nama atau kategori menu...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.textSecondary,
            size: 20,
          ),
          suffixIcon: hasQuery
              ? IconButton(
                  onPressed: controller.clearSearch,
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(
                    Icons.close,
                    color: AppColors.textSecondary,
                    size: 18,
                  ),
                )
              : null,
          filled: true,
          fillColor: AppColors.searchBg,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
        ),
      );
    });
  }

  Widget _buildFilterChips() {
    return Obx(() {
      final selected = controller.stockFilter.value;
      final filters = [
        (StockFilter.semua, 'Semua (${controller.totalMenuCount})'),
        (StockFilter.tersedia, 'Tersedia (${controller.availableMenuCount})'),
        (StockFilter.habis, 'Habis (${controller.outOfStockMenuCount})'),
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((entry) {
            final (filter, label) = entry;
            final isSelected = selected == filter;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => controller.setStockFilter(filter),
                showCheckmark: false,
                selectedColor: AppColors.secondary,
                backgroundColor: AppColors.searchBg,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 52,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tidak ada menu pada filter ini',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ubah kata kunci pencarian, pilih filter lain, atau tambah menu baru.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            if (controller.searchQuery.value.isNotEmpty ||
                controller.stockFilter.value != StockFilter.semua)
              OutlinedButton(
                onPressed: () {
                  controller.clearSearch();
                  controller.setStockFilter(StockFilter.semua);
                },
                child: const Text('Reset Filter'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MerchantMenuCard extends StatelessWidget {
  const _MerchantMenuCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onDecreaseStock,
    required this.onIncreaseStock,
    required this.onToggleActive,
  });

  final MenuItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDecreaseStock;
  final VoidCallback onIncreaseStock;
  final ValueChanged<bool> onToggleActive;

  @override
  Widget build(BuildContext context) {
    final isAvailable = item.isAvailable;

    return Card(
      color: AppColors.surface,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThumbnail(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatRupiah(item.price),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _AvailabilityBadge(isAvailable: isAvailable),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: onEdit,
                      tooltip: 'Edit menu',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    IconButton(
                      onPressed: onDelete,
                      tooltip: 'Hapus menu',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 20,
                        color: AppColors.badgeLowStock,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.searchBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Stok:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StockStepper(
                        stock: item.stock,
                        onDecrease: onDecreaseStock,
                        onIncrease: onIncreaseStock,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'porsi',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: isAvailable,
                    onChanged: onToggleActive,
                    activeTrackColor: const Color(0xFF2E7D32),
                    thumbColor: const WidgetStatePropertyAll(Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 72,
        height: 72,
        color: AppColors.surfaceVariant,
        child: Image.network(
          item.photoUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(
              Icons.restaurant,
              color: AppColors.textSecondary,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.isAvailable});

  final bool isAvailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isAvailable
            ? const Color(0xFFE8F5E9)
            : AppColors.badgeLowStockBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAvailable ? '• Tersedia' : '• Stok Habis',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isAvailable
              ? const Color(0xFF2E7D32)
              : AppColors.badgeLowStock,
        ),
      ),
    );
  }
}

class _StockStepper extends StatelessWidget {
  const _StockStepper({
    required this.stock,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int stock;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: stock > 0 ? onDecrease : null,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.remove,
                size: 16,
                color: stock > 0
                    ? AppColors.textPrimary
                    : AppColors.textSecondary.withValues(alpha: 0.4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$stock',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrease,
            borderRadius: BorderRadius.circular(14),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(
                Icons.add,
                size: 16,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuFormDialog extends StatefulWidget {
  const _MenuFormDialog({required this.controller, this.existing});

  final MerchantMenuController controller;
  final MenuItem? existing;

  @override
  State<_MenuFormDialog> createState() => _MenuFormDialogState();
}

class _MenuFormDialogState extends State<_MenuFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _photoUrlController;
  late String _selectedCategory;
  bool _isSaving = false;

  bool get _isEditMode => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _priceController = TextEditingController(
      text: item != null ? item.price.round().toString() : '',
    );
    _stockController = TextEditingController(
      text: item != null ? item.stock.toString() : '10',
    );
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _photoUrlController = TextEditingController(text: item?.photoUrl ?? '');

    final existingCategory = item?.category ?? 'Lunch';
    _selectedCategory =
        MerchantMenuController.categories.contains(existingCategory)
        ? existingCategory
        : 'Lunch';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final name = _nameController.text;
    final price = double.parse(_priceController.text.trim());
    final stock = int.parse(_stockController.text.trim());
    final description = _descriptionController.text;
    final photoUrl = _photoUrlController.text;

    String? error;
    if (_isEditMode) {
      error = await widget.controller.updateMenu(
        widget.existing!,
        name: name,
        price: price,
        stock: stock,
        category: _selectedCategory,
        description: description,
        photoUrl: photoUrl,
      );
    } else {
      error = await widget.controller.addMenu(
        name: name,
        price: price,
        stock: stock,
        category: _selectedCategory,
        description: description,
        photoUrl: photoUrl,
      );
    }

    if (!mounted) return;

    if (error != null) {
      setState(() => _isSaving = false);
      Get.snackbar(
        'Input Tidak Valid',
        error,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    tutup();
    Get.snackbar(
      _isEditMode ? 'Menu Diperbarui' : 'Menu Ditambahkan',
      _isEditMode
          ? 'Perubahan pada ${name.trim()} berhasil disimpan.'
          : '${name.trim()} berhasil ditambahkan ke daftar menu.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditMode ? 'Edit Menu' : 'Tambah Menu Baru',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                validator: widget.controller.validateName,
                decoration: _fieldDecoration(
                  label: 'Nama Menu',
                  hint: 'Contoh: Nasi Goreng Spesial',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      validator: widget.controller.validatePrice,
                      decoration: _fieldDecoration(
                        label: 'Harga (Rp)',
                        hint: '15000',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      validator: widget.controller.validateStock,
                      decoration: _fieldDecoration(
                        label: 'Stok Porsi',
                        hint: '10',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: _fieldDecoration(label: 'Kategori'),
                items: MerchantMenuController.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                textInputAction: TextInputAction.next,
                decoration: _fieldDecoration(
                  label: 'Deskripsi Menu',
                  hint: 'Komposisi & rasa menu...',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _photoUrlController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                decoration: _fieldDecoration(
                  label: 'URL Foto (Opsional)',
                  hint: 'https://...',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => tutup(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _isSaving ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      _isEditMode ? 'Simpan Perubahan' : 'Tambah Menu',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.secondary, width: 1.5),
      ),
    );
  }
}
