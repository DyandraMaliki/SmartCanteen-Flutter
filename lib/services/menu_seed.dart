import '../models/menu_item.dart';

/// Data awal, disalin dari FakeCanteenRepository versi Kotlin.
List<MenuItem> menuSeed() {
  MenuItem menu(
    int no,
    String name,
    String description,
    double price,
    int stock,
    String photo,
    String category, {
    bool isHot = false,
  }) {
    return MenuItem(
      id: 'menu_$no',
      name: name,
      description: description,
      price: price,
      stock: stock,
      photoUrl: 'https://images.unsplash.com/photo-$photo?w=600',
      category: category,
      isHot: isHot,
      createdAt: 1000 - no,
    );
  }

  return [
    menu(
      1,
      'Nasi Goreng Spesial',
      'Nasi goreng gurih dengan telur, bakso, dan sosis',
      15000,
      15,
      '1512058564366-18510be2db19',
      'Lunch',
      isHot: true,
    ),
    menu(
      2,
      'Mie Goreng Spesial',
      'Mie goreng bumbu rempah dengan topping ayam dan telur',
      12000,
      10,
      '1585032226651-759b368d7246',
      'Lunch',
      isHot: true,
    ),
    menu(
      3,
      'Nasi Ayam Goreng Krispi',
      'Nasi hangat dengan lauk ayam goreng renyah dan sambal',
      13000,
      8,
      '1626082927389-6cd097cdc6ec',
      'Breakfast',
      isHot: true,
    ),
    menu(
      4,
      'Nasi Ayam Suwir',
      'Nasi gurih dengan suwiran ayam bumbu bali manis pedas',
      15000,
      5,
      '1562967914-608f82629710',
      'Breakfast',
      isHot: true,
    ),
    menu(
      5,
      'Es Teh Manis',
      'Teh melati dingin segar dengan manis pas',
      4000,
      25,
      '1556679343-c7306c1976bc',
      'Drinks',
    ),
    menu(
      6,
      'Kopi Susu Gula Aren',
      'Espresso blend dengan susu segar dan gula aren asli',
      8000,
      12,
      '1517701550927-30cf4ba1dba5',
      'Drinks',
    ),
    menu(
      7,
      'Kentang Goreng',
      'French fries renyah dengan taburan bumbu gurih',
      8000,
      4,
      '1576107232684-1279f3908594',
      'Snacks',
    ),
    menu(
      8,
      'Roti Bakar Cokelat Keju',
      'Roti bakar empuk isi meses cokelat dan keju parut',
      10000,
      6,
      '1528735602780-2552fd46c7af',
      'Snacks',
    ),
  ];
}
