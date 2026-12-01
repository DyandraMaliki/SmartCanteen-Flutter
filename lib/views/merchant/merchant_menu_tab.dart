import 'package:flutter/material.dart';

import '../widgets/placeholder_body.dart';

/// Pemilik: Orang 1.
class MerchantMenuTab extends StatelessWidget {
  const MerchantMenuTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderBody(
      owner: 'Orang 1',
      todo: 'Daftar menu, tambah, ubah, hapus, stok, pencarian, filter.',
    );
  }
}
