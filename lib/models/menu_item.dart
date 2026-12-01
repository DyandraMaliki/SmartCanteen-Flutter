/// MODEL bersama. Ubah field hanya atas kesepakatan tim (adapter ikut berubah).
class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String photoUrl;
  final String category;
  final bool isHot;
  final bool isActive;

  /// Dipakai agar menu terbaru tampil paling atas.
  final int createdAt;

  MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.photoUrl,
    required this.category,
    this.isHot = false,
    this.isActive = true,
    required this.createdAt,
  });

  bool get isAvailable => isActive && stock > 0;

  MenuItem copyWith({
    String? name,
    String? description,
    double? price,
    int? stock,
    String? photoUrl,
    String? category,
    bool? isHot,
    bool? isActive,
  }) {
    return MenuItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      photoUrl: photoUrl ?? this.photoUrl,
      category: category ?? this.category,
      isHot: isHot ?? this.isHot,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}
